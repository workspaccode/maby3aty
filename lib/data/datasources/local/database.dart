import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'database.g.dart';

// ============ Tables ============

// Users table - إدارة المستخدمين والصلاحيات
class Users extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get username => text().withLength(min: 3, max: 50).unique()();
  TextColumn get passwordHash => text()();
  TextColumn get fullName => text().withLength(min: 3, max: 100)();
  TextColumn get email => text().nullable()();
  TextColumn get phone => text().nullable()();
  TextColumn get role => text()(); // 'admin', 'cashier', 'warehouse'
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

// Categories table - تصنيفات الأدوية
class Categories extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 2, max: 100).unique()();
  TextColumn get description => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

// Products table - جدول المنتجات (الأدوية)
class Products extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 2, max: 200)();
  TextColumn get barcode => text().nullable().unique()();
  TextColumn get description => text().nullable()();
  IntColumn get categoryId =>
      integer().nullable().references(Categories, #id)();
  TextColumn get manufacturer => text().nullable()();
  RealColumn get purchasePrice => real()();
  RealColumn get sellingPrice => real()();
  RealColumn get quantity => real().withDefault(const Constant(0))();
  RealColumn get reorderLevel =>
      real().withDefault(const Constant(10))(); // حد إعادة الطلب
  DateTimeColumn get expiryDate => dateTime().nullable()();
  TextColumn get imagePath => text().nullable()();
  TextColumn get unit => text().withDefault(const Constant('قطعة'))(); // الوحدة
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

// Customers table - العملاء
class Customers extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 2, max: 100)();
  TextColumn get phone => text().nullable()();
  TextColumn get address => text().nullable()();
  TextColumn get email => text().nullable()();
  RealColumn get accountBalance =>
      real().withDefault(const Constant(0))(); // الرصيد
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

// Suppliers table - الموردين
class Suppliers extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 2, max: 100)();
  TextColumn get phone => text().nullable()();
  TextColumn get address => text().nullable()();
  TextColumn get email => text().nullable()();
  RealColumn get accountBalance =>
      real().withDefault(const Constant(0))(); // الرصيد
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

// Sales table - المبيعات
class Sales extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get customerId => integer().nullable().references(Customers, #id)();
  IntColumn get userId => integer().references(Users, #id)();
  RealColumn get totalAmount => real()();
  RealColumn get discount => real().withDefault(const Constant(0))();
  RealColumn get finalAmount => real()();
  TextColumn get paymentMethod => text()(); // 'cash', 'card', 'credit'
  TextColumn get notes => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

// SaleItems table - عناصر الفاتورة
class SaleItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get saleId =>
      integer().references(Sales, #id, onDelete: KeyAction.cascade)();
  IntColumn get productId => integer().references(Products, #id)();
  RealColumn get quantity => real()();
  RealColumn get unitPrice => real()();
  RealColumn get totalPrice => real()();
  RealColumn get discount => real().withDefault(const Constant(0))();
}

// Purchases table - المشتريات من الموردين
class Purchases extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get supplierId => integer().references(Suppliers, #id)();
  IntColumn get userId => integer().references(Users, #id)();
  RealColumn get totalAmount => real()();
  TextColumn get paymentMethod => text()(); // 'cash', 'card', 'credit'
  TextColumn get notes => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

// PurchaseItems table - عناصر الشراء
class PurchaseItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get purchaseId =>
      integer().references(Purchases, #id, onDelete: KeyAction.cascade)();
  IntColumn get productId => integer().references(Products, #id)();
  RealColumn get quantity => real()();
  RealColumn get unitPrice => real()();
  RealColumn get totalPrice => real()();
}

// StockMovements table - حركة المخزون
class StockMovements extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get productId => integer().references(Products, #id)();
  TextColumn get movementType => text()(); // 'in', 'out', 'adjustment'
  RealColumn get quantity => real()();
  RealColumn get previousQuantity => real()();
  RealColumn get newQuantity => real()();
  TextColumn get reason => text().nullable()();
  IntColumn get userId => integer().nullable().references(Users, #id)();
  IntColumn get referenceId => integer().nullable()(); // رقم الفاتورة أو الشراء
  TextColumn get referenceType =>
      text().nullable()(); // 'sale', 'purchase', 'adjustment'
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

// ============ Database ============

@DriftDatabase(
  tables: [
    Users,
    Categories,
    Products,
    Customers,
    Suppliers,
    Sales,
    SaleItems,
    Purchases,
    PurchaseItems,
    StockMovements,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();

        // إضافة مستخدم افتراضي (admin)
        await into(users).insert(
          UsersCompanion.insert(
            username: 'admin',
            passwordHash: _hashPassword('admin123'),
            fullName: 'المدير العام',
            role: 'admin',
          ),
        );

        // إضافة مستخدم افتراضي (cashier)
        await into(users).insert(
          UsersCompanion.insert(
            username: 'cashier',
            passwordHash: _hashPassword('cashier123'),
            fullName: 'موظف الكاشير',
            role: 'cashier',
          ),
        );

        // إضافة مستخدم افتراضي (warehouse)
        await into(users).insert(
          UsersCompanion.insert(
            username: 'warehouse',
            passwordHash: _hashPassword('warehouse123'),
            fullName: 'أمين المخزن',
            role: 'warehouse',
          ),
        );

        // إضافة تصنيفات افتراضية
        final defaultCategories = [
          'مضادات حيوية',
          'مسكنات',
          'أدوية القلب',
          'أدوية الضغط',
          'فيتامينات',
          'أدوية السكري',
          'مستلزمات طبية',
          'أخرى',
        ];

        for (final category in defaultCategories) {
          await into(categories).insert(
            CategoriesCompanion.insert(name: category, description: Value('')),
          );
        }
      },
      onUpgrade: (Migrator m, int from, int to) async {
        if (from < 2) {
          // Add new columns to Users table
          await m.addColumn(users, users.email);
          await m.addColumn(users, users.phone);
          await m.addColumn(users, users.updatedAt);

          // Seed missing users if they don't exist
          final existingUsers = await select(users).get();
          final usernames = existingUsers.map((u) => u.username).toSet();

          if (!usernames.contains('cashier')) {
            await into(users).insert(
              UsersCompanion.insert(
                username: 'cashier',
                passwordHash: _hashPassword('cashier123'),
                fullName: 'موظف الكاشير',
                role: 'cashier',
              ),
            );
          }

          if (!usernames.contains('warehouse')) {
            await into(users).insert(
              UsersCompanion.insert(
                username: 'warehouse',
                passwordHash: _hashPassword('warehouse123'),
                fullName: 'أمين المخزن',
                role: 'warehouse',
              ),
            );
          }
        }
      },
    );
  }

  // دالة بسيطة لتشفير كلمة المرور (في الإنتاج استخدم crypto أو bcrypt)
  String _hashPassword(String password) {
    return password; // TODO: implement proper hashing with crypto package
  }

  /// Seed initial products (120 pharmacy products) - call once on first run
  Future<void> seedInitialProducts() async {
    // Check if products already exist
    final existingProducts = await select(products).get();
    if (existingProducts.isNotEmpty) {
      print('✅ المنتجات موجودة مسبقاً (${existingProducts.length} منتج)');
      return;
    }

    print('🚀 جاري إضافة 120 منتج صيدلاني...');

    final productsList = [
      // مسكنات (8)
      {
        'name': 'بنادول اكسترا',
        'barcode': '6281007001001',
        'price': 15.0,
        'cost': 10.0,
        'qty': 100,
        'reorder': 20,
      },
      {
        'name': 'بروفين 400 مجم',
        'barcode': '6281007001002',
        'price': 18.0,
        'cost': 12.0,
        'qty': 80,
        'reorder': 15,
      },
      {
        'name': 'كتافلام 50 مجم',
        'barcode': '6281007001003',
        'price': 22.0,
        'cost': 15.0,
        'qty': 60,
        'reorder': 15,
      },
      {
        'name': 'فولتارين 75 مجم',
        'barcode': '6281007001004',
        'price': 25.0,
        'cost': 18.0,
        'qty': 50,
        'reorder': 10,
      },
      {
        'name': 'بارامول',
        'barcode': '6281007001005',
        'price': 12.0,
        'cost': 8.0,
        'qty': 120,
        'reorder': 25,
      },
      {
        'name': 'أدول',
        'barcode': '6281007001006',
        'price': 10.0,
        'cost': 6.0,
        'qty': 150,
        'reorder': 30,
      },
      {
        'name': 'سيفامول شراب',
        'barcode': '6281007001007',
        'price': 14.0,
        'cost': 9.0,
        'qty': 70,
        'reorder': 15,
      },
      {
        'name': 'نوفالدول لبوس',
        'barcode': '6281007001008',
        'price': 16.0,
        'cost': 11.0,
        'qty': 40,
        'reorder': 10,
      },
      // مضادات حيوية (8)
      {
        'name': 'أوجمنتين 1 جم',
        'barcode': '6281007002001',
        'price': 65.0,
        'cost': 45.0,
        'qty': 30,
        'reorder': 10,
      },
      {
        'name': 'كلافوكس 1 جم',
        'barcode': '6281007002002',
        'price': 55.0,
        'cost': 38.0,
        'qty': 40,
        'reorder': 10,
      },
      {
        'name': 'زيثروماكس 500 مجم',
        'barcode': '6281007002003',
        'price': 48.0,
        'cost': 35.0,
        'qty': 25,
        'reorder': 8,
      },
      {
        'name': 'فلاجيل 500 مجم',
        'barcode': '6281007002004',
        'price': 20.0,
        'cost': 14.0,
        'qty': 60,
        'reorder': 15,
      },
      {
        'name': 'سيبروفلوكساسين 500',
        'barcode': '6281007002005',
        'price': 28.0,
        'cost': 19.0,
        'qty': 45,
        'reorder': 12,
      },
      {
        'name': 'أموكسيل 500 مجم',
        'barcode': '6281007002006',
        'price': 18.0,
        'cost': 12.0,
        'qty': 70,
        'reorder': 15,
      },
      {
        'name': 'يونيكتام 750 مجم',
        'barcode': '6281007002007',
        'price': 42.0,
        'cost': 30.0,
        'qty': 35,
        'reorder': 10,
      },
      {
        'name': 'ميجاموكس شراب',
        'barcode': '6281007002008',
        'price': 32.0,
        'cost': 22.0,
        'qty': 50,
        'reorder': 12,
      },
      // جهاز هضمي (8)
      {
        'name': 'انتينال كبسول',
        'barcode': '6281007003001',
        'price': 22.0,
        'cost': 15.0,
        'qty': 80,
        'reorder': 20,
      },
      {
        'name': 'فلاجنتيل شراب',
        'barcode': '6281007003002',
        'price': 18.0,
        'cost': 12.0,
        'qty': 60,
        'reorder': 15,
      },
      {
        'name': 'نيكسيوم 40 مجم',
        'barcode': '6281007003003',
        'price': 85.0,
        'cost': 60.0,
        'qty': 25,
        'reorder': 8,
      },
      {
        'name': 'كونترولوك 40 مجم',
        'barcode': '6281007003004',
        'price': 35.0,
        'cost': 24.0,
        'qty': 50,
        'reorder': 12,
      },
      {
        'name': 'موتيليوم 10 مجم',
        'barcode': '6281007003005',
        'price': 28.0,
        'cost': 19.0,
        'qty': 45,
        'reorder': 10,
      },
      {
        'name': 'دانزن أقراص',
        'barcode': '6281007003006',
        'price': 24.0,
        'cost': 16.0,
        'qty': 55,
        'reorder': 12,
      },
      {
        'name': 'جافيسكون شراب',
        'barcode': '6281007003007',
        'price': 26.0,
        'cost': 18.0,
        'qty': 40,
        'reorder': 10,
      },
      {
        'name': 'ستربتوكين',
        'barcode': '6281007003008',
        'price': 16.0,
        'cost': 11.0,
        'qty': 70,
        'reorder': 15,
      },
      // فيتامينات (10)
      {
        'name': 'فيتاماكس بلس',
        'barcode': '6281007004001',
        'price': 45.0,
        'cost': 30.0,
        'qty': 100,
        'reorder': 20,
      },
      {
        'name': 'سنتروم',
        'barcode': '6281007004002',
        'price': 120.0,
        'cost': 85.0,
        'qty': 40,
        'reorder': 10,
      },
      {
        'name': 'فيتامين د 50000',
        'barcode': '6281007004003',
        'price': 35.0,
        'cost': 24.0,
        'qty': 80,
        'reorder': 20,
      },
      {
        'name': 'كالسيوم د 600',
        'barcode': '6281007004004',
        'price': 38.0,
        'cost': 26.0,
        'qty': 70,
        'reorder': 15,
      },
      {
        'name': 'أوميجا 3',
        'barcode': '6281007004005',
        'price': 55.0,
        'cost': 38.0,
        'qty': 60,
        'reorder': 15,
      },
      {
        'name': 'فيروجلوبين',
        'barcode': '6281007004006',
        'price': 42.0,
        'cost': 29.0,
        'qty': 75,
        'reorder': 18,
      },
      {
        'name': 'حديد فوليك أسيد',
        'barcode': '6281007004007',
        'price': 18.0,
        'cost': 12.0,
        'qty': 90,
        'reorder': 20,
      },
      {
        'name': 'زنك أقراص',
        'barcode': '6281007004008',
        'price': 22.0,
        'cost': 15.0,
        'qty': 85,
        'reorder': 18,
      },
      {
        'name': 'فيتامين سي 1000',
        'barcode': '6281007004009',
        'price': 32.0,
        'cost': 22.0,
        'qty': 95,
        'reorder': 20,
      },
      {
        'name': 'مالتي فيتامين شراب',
        'barcode': '6281007004010',
        'price': 28.0,
        'cost': 19.0,
        'qty': 65,
        'reorder': 15,
      },
      // برد وإنفلونزا (8)
      {
        'name': 'كونجستال',
        'barcode': '6281007005001',
        'price': 12.0,
        'cost': 8.0,
        'qty': 150,
        'reorder': 30,
      },
      {
        'name': 'كومتركس',
        'barcode': '6281007005002',
        'price': 14.0,
        'cost': 9.0,
        'qty': 120,
        'reorder': 25,
      },
      {
        'name': '123 شراب',
        'barcode': '6281007005003',
        'price': 16.0,
        'cost': 11.0,
        'qty': 100,
        'reorder': 20,
      },
      {
        'name': 'فلورست أقراص',
        'barcode': '6281007005004',
        'price': 13.0,
        'cost': 9.0,
        'qty': 130,
        'reorder': 25,
      },
      {
        'name': 'نايت كولد',
        'barcode': '6281007005005',
        'price': 15.0,
        'cost': 10.0,
        'qty': 90,
        'reorder': 20,
      },
      {
        'name': 'باور كولد اند فلو',
        'barcode': '6281007005006',
        'price': 11.0,
        'cost': 7.0,
        'qty': 110,
        'reorder': 22,
      },
      {
        'name': 'توسكان شراب',
        'barcode': '6281007005007',
        'price': 18.0,
        'cost': 12.0,
        'qty': 70,
        'reorder': 15,
      },
      {
        'name': 'بروسبان شراب',
        'barcode': '6281007005008',
        'price': 24.0,
        'cost': 16.0,
        'qty': 55,
        'reorder': 12,
      },
      // حساسية (6)
      {
        'name': 'تلفاست 180',
        'barcode': '6281007006001',
        'price': 48.0,
        'cost': 33.0,
        'qty': 60,
        'reorder': 15,
      },
      {
        'name': 'زيرتك 10 مجم',
        'barcode': '6281007006002',
        'price': 32.0,
        'cost': 22.0,
        'qty': 75,
        'reorder': 18,
      },
      {
        'name': 'كلاريتين',
        'barcode': '6281007006003',
        'price': 38.0,
        'cost': 26.0,
        'qty': 65,
        'reorder': 15,
      },
      {
        'name': 'هستوب',
        'barcode': '6281007006004',
        'price': 18.0,
        'cost': 12.0,
        'qty': 85,
        'reorder': 18,
      },
      {
        'name': 'افيل شراب',
        'barcode': '6281007006005',
        'price': 14.0,
        'cost': 9.0,
        'qty': 70,
        'reorder': 15,
      },
      {
        'name': 'لوراتادين 10',
        'barcode': '6281007006006',
        'price': 16.0,
        'cost': 11.0,
        'qty': 90,
        'reorder': 20,
      },
      // كحة (5)
      {
        'name': 'ميوكوسولفان',
        'barcode': '6281007007001',
        'price': 22.0,
        'cost': 15.0,
        'qty': 60,
        'reorder': 15,
      },
      {
        'name': 'كافوسيد شراب',
        'barcode': '6281007007002',
        'price': 18.0,
        'cost': 12.0,
        'qty': 75,
        'reorder': 15,
      },
      {
        'name': 'توبلكسيل شراب',
        'barcode': '6281007007003',
        'price': 20.0,
        'cost': 14.0,
        'qty': 65,
        'reorder': 15,
      },
      {
        'name': 'نوتوسيل شراب',
        'barcode': '6281007007004',
        'price': 16.0,
        'cost': 11.0,
        'qty': 80,
        'reorder': 18,
      },
      {
        'name': 'بلسم للكحة',
        'barcode': '6281007007005',
        'price': 14.0,
        'cost': 9.0,
        'qty': 70,
        'reorder': 15,
      },
      // قلب وأوعية (5)
      {
        'name': 'كونكور 5 مجم',
        'barcode': '6281007008001',
        'price': 55.0,
        'cost': 38.0,
        'qty': 40,
        'reorder': 10,
      },
      {
        'name': 'نورفاسك 5 مجم',
        'barcode': '6281007008002',
        'price': 48.0,
        'cost': 33.0,
        'qty': 45,
        'reorder': 12,
      },
      {
        'name': 'اسبرين كارديو',
        'barcode': '6281007008003',
        'price': 12.0,
        'cost': 8.0,
        'qty': 100,
        'reorder': 20,
      },
      {
        'name': 'بلافيكس 75',
        'barcode': '6281007008004',
        'price': 85.0,
        'cost': 60.0,
        'qty': 30,
        'reorder': 8,
      },
      {
        'name': 'كابوتين 25',
        'barcode': '6281007008005',
        'price': 16.0,
        'cost': 11.0,
        'qty': 70,
        'reorder': 15,
      },
      // سكري (6)
      {
        'name': 'جلوكوفاج 500',
        'barcode': '6281007009001',
        'price': 22.0,
        'cost': 15.0,
        'qty': 80,
        'reorder': 20,
      },
      {
        'name': 'جلوكوفاج 850',
        'barcode': '6281007009002',
        'price': 28.0,
        'cost': 19.0,
        'qty': 70,
        'reorder': 18,
      },
      {
        'name': 'اماريل 2 مجم',
        'barcode': '6281007009003',
        'price': 42.0,
        'cost': 29.0,
        'qty': 50,
        'reorder': 12,
      },
      {
        'name': 'جانوميت 50/500',
        'barcode': '6281007009004',
        'price': 95.0,
        'cost': 67.0,
        'qty': 30,
        'reorder': 8,
      },
      {
        'name': 'نوفورابيد إبر',
        'barcode': '6281007009005',
        'price': 280.0,
        'cost': 200.0,
        'qty': 15,
        'reorder': 5,
      },
      {
        'name': 'لانتوس إبر',
        'barcode': '6281007009006',
        'price': 320.0,
        'cost': 230.0,
        'qty': 12,
        'reorder': 5,
      },
      // مستلزمات (10)
      {
        'name': 'قفازات طبية (علبة)',
        'barcode': '6281007010001',
        'price': 45.0,
        'cost': 30.0,
        'qty': 50,
        'reorder': 10,
      },
      {
        'name': 'كمامات طبية (علبة)',
        'barcode': '6281007010002',
        'price': 35.0,
        'cost': 22.0,
        'qty': 60,
        'reorder': 15,
      },
      {
        'name': 'شاش طبي',
        'barcode': '6281007010003',
        'price': 8.0,
        'cost': 5.0,
        'qty': 100,
        'reorder': 20,
      },
      {
        'name': 'قطن طبي',
        'barcode': '6281007010004',
        'price': 12.0,
        'cost': 8.0,
        'qty': 80,
        'reorder': 18,
      },
      {
        'name': 'لاصق طبي',
        'barcode': '6281007010005',
        'price': 6.0,
        'cost': 4.0,
        'qty': 120,
        'reorder': 25,
      },
      {
        'name': 'محقن 5 سم',
        'barcode': '6281007010006',
        'price': 3.0,
        'cost': 2.0,
        'qty': 200,
        'reorder': 40,
      },
      {
        'name': 'محقن أنسولين',
        'barcode': '6281007010007',
        'price': 4.0,
        'cost': 2.5,
        'qty': 150,
        'reorder': 30,
      },
      {
        'name': 'مقياس حرارة رقمي',
        'barcode': '6281007010008',
        'price': 65.0,
        'cost': 45.0,
        'qty': 25,
        'reorder': 8,
      },
      {
        'name': 'جهاز قياس ضغط',
        'barcode': '6281007010009',
        'price': 280.0,
        'cost': 195.0,
        'qty': 10,
        'reorder': 3,
      },
      {
        'name': 'جهاز قياس سكر',
        'barcode': '6281007010010',
        'price': 350.0,
        'cost': 245.0,
        'qty': 8,
        'reorder': 3,
      },
      // مطهرات (5)
      {
        'name': 'بيتادين محلول',
        'barcode': '6281007011001',
        'price': 18.0,
        'cost': 12.0,
        'qty': 70,
        'reorder': 15,
      },
      {
        'name': 'كحول طبي 70%',
        'barcode': '6281007011002',
        'price': 15.0,
        'cost': 10.0,
        'qty': 90,
        'reorder': 20,
      },
      {
        'name': 'ديتول سائل',
        'barcode': '6281007011003',
        'price': 28.0,
        'cost': 19.0,
        'qty': 60,
        'reorder': 15,
      },
      {
        'name': 'معقم يدين جل',
        'barcode': '6281007011004',
        'price': 22.0,
        'cost': 15.0,
        'qty': 80,
        'reorder': 18,
      },
      {
        'name': 'ماء أكسجين',
        'barcode': '6281007011005',
        'price': 8.0,
        'cost': 5.0,
        'qty': 100,
        'reorder': 20,
      },
      // عناية بالبشرة (6) + قطرات عين (5) + أطفال (7) + جهاز تنفسي (4) + موضعية (4) + فم (5) + حقن (5)
      {
        'name': 'كريم بانثينول',
        'barcode': '6281007012001',
        'price': 32.0,
        'cost': 22.0,
        'qty': 50,
        'reorder': 12,
      },
      {
        'name': 'فيوسيدين مرهم',
        'barcode': '6281007012002',
        'price': 28.0,
        'cost': 19.0,
        'qty': 45,
        'reorder': 10,
      },
      {
        'name': 'كريم ميبو للحروق',
        'barcode': '6281007012003',
        'price': 42.0,
        'cost': 29.0,
        'qty': 40,
        'reorder': 10,
      },
      {
        'name': 'فازلين طبي',
        'barcode': '6281007012004',
        'price': 18.0,
        'cost': 12.0,
        'qty': 60,
        'reorder': 15,
      },
      {
        'name': 'لوشن كالامينا',
        'barcode': '6281007012005',
        'price': 14.0,
        'cost': 9.0,
        'qty': 55,
        'reorder': 12,
      },
      {
        'name': 'كريم مرطب',
        'barcode': '6281007012006',
        'price': 38.0,
        'cost': 26.0,
        'qty': 50,
        'reorder': 12,
      },
      {
        'name': 'فيزميد قطرة',
        'barcode': '6281007013001',
        'price': 18.0,
        'cost': 12.0,
        'qty': 60,
        'reorder': 15,
      },
      {
        'name': 'توبريكس قطرة',
        'barcode': '6281007013002',
        'price': 24.0,
        'cost': 16.0,
        'qty': 50,
        'reorder': 12,
      },
      {
        'name': 'هاي فريش قطرة',
        'barcode': '6281007013003',
        'price': 16.0,
        'cost': 11.0,
        'qty': 70,
        'reorder': 15,
      },
      {
        'name': 'سيستان قطرة',
        'barcode': '6281007013004',
        'price': 45.0,
        'cost': 31.0,
        'qty': 35,
        'reorder': 10,
      },
      {
        'name': 'اوبتيف قطرة',
        'barcode': '6281007013005',
        'price': 52.0,
        'cost': 36.0,
        'qty': 30,
        'reorder': 8,
      },
      {
        'name': 'سيتال شراب',
        'barcode': '6281007014001',
        'price': 12.0,
        'cost': 8.0,
        'qty': 100,
        'reorder': 20,
      },
      {
        'name': 'زنكترون شراب',
        'barcode': '6281007014002',
        'price': 16.0,
        'cost': 11.0,
        'qty': 80,
        'reorder': 18,
      },
      {
        'name': 'فيتافوس شراب',
        'barcode': '6281007014003',
        'price': 18.0,
        'cost': 12.0,
        'qty': 70,
        'reorder': 15,
      },
      {
        'name': 'دنتينوكس جل',
        'barcode': '6281007014004',
        'price': 22.0,
        'cost': 15.0,
        'qty': 60,
        'reorder': 15,
      },
      {
        'name': 'جريب ووتر',
        'barcode': '6281007014005',
        'price': 14.0,
        'cost': 9.0,
        'qty': 75,
        'reorder': 15,
      },
      {
        'name': 'بيبي رست كريم',
        'barcode': '6281007014006',
        'price': 28.0,
        'cost': 19.0,
        'qty': 50,
        'reorder': 12,
      },
      {
        'name': 'كالسيوم للأطفال شراب',
        'barcode': '6281007014007',
        'price': 24.0,
        'cost': 16.0,
        'qty': 55,
        'reorder': 12,
      },
      {
        'name': 'فنتولين بخاخ',
        'barcode': '6281007015001',
        'price': 42.0,
        'cost': 29.0,
        'qty': 40,
        'reorder': 10,
      },
      {
        'name': 'سيريتايد بخاخ',
        'barcode': '6281007015002',
        'price': 185.0,
        'cost': 130.0,
        'qty': 15,
        'reorder': 5,
      },
      {
        'name': 'بخاخ سينجوليير',
        'barcode': '6281007015003',
        'price': 95.0,
        'cost': 67.0,
        'qty': 25,
        'reorder': 8,
      },
      {
        'name': 'منثول استنشاق',
        'barcode': '6281007015004',
        'price': 12.0,
        'cost': 8.0,
        'qty': 80,
        'reorder': 18,
      },
      {
        'name': 'فولتارين جل',
        'barcode': '6281007016001',
        'price': 38.0,
        'cost': 26.0,
        'qty': 45,
        'reorder': 10,
      },
      {
        'name': 'موفاليس جل',
        'barcode': '6281007016002',
        'price': 42.0,
        'cost': 29.0,
        'qty': 40,
        'reorder': 10,
      },
      {
        'name': 'ريباريل جل',
        'barcode': '6281007016003',
        'price': 32.0,
        'cost': 22.0,
        'qty': 50,
        'reorder': 12,
      },
      {
        'name': 'لصقة سالونباس',
        'barcode': '6281007016004',
        'price': 18.0,
        'cost': 12.0,
        'qty': 60,
        'reorder': 15,
      },
      {
        'name': 'غسول فم ليسترين',
        'barcode': '6281007017001',
        'price': 45.0,
        'cost': 31.0,
        'qty': 40,
        'reorder': 10,
      },
      {
        'name': 'معجون سنسوداين',
        'barcode': '6281007017002',
        'price': 38.0,
        'cost': 26.0,
        'qty': 50,
        'reorder': 12,
      },
      {
        'name': 'فرشاة أسنان طبية',
        'barcode': '6281007017003',
        'price': 22.0,
        'cost': 15.0,
        'qty': 70,
        'reorder': 15,
      },
      {
        'name': 'خيط أسنان',
        'barcode': '6281007017004',
        'price': 16.0,
        'cost': 11.0,
        'qty': 60,
        'reorder': 15,
      },
      {
        'name': 'جل للثة',
        'barcode': '6281007017005',
        'price': 24.0,
        'cost': 16.0,
        'qty': 45,
        'reorder': 10,
      },
      {
        'name': 'هيموجيت حقن',
        'barcode': '6281007018001',
        'price': 22.0,
        'cost': 15.0,
        'qty': 50,
        'reorder': 12,
      },
      {
        'name': 'ديكلاك حقن',
        'barcode': '6281007018002',
        'price': 18.0,
        'cost': 12.0,
        'qty': 60,
        'reorder': 15,
      },
      {
        'name': 'فيتامين ب المركب حقن',
        'barcode': '6281007018003',
        'price': 12.0,
        'cost': 8.0,
        'qty': 70,
        'reorder': 15,
      },
      {
        'name': 'افيل حقن',
        'barcode': '6281007018004',
        'price': 8.0,
        'cost': 5.0,
        'qty': 80,
        'reorder': 18,
      },
      {
        'name': 'نوفالدول حقن',
        'barcode': '6281007018005',
        'price': 6.0,
        'cost': 4.0,
        'qty': 90,
        'reorder': 20,
      },
    ];

    int added = 0;
    for (final p in productsList) {
      try {
        await into(products).insert(
          ProductsCompanion.insert(
            name: p['name'] as String,
            purchasePrice: p['cost'] as double,
            sellingPrice: p['price'] as double,
            barcode: Value(p['barcode'] as String),
            quantity: Value((p['qty'] as int).toDouble()),
            reorderLevel: Value((p['reorder'] as int).toDouble()),
          ),
          mode: InsertMode.insertOrIgnore,
        );
        added++;
      } catch (e) {
        print('⚠️ خطأ في إضافة ${p['name']}: $e');
      }
    }

    print('✅ تمت إضافة $added منتج بنجاح!');
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'pharmacy_pos.db'));
    return NativeDatabase(file);
  });
}

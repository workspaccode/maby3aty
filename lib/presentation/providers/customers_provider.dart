import 'package:drift/drift.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/datasources/local/database.dart' as db;
import '../../domain/entities/customer.dart';
import '../providers/auth_provider.dart';

part 'customers_provider.g.dart';

// Customers Repository Provider
@riverpod
class CustomersRepository extends _$CustomersRepository {
  @override
  Future<List<Customer>> build() async {
    return await _loadCustomers();
  }

  Future<List<Customer>> _loadCustomers() async {
    final database = ref.read(databaseProvider);
    final results = await database.select(database.customers).get();

    return results.map((row) {
      return Customer(
        id: row.id,
        name: row.name,
        phone: row.phone,
        address: row.address,
        email: row.email,
        accountBalance: row.accountBalance,
        createdAt: row.createdAt,
      );
    }).toList();
  }

  /// Add a new customer
  Future<Customer> addCustomer({
    required String name,
    String? phone,
    String? address,
    String? email,
  }) async {
    final database = ref.read(databaseProvider);

    final customerId = await database
        .into(database.customers)
        .insert(
          db.CustomersCompanion.insert(
            name: name,
            phone: phone != null ? Value(phone) : const Value.absent(),
            address: address != null ? Value(address) : const Value.absent(),
            email: email != null ? Value(email) : const Value.absent(),
          ),
        );

    // Reload to get the created customer
    final customer = await (database.select(
      database.customers,
    )..where((c) => c.id.equals(customerId))).getSingle();

    ref.invalidateSelf();

    return Customer(
      id: customer.id,
      name: customer.name,
      phone: customer.phone,
      address: customer.address,
      email: customer.email,
      accountBalance: customer.accountBalance,
      createdAt: customer.createdAt,
    );
  }

  /// Update existing customer
  Future<void> updateCustomer({
    required int id,
    required String name,
    String? phone,
    String? address,
    String? email,
  }) async {
    final database = ref.read(databaseProvider);

    await (database.update(
      database.customers,
    )..where((c) => c.id.equals(id))).write(
      db.CustomersCompanion(
        name: Value(name),
        phone: phone != null ? Value(phone) : const Value.absent(),
        address: address != null ? Value(address) : const Value.absent(),
        email: email != null ? Value(email) : const Value.absent(),
      ),
    );

    ref.invalidateSelf();
  }

  /// Delete customer
  Future<void> deleteCustomer(int id) async {
    final database = ref.read(databaseProvider);

    await (database.delete(
      database.customers,
    )..where((c) => c.id.equals(id))).go();

    ref.invalidateSelf();
  }

  /// Get customer by ID
  Future<Customer?> getCustomer(int id) async {
    final database = ref.read(databaseProvider);

    final customer = await (database.select(
      database.customers,
    )..where((c) => c.id.equals(id))).getSingleOrNull();

    if (customer == null) return null;

    return Customer(
      id: customer.id,
      name: customer.name,
      phone: customer.phone,
      address: customer.address,
      email: customer.email,
      accountBalance: customer.accountBalance,
      createdAt: customer.createdAt,
    );
  }

  /// Search customers by name or phone
  Future<List<Customer>> searchCustomers(String query) async {
    final database = ref.read(databaseProvider);

    final results = await (database.select(
      database.customers,
    )..where((c) => c.name.contains(query) | c.phone.contains(query))).get();

    return results.map((row) {
      return Customer(
        id: row.id,
        name: row.name,
        phone: row.phone,
        address: row.address,
        email: row.email,
        accountBalance: row.accountBalance,
        createdAt: row.createdAt,
      );
    }).toList();
  }
}

// Search Query Provider
@riverpod
class CustomerSearchQuery extends _$CustomerSearchQuery {
  @override
  String build() => '';

  void setQuery(String query) {
    state = query;
  }
}

// Filtered Customers Provider
@riverpod
List<Customer> filteredCustomers(Ref ref) {
  final customers = ref.watch(customersRepositoryProvider).value ?? [];
  final searchQuery = ref.watch(customerSearchQueryProvider).toLowerCase();

  if (searchQuery.isEmpty) {
    return customers;
  }

  return customers.where((customer) {
    return customer.name.toLowerCase().contains(searchQuery) ||
        (customer.phone?.toLowerCase().contains(searchQuery) ?? false) ||
        (customer.email?.toLowerCase().contains(searchQuery) ?? false);
  }).toList();
}

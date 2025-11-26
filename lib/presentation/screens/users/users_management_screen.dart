import 'package:drift/drift.dart' as drift;
import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:pharmacy_pos/data/datasources/local/database.dart' as db;
import 'package:pharmacy_pos/data/datasources/local/database.dart';

import '../../../core/extensions/showSnackbar.dart';
import '../../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';

class UsersManagementScreen extends ConsumerStatefulWidget {
  const UsersManagementScreen({super.key});

  @override
  ConsumerState<UsersManagementScreen> createState() =>
      _UsersManagementScreenState();
}

class _UsersManagementScreenState extends ConsumerState<UsersManagementScreen> {
  List<db.User> _users = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    setState(() => _isLoading = true);
    try {
      final database = ref.read(databaseProvider);
      final users = await database.select(database.users).get();
      setState(() {
        _users = users;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ShowSnackbar(context).showSnackbar('فشل تحميل المستخدمين: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ScaffoldPage(
      header: PageHeader(
        title: const Text('إدارة المستخدمين'),
        commandBar: CommandBar(
          primaryItems: [
            CommandBarButton(
              icon: const Icon(FluentIcons.add),
              label: const Text('إضافة مستخدم'),
              onPressed: () => _showUserDialog(),
            ),
            CommandBarButton(
              icon: const Icon(FluentIcons.refresh),
              label: const Text('تحديث'),
              onPressed: _loadUsers,
            ),

            CommandBarButton(
              icon: const Icon(FluentIcons.arrow_up_right_mirrored8),
              label: const Text('رجوع'),
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
      content: _isLoading
          ? const Center(child: ProgressRing())
          : _users.isEmpty
          ? const Center(child: Text('لا يوجد مستخدمين'))
          : ListView.builder(
              padding: const EdgeInsets.all(AppTheme.paddingMedium),
              itemCount: _users.length,
              itemBuilder: (context, index) {
                final user = _users[index];
                return _UserCard(
                  user: user,
                  onEdit: () => _showUserDialog(user: user),
                  onDelete: () => _deleteUser(user),
                  onToggleStatus: () => _toggleUserStatus(user),
                );
              },
            ),
    );
  }

  Future<void> _showUserDialog({db.User? user}) async {
    final isEditing = user != null;
    final nameController = TextEditingController(text: user?.fullName ?? '');
    final usernameController = TextEditingController(
      text: user?.username ?? '',
    );
    final emailController = TextEditingController(text: user?.email ?? '');
    final phoneController = TextEditingController(text: user?.phone ?? '');
    final passwordController = TextEditingController();
    String selectedRole = user?.role ?? 'cashier';

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => ContentDialog(
        constraints: const BoxConstraints(maxWidth: 500),
        title: Text(isEditing ? 'تعديل مستخدم' : 'إضافة مستخدم جديد'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InfoLabel(
                label: 'الاسم الكامل',
                child: TextBox(
                  controller: nameController,
                  placeholder: 'أدخل الاسم الكامل',
                ),
              ),
              const SizedBox(height: 16),
              InfoLabel(
                label: 'اسم المستخدم',
                child: TextBox(
                  controller: usernameController,
                  placeholder: 'أدخل اسم المستخدم',
                  enabled: !isEditing,
                ),
              ),
              const SizedBox(height: 16),
              InfoLabel(
                label: 'البريد الإلكتروني',
                child: TextBox(
                  controller: emailController,
                  placeholder: 'أدخل البريد الإلكتروني',
                ),
              ),
              const SizedBox(height: 16),
              InfoLabel(
                label: 'رقم الهاتف',
                child: TextBox(
                  controller: phoneController,
                  placeholder: 'أدخل رقم الهاتف',
                ),
              ),
              const SizedBox(height: 16),
              if (!isEditing) ...[
                InfoLabel(
                  label: 'كلمة المرور',
                  child: PasswordBox(
                    controller: passwordController,
                    placeholder: 'أدخل كلمة المرور',
                  ),
                ),
                const SizedBox(height: 16),
              ],
              InfoLabel(
                label: 'الصلاحية',
                child: StatefulBuilder(
                  builder: (context, setState) => ComboBox<String>(
                    value: selectedRole,
                    items: const [
                      ComboBoxItem(value: 'admin', child: Text('مدير النظام')),
                      ComboBoxItem(value: 'cashier', child: Text('كاشير')),
                      ComboBoxItem(
                        value: 'warehouse',
                        child: Text('مسؤول المخزن'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => selectedRole = value);
                      }
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          Button(
            child: const Text('إلغاء'),
            onPressed: () => Navigator.pop(context, false),
          ),
          FilledButton(
            child: Text(isEditing ? 'حفظ' : 'إضافة'),
            onPressed: () {
              if (nameController.text.isEmpty ||
                  usernameController.text.isEmpty ||
                  (!isEditing && passwordController.text.isEmpty)) {
                return;
              }
              Navigator.pop(context, true);
            },
          ),
        ],
      ),
    );

    if (result == true) {
      try {
        final database = ref.read(databaseProvider);

        if (isEditing) {
          // Update user
          await (database.update(
            database.users,
          )..where((u) => u.id.equals(user.id))).write(
            UsersCompanion.insert(
              fullName: nameController.text,
              username: user.username,
              passwordHash: user.passwordHash,
              role: selectedRole,
              email: drift.Value(
                emailController.text.isEmpty ? null : emailController.text,
              ),
              phone: drift.Value(
                phoneController.text.isEmpty ? null : phoneController.text,
              ),
              isActive: drift.Value(user.isActive),
              createdAt: drift.Value(user.createdAt),
              updatedAt: drift.Value(DateTime.now()),
            ),
          );
        } else {
          // Add new user
          await database
              .into(database.users)
              .insert(
                UsersCompanion.insert(
                  fullName: nameController.text,
                  username: usernameController.text,
                  passwordHash:
                      passwordController.text, // Should be hashed in production
                  role: selectedRole,
                  email: drift.Value(
                    emailController.text.isEmpty ? null : emailController.text,
                  ),
                  phone: drift.Value(
                    phoneController.text.isEmpty ? null : phoneController.text,
                  ),
                  createdAt: drift.Value(DateTime.now()),
                  updatedAt: drift.Value(DateTime.now()),
                ),
              );
        }

        await _loadUsers();
        if (mounted) {
          ShowSnackbar(context).showSnackbar(
            isEditing ? 'تم تعديل المستخدم بنجاح' : 'تم إضافة المستخدم بنجاح',
          );
        }
      } catch (e) {
        if (mounted) {
          ShowSnackbar(context).showSnackbar('فشل حفظ المستخدم: $e');
        }
      }
    }
  }

  Future<void> _deleteUser(db.User user) async {
    final currentUser = ref.read(authProvider).value;
    if (currentUser?.id == user.id) {
      ShowSnackbar(context).showSnackbar('لا يمكنك حذف حسابك الخاص!');
      return;
    }

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => ContentDialog(
        title: const Text('حذف مستخدم'),
        content: Text('هل تريد حذف المستخدم "${user.fullName}"؟'),
        actions: [
          Button(
            child: const Text('إلغاء'),
            onPressed: () => Navigator.pop(context, false),
          ),
          FilledButton(
            child: const Text('حذف'),
            onPressed: () => Navigator.pop(context, true),
          ),
        ],
      ),
    );

    if (result == true) {
      try {
        final database = ref.read(databaseProvider);
        await (database.delete(
          database.users,
        )..where((u) => u.id.equals(user.id))).go();
        await _loadUsers();
        if (mounted) {
          ShowSnackbar(context).showSnackbar('تم حذف المستخدم بنجاح');
        }
      } catch (e) {
        if (mounted) {
          ShowSnackbar(context).showSnackbar('فشل حذف المستخدم: $e');
        }
      }
    }
  }

  Future<void> _toggleUserStatus(db.User user) async {
    try {
      final database = ref.read(databaseProvider);
      await (database.update(
        database.users,
      )..where((u) => u.id.equals(user.id))).write(
        UsersCompanion(
          isActive: drift.Value(!user.isActive),
          updatedAt: drift.Value(DateTime.now()),
        ),
      );
      await _loadUsers();
      if (mounted) {
        ShowSnackbar(context).showSnackbar(
          user.isActive ? 'تم تعطيل المستخدم' : 'تم تفعيل المستخدم',
        );
      }
    } catch (e) {
      if (mounted) {
        ShowSnackbar(context).showSnackbar('فشل تحديث حالة المستخدم: $e');
      }
    }
  }
}

class _UserCard extends StatelessWidget {
  final db.User user;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onToggleStatus;

  const _UserCard({
    required this.user,
    required this.onEdit,
    required this.onDelete,
    required this.onToggleStatus,
  });

  @override
  Widget build(BuildContext context) {
    final roleColor = _getRoleColor(user.role);
    final roleText = _getRoleText(user.role);

    return Card(
      margin: const EdgeInsets.only(bottom: AppTheme.paddingSmall),
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.paddingMedium),
        child: Row(
          children: [
            // Avatar
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: roleColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  user.fullName[0].toUpperCase(),
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: roleColor,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),

            // User Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        user.fullName,
                        style: AppTheme.titleMedium.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (!user.isActive)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.dangerLight,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            'معطّل',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '@${user.username}',
                    style: const TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: roleColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          roleText,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      if (user.email != null) ...[
                        Icon(
                          FluentIcons.mail,
                          size: 14,
                          color: Colors.grey[100],
                        ),
                        const SizedBox(width: 4),
                        Text(user.email!, style: const TextStyle(fontSize: 12)),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'تاريخ الإنشاء: ${DateFormat('yyyy-MM-dd').format(user.createdAt)}',
                    style: TextStyle(fontSize: 11, color: Colors.grey[100]),
                  ),
                ],
              ),
            ),

            // Actions
            Row(
              children: [
                IconButton(
                  icon: Icon(
                    user.isActive
                        ? FluentIcons.blocked12
                        : FluentIcons.check_mark,
                  ),
                  onPressed: onToggleStatus,
                ),
                IconButton(
                  icon: const Icon(FluentIcons.edit),
                  onPressed: onEdit,
                ),
                IconButton(
                  icon: const Icon(
                    FluentIcons.delete,
                    color: AppTheme.dangerLight,
                  ),
                  onPressed: onDelete,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getRoleColor(String role) {
    switch (role) {
      case 'admin':
        return AppTheme.dangerLight;
      case 'cashier':
        return AppTheme.primaryLight;
      case 'warehouse':
        return AppTheme.successLight;
      default:
        return Colors.grey;
    }
  }

  String _getRoleText(String role) {
    switch (role) {
      case 'admin':
        return 'مدير النظام';
      case 'cashier':
        return 'كاشير';
      case 'warehouse':
        return 'مسؤول المخزن';
      default:
        return role;
    }
  }
}

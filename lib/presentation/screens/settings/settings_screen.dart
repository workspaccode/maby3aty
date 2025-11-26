import 'dart:io';

import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../core/extensions/showSnackbar.dart';
import '../../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/products_provider.dart';
import '../users/users_management_screen.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _isBackingUp = false;

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).value;
    final themeMode = ref.watch(themeModeProvider);
    final isAdmin = user?.role == 'admin';

    return ScaffoldPage(
      header: const PageHeader(title: Text('الإعدادات')),
      content: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.paddingMedium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // General Settings
            _SettingsSection(
              title: 'الإعدادات العامة',
              icon: FluentIcons.settings,
              children: [
                _SettingsTile(
                  title: 'المظهر',
                  subtitle: themeMode == ThemeMode.light
                      ? 'فاتح'
                      : themeMode == ThemeMode.dark
                      ? 'داكن'
                      : 'تلقائي',
                  icon: FluentIcons.color,
                  trailing: ComboBox<ThemeMode>(
                    value: themeMode,
                    items: const [
                      ComboBoxItem(value: ThemeMode.light, child: Text('فاتح')),
                      ComboBoxItem(value: ThemeMode.dark, child: Text('داكن')),
                      ComboBoxItem(
                        value: ThemeMode.system,
                        child: Text('تلقائي'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        ref
                            .read(themeModeProvider.notifier)
                            .setThemeMode(value);
                      }
                    },
                  ),
                ),
                _SettingsTile(
                  title: 'تنظيف ذاكرة التخزين المؤقت',
                  subtitle: 'حذف البيانات المؤقتة لتحسين الأداء',
                  icon: FluentIcons.delete,
                  onTap: () => _clearCache(context),
                ),
                _SettingsTile(
                  title: 'إعادة تحميل البيانات',
                  subtitle: 'تحديث جميع البيانات من قاعدة البيانات',
                  icon: FluentIcons.refresh,
                  onTap: () => _refreshAllData(),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Database Settings (Admin only)
            if (isAdmin) ...[
              _SettingsSection(
                title: 'قاعدة البيانات',
                icon: FluentIcons.database,
                children: [
                  _SettingsTile(
                    title: 'نسخ احتياطي',
                    subtitle: 'إنشاء نسخة احتياطية من قاعدة البيانات',
                    icon: FluentIcons.save,
                    isLoading: _isBackingUp,
                    onTap: () => _createBackup(context),
                  ),
                  _SettingsTile(
                    title: 'موقع قاعدة البيانات',
                    subtitle: 'عرض مسار ملف قاعدة البيانات',
                    icon: FluentIcons.folder,
                    onTap: () => _showDatabaseLocation(context),
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],

            // User Management (Admin only)
            if (isAdmin) ...[
              _SettingsSection(
                title: 'إدارة المستخدمين',
                icon: FluentIcons.people,
                children: [
                  _SettingsTile(
                    title: 'إدارة المستخدمين والصلاحيات',
                    subtitle: 'إضافة وتعديل وحذف المستخدمين',
                    icon: FluentIcons.user_followed,
                    onTap: () {
                      Navigator.push(
                        context,
                        FluentPageRoute(
                          builder: (context) => const UsersManagementScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],

            // About Section
            _SettingsSection(
              title: 'حول التطبيق',
              icon: FluentIcons.info,
              children: [
                _SettingsTile(
                  title: 'نظام مبيعاني',
                  subtitle: 'الإصدار 1.0.0',
                  icon: FluentIcons.medical,
                  trailing: const Text('v1.0.0'),
                ),
                _SettingsTile(
                  title: 'تاريخ التثبيت',
                  subtitle: DateFormat('yyyy-MM-dd').format(DateTime.now()),
                  icon: FluentIcons.calendar,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _clearCache(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => ContentDialog(
        title: const Text('تنظيف الذاكرة المؤقتة'),
        content: const Text('هل تريد حذف البيانات المؤقتة؟'),
        actions: [
          Button(
            child: const Text('إلغاء'),
            onPressed: () => Navigator.pop(context, false),
          ),
          FilledButton(
            child: const Text('نعم'),
            onPressed: () => Navigator.pop(context, true),
          ),
        ],
      ),
    );

    if (result == true && mounted) {
      _refreshAllData();
      if (mounted) {
        ShowSnackbar(context).showSnackbar('تم تنظيف الذاكرة المؤقتة بنجاح');
      }
    }
  }

  void _refreshAllData() {
    ref.invalidate(productsRepositoryProvider);
    ref.invalidate(authProvider);
    if (mounted) {
      ShowSnackbar(context).showSnackbar('تم تحديث البيانات بنجاح');
    }
  }

  Future<void> _createBackup(BuildContext context) async {
    setState(() => _isBackingUp = true);

    try {
      final appDir = await getApplicationDocumentsDirectory();
      final dbPath = p.join(appDir.path, 'pharmacy.db');
      final dbFile = File(dbPath);

      if (!await dbFile.exists()) {
        throw Exception('ملف قاعدة البيانات غير موجود');
      }

      final String? downloadsPath =
          Platform.environment['USERPROFILE'] ?? Platform.environment['HOME'];

      if (downloadsPath == null) {
        throw Exception('لم يتم العثور على مجلد التنزيلات');
      }

      final downloadsDir = Directory(
        '$downloadsPath\\Downloads\\Maby3aty_Backups',
      );
      if (!await downloadsDir.exists()) {
        await downloadsDir.create(recursive: true);
      }

      final backupFileName =
          'pharmacy_backup_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.db';
      final backupFile = File('${downloadsDir.path}\\$backupFileName');

      await dbFile.copy(backupFile.path);

      if (mounted) {
        ShowSnackbar(context).showSnackbar(
          'تم إنشاء النسخة الاحتياطية بنجاح في:\n${backupFile.path}',
        );
      }
    } catch (e) {
      if (mounted) {
        ShowSnackbar(context).showSnackbar('فشل إنشاء النسخة الاحتياطية: $e');
      }
    } finally {
      if (mounted) {
        setState(() => _isBackingUp = false);
      }
    }
  }

  Future<void> _showDatabaseLocation(BuildContext context) async {
    final appDir = await getApplicationDocumentsDirectory();
    final dbPath = p.join(appDir.path, 'pharmacy.db');

    await showDialog(
      context: context,
      builder: (context) => ContentDialog(
        title: const Text('موقع قاعدة البيانات'),
        content: SelectableText(dbPath),
        actions: [
          FilledButton(
            child: const Text('حسناً'),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;

  const _SettingsSection({
    required this.title,
    required this.icon,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.paddingMedium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 24, color: AppTheme.primaryLight),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: AppTheme.titleLarge.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const Divider(),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData icon;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool isLoading;

  const _SettingsTile({
    required this.title,
    this.subtitle,
    required this.icon,
    this.trailing,
    this.onTap,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, size: 20),
      title: Text(title),
      subtitle: subtitle != null ? Text(subtitle!) : null,
      trailing: isLoading
          ? const SizedBox(width: 20, height: 20, child: ProgressRing())
          : trailing,
      onPressed: isLoading ? null : onTap,
    );
  }
}

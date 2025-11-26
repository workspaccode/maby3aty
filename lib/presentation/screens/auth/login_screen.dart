import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final success = await ref
        .read(authProvider.notifier)
        .login(_usernameController.text.trim(), _passwordController.text);

    if (!mounted) return;

    setState(() => _isLoading = false);

    if (success) {
      // Navigation handled by AuthWrapper
    } else {
      await showDialog(
        context: context,
        builder: (context) => ContentDialog(
          title: const Text('خطأ في تسجيل الدخول'),
          content: const Text('اسم المستخدم أو كلمة المرور غير صحيحة'),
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

  @override
  Widget build(BuildContext context) {
    return ScaffoldPage(
      content: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 400),
          padding: const EdgeInsets.all(AppTheme.paddingXLarge),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Logo & Title
                Icon(
                  FluentIcons.health,
                  size: 80,
                  color: FluentTheme.of(context).accentColor,
                ),
                const SizedBox(height: AppTheme.paddingLarge),
                Text(
                  'نظام إدارة الصيدلية',
                  style: AppTheme.displayMedium.copyWith(
                    color: FluentTheme.of(context).typography.title?.color,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppTheme.paddingSmall),
                Text(
                  'تسجيل الدخول',
                  style: AppTheme.titleMedium.copyWith(
                    color: FluentTheme.of(context).typography.subtitle?.color,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppTheme.paddingXLarge),

                // Username Field
                InfoLabel(
                  label: 'اسم المستخدم',
                  child: TextFormBox(
                    controller: _usernameController,
                    placeholder: 'أدخل اسم المستخدم',
                    prefix: const Padding(
                      padding: EdgeInsets.only(left: 8.0, right: 8.0),
                      child: Icon(FluentIcons.contact, size: 20),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'يرجى إدخال اسم المستخدم';
                      }
                      return null;
                    },
                    enabled: !_isLoading,
                    textDirection: TextDirection.ltr,
                  ),
                ),
                const SizedBox(height: AppTheme.paddingMedium),

                // Password Field
                InfoLabel(
                  label: 'كلمة المرور',
                  child: TextFormBox(
                    controller: _passwordController,
                    placeholder: 'أدخل كلمة المرور',
                    obscureText: _obscurePassword,
                    prefix: const Padding(
                      padding: EdgeInsets.only(left: 8.0, right: 8.0),
                      child: Icon(FluentIcons.lock, size: 20),
                    ),
                    suffix: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? FluentIcons.red_eye
                            : FluentIcons.hide,
                        size: 18,
                      ),
                      onPressed: () {
                        setState(() => _obscurePassword = !_obscurePassword);
                      },
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'يرجى إدخال كلمة المرور';
                      }
                      return null;
                    },
                    enabled: !_isLoading,
                    textDirection: TextDirection.ltr,
                    onFieldSubmitted: (_) => _handleLogin(),
                  ),
                ),
                const SizedBox(height: AppTheme.paddingXLarge),

                // Login Button
                FilledButton(
                  onPressed: _isLoading ? null : _handleLogin,
                  child: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: ProgressRing(strokeWidth: 2),
                        )
                      : const Text('تسجيل الدخول'),
                ),

                const SizedBox(height: AppTheme.paddingLarge),

                // Default Credentials Hint
                // Container(
                //   padding: const EdgeInsets.all(AppTheme.paddingMedium),
                //   decoration: BoxDecoration(
                //     color: Colors.blue.withOpacity(0.1),
                //     borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                //     border: Border.all(color: Colors.blue.withOpacity(0.3)),
                //   ),
                //   child: Column(
                //     crossAxisAlignment: CrossAxisAlignment.start,
                //     children: [
                //       Row(
                //         children: [
                //           Icon(FluentIcons.info, size: 16, color: Colors.blue),
                //           const SizedBox(width: 8),
                //           Text(
                //             'بيانات الدخول الافتراضية:',
                //             style: AppTheme.labelMedium.copyWith(
                //               fontWeight: FontWeight.bold,
                //               color: Colors.blue,
                //             ),
                //           ),
                //         ],
                //       ),
                //       const SizedBox(height: 8),
                //       Text(
                //         'المستخدم: admin',
                //         style: AppTheme.bodySmall.copyWith(
                //           fontFamily: 'monospace',
                //         ),
                //       ),
                //       Text(
                //         'كلمة المرور: admin123',
                //         style: AppTheme.bodySmall.copyWith(
                //           fontFamily: 'monospace',
                //         ),
                //       ),
                //     ],
                //   ),
                // ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

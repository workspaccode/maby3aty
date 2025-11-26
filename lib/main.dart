import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:window_manager/window_manager.dart';

import 'core/theme/app_theme.dart';
import 'data/datasources/local/database.dart';
import 'presentation/providers/auth_provider.dart';
import 'presentation/screens/auth/login_screen.dart';
import 'presentation/screens/dashboard/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // إعداد النافذة للديسكتوب
  await windowManager.ensureInitialized();

  const windowOptions = WindowOptions(
    size: Size(1280, 800),
    minimumSize: Size(1024, 600),
    center: true,
    backgroundColor: Colors.transparent,
    skipTaskbar: false,
    titleBarStyle:
        TitleBarStyle.hidden, // Hide default title bar for custom one
    title: 'نظام إدارة الصيدلية',
  );

  await windowManager.waitUntilReadyToShow(windowOptions, () async {
    await windowManager.show();
    await windowManager.focus();
  });

  // Seed initial products if database is empty
  try {
    final db = AppDatabase();
    await db.seedInitialProducts();
    await db.close();
  } catch (e) {
    print('⚠️ خطأ في تحميل المنتجات: $e');
  }

  runApp(const ProviderScope(child: PharmacyPOSApp()));
}

class PharmacyPOSApp extends ConsumerWidget {
  const PharmacyPOSApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return FluentApp(
      title: 'نظام إدارة الصيدلية',
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      theme: AppTheme.lightTheme(context),
      darkTheme: AppTheme.darkTheme(context),
      locale: const Locale('ar'),
      home: const AuthWrapper(),
    );
  }
}

// Wrapper للتحقق من حالة تسجيل الدخول
class AuthWrapper extends ConsumerWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);

    return authState.when(
      data: (user) {
        if (user != null) {
          return const HomeScreen();
        }
        return const LoginScreen();
      },
      loading: () => const ScaffoldPage(content: Center(child: ProgressRing())),
      error: (error, stack) => const LoginScreen(),
    );
  }
}

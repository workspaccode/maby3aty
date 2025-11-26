import 'package:fluent_ui/fluent_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/datasources/local/database.dart' as db;
import '../../domain/entities/user.dart' as entities;

part 'auth_provider.g.dart';

// Theme Mode Provider
@riverpod
class ThemeModeNotifier extends _$ThemeModeNotifier {
  @override
  ThemeMode build() {
    _loadThemeMode();
    return ThemeMode.system;
  }

  Future<void> _loadThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    final savedMode = prefs.getString('theme_mode');
    if (savedMode != null) {
      switch (savedMode) {
        case 'light':
          state = ThemeMode.light;
          break;
        case 'dark':
          state = ThemeMode.dark;
          break;
        default:
          state = ThemeMode.system;
      }
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    final prefs = await SharedPreferences.getInstance();
    final modeString = mode == ThemeMode.light
        ? 'light'
        : mode == ThemeMode.dark
        ? 'dark'
        : 'system';
    await prefs.setString('theme_mode', modeString);
  }
}

// Database Provider - Singleton
@Riverpod(keepAlive: true)
db.AppDatabase database(Ref ref) {
  return db.AppDatabase();
}

// Current User Provider
@riverpod
class Auth extends _$Auth {
  @override
  Future<entities.User?> build() async {
    return await _loadCurrentUser();
  }

  Future<entities.User?> _loadCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt('current_user_id');

    if (userId == null) return null;

    final database = ref.read(databaseProvider);
    final userRow = await (database.select(
      database.users,
    )..where((u) => u.id.equals(userId))).getSingleOrNull();

    if (userRow == null) return null;

    return entities.User(
      id: userRow.id,
      username: userRow.username,
      fullName: userRow.fullName,
      role: userRow.role,
      isActive: userRow.isActive,
      createdAt: userRow.createdAt,
    );
  }

  Future<bool> login(String username, String password) async {
    try {
      final database = ref.read(databaseProvider);

      // البحث عن المستخدم
      final userRow = await (database.select(
        database.users,
      )..where((u) => u.username.equals(username))).getSingleOrNull();

      if (userRow == null) return false;

      // التحقق من كلمة المرور (في الإنتاج استخدم bcrypt)
      // TODO: Implement proper password hashing
      if (userRow.passwordHash != password) return false;

      if (!userRow.isActive) return false;

      // حفظ الجلسة
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('current_user_id', userRow.id);

      // تحديث الحالة
      state = AsyncValue.data(
        entities.User(
          id: userRow.id,
          username: userRow.username,
          fullName: userRow.fullName,
          role: userRow.role,
          isActive: userRow.isActive,
          createdAt: userRow.createdAt,
        ),
      );

      return true;
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
      return false;
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('current_user_id');
    state = const AsyncValue.data(null);
  }
}

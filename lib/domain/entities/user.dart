import 'package:freezed_annotation/freezed_annotation.dart';

part 'user.freezed.dart';
part 'user.g.dart';

@freezed
abstract class User with _$User {
  const factory User({
    required int id,
    required String username,
    required String fullName,
    required String role,
    @Default(true) bool isActive,
    required DateTime createdAt,
  }) = _User;

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);
}

enum UserRole {
  admin('admin', 'مدير النظام'),
  cashier('cashier', 'كاشير'),
  warehouse('warehouse', 'مسؤول المخزن');

  const UserRole(this.value, this.arabicName);
  final String value;
  final String arabicName;

  static UserRole fromString(String role) {
    return UserRole.values.firstWhere(
      (r) => r.value == role,
      orElse: () => UserRole.cashier,
    );
  }
}

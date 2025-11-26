class Customer {
  final int id;
  final String name;
  final String? phone;
  final String? address;
  final String? email;
  final double accountBalance;
  final DateTime createdAt;

  Customer({
    required this.id,
    required this.name,
    this.phone,
    this.address,
    this.email,
    required this.accountBalance,
    required this.createdAt,
  });

  Customer copyWith({
    int? id,
    String? name,
    String? phone,
    String? address,
    String? email,
    double? accountBalance,
    DateTime? createdAt,
  }) {
    return Customer(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      email: email ?? this.email,
      accountBalance: accountBalance ?? this.accountBalance,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

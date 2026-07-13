enum UserRole {
  storeStaff,
  kitchenStaff,
  manager,
}

class User {
  final String id;
  final String name;
  final String email;
  final UserRole role;
  final String? storeId;

  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.storeId,
  });

  User copyWith({
    String? id,
    String? name,
    String? email,
    UserRole? role,
    String? storeId,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      storeId: storeId ?? this.storeId,
    );
  }

  factory User.fromJson(Map<String, dynamic> json) {
    final id = (json['id'] ?? json['userId'] ?? json['UserId'] ?? '').toString();
    final name = (json['name'] ?? json['fullName'] ?? json['FullName'] ?? '').toString();
    final email = (json['email'] ?? '').toString();
    final storeId = (json['storeId'] ?? json['StoreId'])?.toString();

    final roleStr = (json['role'] ?? json['Role'] ?? '')
        .toString()
        .replaceAll('_', '')
        .replaceAll(' ', '')
        .toLowerCase();
    final role = UserRole.values.firstWhere(
      (e) => e.toString().split('.').last.toLowerCase() == roleStr ||
             e.name.toLowerCase() == roleStr,
      orElse: () => UserRole.storeStaff,
    );

    return User(
      id: id,
      name: name,
      email: email,
      role: role,
      storeId: storeId,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role.name,
      if (storeId != null) 'storeId': storeId,
    };
  }
}

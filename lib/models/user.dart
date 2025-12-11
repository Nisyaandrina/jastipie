class UserModel {
  final int? id;
  final String name;
  final String email;
  final String password;
  final String role;
  final String phone;

  UserModel({
    this.id,
    required this.name,
    required this.email,
    required this.password,
    required this.role,
    this.phone = '',
  });

  // toMap untuk database (SQLite)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'password': password,
      'role': role,
      'phone': phone,
    };
  }

  // fromMap untuk database (SQLite)
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'],
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      password: map['password'] ?? '',
      role: map['role'] ?? '',
      phone: map['phone'] ?? '',
    );
  }

  // toJson untuk API (sama dengan toMap)
  Map<String, dynamic> toJson() => toMap();

  // fromJson untuk API (sama dengan fromMap)
  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel.fromMap(json);
}
class UserModel {
  final int? id;
  final String name;
  final String email;
  final String password;
  final String phone;
  final String role;

  UserModel({
    this.id,
    required this.name,
    required this.email,
    required this.password,
    required this.phone,
    required this.role,
  });

  Map<String, dynamic> toJson() => {
    'user_id': id,
    'name': name,
    'email': email,
    'password': password,
    'phone': phone,
    'role': role,
  };

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    id: json['user_id'],
    name: json['name'],
    email: json['email'],
    password: json['password'],
    phone: json['phone'],
    role: json['role'],
  );
}

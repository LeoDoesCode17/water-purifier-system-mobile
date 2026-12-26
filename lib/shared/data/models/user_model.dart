// lib/auth/data/models/user_model.dart
class User {
  final String id;
  final String email;
  final String username;
  final String name;

  User({
    required this.id,
    required this.email,
    required this.username,
    required this.name,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      email: json['email'],
      username: json['username'],
      name: json['name'],
    );
  }
}

// models/user.dart
class User {
  final int id;
  final String username;
  final String email;
  final String? fullName;

  User({
    required this.id,
    required this.username,
    required this.email,
    this.fullName,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      username: json['username'],
      email: json['email'],
      fullName: json['full_name'], // sesuaikan dengan key di serializer Django-mu
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'full_name': fullName,
    };
  }
}

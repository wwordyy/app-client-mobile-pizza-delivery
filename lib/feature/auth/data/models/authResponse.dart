import 'package:flutter_application_1/feature/auth/data/models/userModel.dart';

class Authresponse {
  final String token;
  final User user;

  Authresponse({
    required this.token,
    required this.user,
  });

  factory Authresponse.fromJson(Map<String, dynamic> json) {
    return Authresponse(
      token: (json['token'] ?? '').toString(),
      user: User.fromJson((json['user'] as Map).cast<String, dynamic>()),
    );
  }
}

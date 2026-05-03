class ProfileResponse {
  ProfileResponse({
    required this.id,
    required this.username,
    required this.email,
    required this.phone,
    required this.role,
  });

  final int id;
  final String username;
  final String email;
  final String phone;
  final String role;

  factory ProfileResponse.fromJson(Map<String, dynamic> json) {
    return ProfileResponse(
      id: (json['id'] as num).toInt(),
      username: (json['username'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      phone: (json['phone'] ?? '').toString(),
      role: (json['role'] ?? '').toString(),
    );
  }
}

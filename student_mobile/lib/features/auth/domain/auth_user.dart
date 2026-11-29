/// The student identity returned by the backend. No invented fields here —
/// profile extras arrive only when `/students/me` is implemented server-side.
class AuthUser {
  const AuthUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.campusId,
    this.phone,
  });

  final int id;
  final String name;
  final String email;
  final String role;
  final int? campusId;
  final String? phone;

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      id: (json['id'] as num).toInt(),
      name: (json['name'] as String?) ?? '',
      email: (json['email'] as String?) ?? '',
      role: (json['role'] as String?) ?? 'student',
      campusId: json['campus_id'] == null ? null : (json['campus_id'] as num).toInt(),
      phone: json['phone'] as String?,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'email': email,
        'role': role,
        'campus_id': campusId,
        'phone': phone,
      };
}

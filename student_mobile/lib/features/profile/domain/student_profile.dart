/// Student profile view model. Fields the backend does not expose yet are
/// nullable and rendered as an em dash — never invented in the UI.
class StudentProfile {
  const StudentProfile({
    required this.id,
    required this.name,
    required this.email,
    this.role = 'student',
    this.campusId,
    this.phone,
    this.studentId,
    this.department,
    this.year,
    this.section,
    this.photoUrl,
  });

  final int id;
  final String name;
  final String email;
  final String role;
  final int? campusId;
  final String? phone;
  final String? studentId;
  final String? department;
  final String? year;
  final String? section;
  final String? photoUrl;

  String get initials {
    final List<String> parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    return parts.take(2).map((String part) => part[0].toUpperCase()).join();
  }

  factory StudentProfile.fromJson(Map<String, dynamic> json) {
    final Object? rawUser = json['user'];
    final Map<String, dynamic> user =
        rawUser is Map<String, dynamic> ? rawUser : json;
    return StudentProfile(
      id: (user['id'] as num).toInt(),
      name: (user['name'] as String?) ?? '',
      email: (user['email'] as String?) ?? '',
      role: (user['role'] as String?) ?? 'student',
      campusId: user['campus_id'] == null ? null : (user['campus_id'] as num).toInt(),
      phone: user['phone'] as String?,
      studentId: user['student_id'] as String?,
      department: user['department'] as String?,
      year: user['year'] as String?,
      section: user['section'] as String?,
      photoUrl: user['photo_url'] as String? ?? user['profile_photo'] as String?,
    );
  }
}

class StudentProfileUpdate {
  const StudentProfileUpdate({
    required this.name,
    required this.phone,
    this.studentId,
    this.department,
    this.year,
    this.section,
  });

  final String name;
  final String phone;
  final String? studentId;
  final String? department;
  final String? year;
  final String? section;
}

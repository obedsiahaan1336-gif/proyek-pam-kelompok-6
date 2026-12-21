class UserProfile {
  final int id;
  final String name;
  final String email;
  final String? phone;
  final String? nik;
  final String? birthDate;
  final String? gender;
  final String? bloodType;
  final String? allergies;
  final String role;
  final String roleName;

  UserProfile({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.nik,
    this.birthDate,
    this.gender,
    this.bloodType,
    this.allergies,
    required this.role,
    required this.roleName,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    final roleData = json['role'];
    String roleCode = 'pasien';
    String roleName = 'Pasien';

    if (roleData is Map<String, dynamic>) {
      roleCode = roleData['code'] ?? 'pasien';
      roleName = roleData['name'] ?? 'Pasien';
    } else if (roleData is String) {
      roleCode = roleData;
    }

    return UserProfile(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'],
      nik: json['nik'],
      birthDate: json['birth_date'],
      gender: json['gender'],
      bloodType: json['blood_type'],
      allergies: json['allergies'],
      role: roleCode,
      roleName: roleName,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'nik': nik,
      'birth_date': birthDate,
      'gender': gender,
      'blood_type': bloodType,
      'allergies': allergies,
      'role': role,
      'role_name': roleName,
    };
  }
}

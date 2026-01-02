class Profile {
  final String id;
  final String email;
  final String fullName;
  final String role;
  final String? department;
  final String? position;
  final String? phone;
  final String? profileImageUrl;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;
  
  const Profile({
    required this.id,
    required this.email,
    required this.fullName,
    required this.role,
    this.department,
    this.position,
    this.phone,
    this.profileImageUrl,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });
  
  factory Profile.fromJson(Map<String, dynamic> json) {
    return Profile(
      id: json['id'] as String,
      email: json['email'] as String,
      fullName: json['full_name'] as String,
      role: json['role'] as String,
      department: json['department'] as String?,
      position: json['position'] as String?,
      phone: json['phone'] as String?,
      profileImageUrl: json['profile_image_url'] as String?,
      isActive: json['is_active'] as bool,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'full_name': fullName,
      'role': role,
      'department': department,
      'position': position,
      'phone': phone,
      'profile_image_url': profileImageUrl,
      'is_active': isActive,
      'updated_at': updatedAt.toIso8601String(),
    };
  }
  
  bool get isAdmin => role == 'admin';
  
  Profile copyWith({
    String? fullName,
    String? department,
    String? position,
    String? phone,
    String? profileImageUrl,
    bool? isActive,
  }) {
    return Profile(
      id: id,
      email: email,
      fullName: fullName ?? this.fullName,
      role: role,
      department: department ?? this.department,
      position: position ?? this.position,
      phone: phone ?? this.phone,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
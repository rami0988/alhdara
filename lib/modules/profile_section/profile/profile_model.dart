class LogOutModel {
  final int id;
  final String name;
  final String email;
  final String? emailVerifiedAt;
  final String? verificationCode;
  final String? verificationCodeExpiresAt;
  final String number;
  final String? photo;
  final String createdAt;
  final String updatedAt;

  LogOutModel({
    required this.id,
    required this.name,
    required this.email,
    this.emailVerifiedAt,
    this.verificationCode,
    this.verificationCodeExpiresAt,
    required this.number,
    this.photo,
    required this.createdAt,
    required this.updatedAt,
  });

  factory LogOutModel.fromJson(Map<String, dynamic> json) {
    return LogOutModel(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      emailVerifiedAt: json['email_verified_at'],
      verificationCode: json['verification_code'],
      verificationCodeExpiresAt: json['verification_code_expires_at'],
      number: json['number'],
      photo: json['photo'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
    );
  }
}

class ProfileModel {
  int id;
  String name;
  String email;
  String number;
  dynamic photo;

  ProfileModel({
    required this.id,
    required this.name,
    required this.email,
    required this.number,
    required this.photo,
  });
  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      number: json['number']?.toString() ?? '',
      photo: json['photo'] ?? '',
    );
  }
}

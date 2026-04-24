class UserModel {
  bool? status;
  Data? data;
  String? message;

  UserModel({this.status, this.data, this.message});

  UserModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    data = json['data'] != null ? new Data.fromJson(json['data']) : null;
    message = json['message'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    data['message'] = this.message;
    return data;
  }
}

class Data {
  int? id;
  String? name;
  String? email;
  Null emailVerifiedAt;
  Null verificationCode;
  Null verificationCodeExpiresAt;
  String? number;
  Null photo;
  // Null? photo;
  String? createdAt;
  String? updatedAt;
  List<String>? roles;
  List<String>? permissions;
  String? token;

  Data({
    this.id,
    this.name,
    this.email,
    this.emailVerifiedAt,
    this.verificationCode,
    this.verificationCodeExpiresAt,
    this.number,
    this.photo,
    this.createdAt,
    this.updatedAt,
    this.roles,
    this.permissions,
    this.token,
  });

  Data.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    email = json['email'];
    emailVerifiedAt = json['email_verified_at'];
    verificationCode = json['verification_code'];
    verificationCodeExpiresAt = json['verification_code_expires_at'];
    number = json['number'];
    photo = json['photo'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    roles = json['roles'].cast<String>();
    permissions = json['permissions'].cast<String>();
    token = json['token'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['email'] = this.email;
    data['email_verified_at'] = this.emailVerifiedAt;
    data['verification_code'] = this.verificationCode;
    data['verification_code_expires_at'] = this.verificationCodeExpiresAt;
    data['number'] = this.number;
    data['photo'] = this.photo;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    data['roles'] = this.roles;
    data['permissions'] = this.permissions;
    data['token'] = this.token;
    return data;
  }
}

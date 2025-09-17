class Users {
  String? userUuid;       // UUID string from auth.users.id
  String? name;
  String? email;
  String? password;
  String? profileImage;
  String? role;

  Users({
    this.userUuid,
    this.name,
    this.email,
    this.password,
    this.profileImage,
    this.role,
  });

  factory Users.fromJson(Map<String, dynamic> map) {
    return Users(
      userUuid: map["user_uuid"] as String?,
      name: map["name"] as String?,
      email: map["email"] as String?,
      password: map["password"] as String?,
      profileImage: map["profile_image"] as String?,
      role: map["role"] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "user_uuid": userUuid,
      "name": name,
      "email": email,
      "password": password,
      "profile_image": profileImage,
      "role": role,
    };
  }
}

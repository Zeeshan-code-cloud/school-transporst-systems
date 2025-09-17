class ChildModel {
  String? full_name;
  String? grade;
  String? gender;
  String? profile_image;
  String?  user_id;
  String? status;
  ChildModel( {
    required this.full_name,
    required this.gender,
    required this.grade,
    required this.profile_image,
    required this.user_id,
    required this.status
});


  factory ChildModel.fromJson(Map<String,String> map) {
    return ChildModel(
        full_name: map["full_name"],
        gender: map["gender"],
        grade: map["grade"],
        user_id: map["user_id"],
        status: map["status"],
        profile_image : map["profile_image"]);
  }

  Map<String,String> toJson() {
    return {
      "full_name" : full_name  as String,
      "gender" : gender  as String,
      "grade" : grade as String,
      "profile_image" : profile_image as String,
      "user_id" : user_id as String,
      "status" : status as String,
    };
  }
}
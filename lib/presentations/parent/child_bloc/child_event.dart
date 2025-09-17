part of 'child_bloc.dart';

class ChildEvent {}

class ChildAdding extends ChildEvent {
  String? full_name;
  String? grade;
  String? gender;
  String? parent_id;
  String? profile_image;
  String? status;
  ChildAdding({
    required this.full_name,
    required this.gender,
    required this.grade,
    required this.profile_image,
    required this.parent_id,
    required this.status
      });
}

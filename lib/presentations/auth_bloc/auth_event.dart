part of 'auth_bloc.dart';

 class AuthEvent {}

class SignIn extends AuthEvent {
   String? email;
   String? password;

   SignIn({ required this.email, required this.password});
}

class SignUp extends AuthEvent {
   late String email;
  late  String password;
  late String role;
  late String name;
  late String profile_image;
   SignUp (
       {
        required this.name,
         required this.profile_image,
         required this.email ,
         required this.password ,
         required this.role});
}

class SignOut extends AuthEvent {
   
}
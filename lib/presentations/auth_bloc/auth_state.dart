part of 'auth_bloc.dart';

@immutable
sealed class AuthState {}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class AuthSuccess extends AuthState {

  String? navigateTo;
  AuthSuccess ({this.navigateTo});
}

class AuthFailure extends AuthState {
  String? message;
  AuthFailure({required this.message});
}

class AuthSignOut extends AuthState {

}
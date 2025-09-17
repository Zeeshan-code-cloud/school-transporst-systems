import 'dart:async';
import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:parent_app/data/models/user_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
part 'auth_event.dart';
part 'auth_state.dart';


class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final client = Supabase.instance.client;

  AuthBloc() : super(AuthInitial()) {
    on<SignIn>(_signInUser);
    on<SignUp>(_registerUser);
    on<SignOut>(_signOutUser);
  }

  Future<void> _signInUser(SignIn event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      AuthResponse res = await client.auth
          .signInWithPassword(
        email: event.email!,
        password: event.password!,
      );

      if (res.user != null) {
        print("user auth as : ${res.user!.id}");
        final userRow = await client
            .from("users")
            .select("role")
            .eq("user_uuid", res.user!.id).maybeSingle() ;// match UUID column




        String  role = userRow?["role"] as String;

        if (role  == null) {
          emit(AuthFailure(message: "No matching user found in users table"));
          return;
        }
        if (role == "admin") {
          emit(AuthSuccess(navigateTo: "admin"));
        } else if (role == "parent") {
          emit(AuthSuccess( navigateTo: "parent"));
        } else {
          emit(AuthFailure(message: "Role not found for user"));
        }
      } else {
        emit(AuthFailure(message: "Something went wrong"));
      }
    } on SocketException {
      emit(AuthFailure(message: 'No Internet connection'));
    } on TimeoutException {
      emit(AuthFailure(message: 'Connection timed out'));
    } on AuthException catch (e) {
      var message = e.message;
      if (message.toLowerCase().contains("invalid login credentials") ||
          message.toLowerCase().contains("invalid email or password")) {
        message = "incorrect email or password";
      } else if (message.toLowerCase().contains("user not found")) {
        message = "user not found";
      }
      emit(AuthFailure(message: message));
    } catch (e) {
      emit(AuthFailure(message: 'Unexpected error: $e'));
    }
  }


  Future<void> _registerUser(SignUp event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      // 1. Create the auth user in Supabase
      final res = await client.auth.signUp(
        email: event.email,
        password: event.password,
      ).timeout(const Duration(seconds: 30));

      if (res.user == null) {
        emit(AuthFailure(message: 'Failed to sign up user'));
        return;
      }

      // 2. Insert into your custom "users" table, forcing user_uuid = auth.users.id
      await client.from("users").insert({
        "user_uuid": res.user!.id,          // 👈 critical: store the auth UUID here
        "name": event.name,
        "email": event.email,
        "role": event.role,
        "password": event.password,         // ⚠️ storing plain text password is risky
        "profile_image": event.profile_image,
      });

      // 3. Navigate based on role
      if (event.role == "parent") {
        emit(AuthSuccess(navigateTo: "parent"));
      } else {
        emit(AuthSuccess(navigateTo: "admin"));
      }
    } on SocketException {
      emit(AuthFailure(message: 'No Internet connection'));
    } on TimeoutException {
      emit(AuthFailure(message: 'Connection timed out'));
    } on AuthException catch (e) {
      emit(AuthFailure(message: e.message));
    } catch (e) {
      emit(AuthFailure(message: 'Unexpected error: $e'));
    }
  }


  Future<void> _signOutUser(SignOut event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      await client.auth.signOut().timeout(const Duration(seconds: 10));

      emit(AuthSignOut());
    } on SocketException {
      emit(AuthFailure(message: 'No Internet connection'));
    } on TimeoutException {
      emit(AuthFailure(message: 'Connection timed out'));
    } on AuthException catch (e) {
      emit(AuthFailure(message: e.message));
    } catch (e) {
      emit(AuthFailure(message: 'Unexpected error: $e'));
    }
  }
  
  Future<void> RegisteredUsesr (Users users) async {

  }
}

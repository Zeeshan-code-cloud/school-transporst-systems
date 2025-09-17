part of 'child_bloc.dart';

class ChildState {}

final class ChildInitial extends ChildState {}

class ChildLoading extends ChildState {

}

class ChildAdded extends ChildState {
  final Map<String, dynamic> child;
  ChildAdded({required this.child});
}

class ChildError extends ChildState {
  String? error_message;
  ChildError({required this.error_message});
}
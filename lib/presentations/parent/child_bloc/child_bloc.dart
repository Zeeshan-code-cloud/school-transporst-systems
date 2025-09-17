import 'dart:async';
import 'dart:io';

import 'package:bloc/bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../data/models/child_model.dart';

part 'child_event.dart';
part 'child_state.dart';

class ChildBloc extends Bloc<ChildEvent, ChildState> {
  final client = Supabase.instance.client;
  ChildBloc() : super(ChildInitial()) {
    on<ChildAdding>(AddChild);
  }


  Future<void> AddChild(ChildAdding event, Emitter<ChildState> emit) async {
    emit(ChildLoading());
    try {
      // Check if child already exists
      final existing_child = await client
          .from("children")
          .select("id")
          .eq("user_id", client.auth.currentUser!.id)
          .eq("full_name", event.full_name.toString())
          .maybeSingle();

      if (existing_child != null) {
        emit(ChildError(error_message: "Child is already added"));
        return;
      }

      // Insert new child
      final child_data = await add_child(ChildModel(
        full_name: event.full_name,
        gender: event.gender,
        grade: event.grade,
        user_id: event.parent_id,
        status: event.status,
        profile_image: event.profile_image,
      ));

      if (child_data != null ) {
        emit(ChildAdded(child: child_data.first)); // ✅ success
      } else {
        emit(ChildError(error_message: "Child was not added"));
      }
    } on TimeoutException {
      emit(ChildError(error_message: "Request timed out"));
    } on SocketException {
      emit(ChildError(error_message: "Check your internet connectivity"));
    } on PostgrestException catch (e) {
      emit(ChildError(error_message: "DB Error: ${e.message}"));
    } catch (e) {
      emit(ChildError(error_message: "Unexpected error: $e"));
    }
  }


  Future<List<Map<String, dynamic>>> add_child(ChildModel childModel) async {
    final res = await client
        .from("children")
        .insert(childModel.toJson())
        .select(); // ensures inserted rows are returned
    return List<Map<String, dynamic>>.from(res);
  }


}

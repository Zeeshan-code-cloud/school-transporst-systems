// lib/screens/add_child_screen.dart
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:parent_app/presentations/parent/child_bloc/child_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AddChildScreen extends StatefulWidget {
  const AddChildScreen({Key? key}) : super(key: key);

  @override
  State<AddChildScreen> createState() => _AddChildScreenState();
}

class _AddChildScreenState extends State<AddChildScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _gradeCtrl = TextEditingController();
  final _genderCtrl = TextEditingController();
  final client = Supabase.instance.client;

  // Future<void> _addChild() async {
  //   if (!_formKey.currentState!.validate()) return;
  //   final user = client.auth.currentUser;
  //   if (user == null) return;
  //
  //   await client.from("children").insert({
  //     "full_name": _nameCtrl.text,
  //     "grade": _gradeCtrl.text,
  //     "gender": _genderCtrl.text,
  //     "parent_id": user.id,
  //     "created_at": DateTime.now().toIso8601String(),
  //   });
  //   if (mounted) Navigator.pop(context);
  // }

  File? profile_img;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Child"),
        leading: IconButton(onPressed: () {
          context.go('/parent_dashboard');
        }, icon: Icon(Icons.arrow_back_ios_outlined)),),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
              children: [

                const SizedBox(height: 40),
                Stack(
                    children: [
                      CircleAvatar(
                        radius: 40,
                        child: profile_img == null ?
                        Icon(Icons.person) :
                        Image.network(""),
                      ),
                      Positioned(
                          top: 45,
                          left: 20,
                          child: IconButton(onPressed: () {

                          }, icon: Icon(Icons.add_circle)))
                    ]
                ),
                const SizedBox(height: 20,),
                TextFormField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(labelText: "Full Name"),
                  validator: (v) => v!.isEmpty ? "Enter name" : null,
                ),
                TextFormField(
                  controller: _gradeCtrl,
                  decoration: const InputDecoration(labelText: "Grade"),
                  validator: (v) => v!.isEmpty ? "Enter grade" : null,
                ),
                TextFormField(
                  controller: _genderCtrl,
                  decoration: const InputDecoration(labelText: "Gender"),
                  validator: (v) => v!.isEmpty ? "Enter gender" : null,
                ),
                const SizedBox(height: 20),
                BlocConsumer<ChildBloc, ChildState>(

                  listener: (context, state) {
                    // TODO: implement listener
                    if(state is ChildAdded){
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: const Text("user added"))
                      );
                      context.go("/parent_dashboard");
                    }
                    else if(state is  ChildError){
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(state.error_message.toString()))
                      );
                    }
                  },
                  builder: (context, state) {
                    if(state is ChildLoading){
                      return Center(
                        child: CircularProgressIndicator(),
                      );
                    }
                    return ElevatedButton(
                        onPressed: ()   {
                          final user_id =  Supabase.instance.client.auth.currentUser!.id;
                          context.read<ChildBloc>().add(ChildAdding(
                              full_name: _nameCtrl.text,
                              gender: _genderCtrl.text,
                              grade: _gradeCtrl.text,
                              parent_id: user_id,
                              status: "Waiting",
                              profile_image: profile_img.toString()));
                        }, child: const Text("Upload"));
                  },
                ),
              ]),
        ),
      ),
    );
  }
}

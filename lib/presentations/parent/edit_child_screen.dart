// lib/screens/edit_child_screen.dart
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class EditChildScreen extends StatefulWidget {
  final Map<String, dynamic> child;
  const EditChildScreen({Key? key, required this.child}) : super(key: key);

  @override
  State<EditChildScreen> createState() => _EditChildScreenState();
}

class _EditChildScreenState extends State<EditChildScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameCtrl;
  late TextEditingController _gradeCtrl;
  late TextEditingController _genderCtrl;
  final client = Supabase.instance.client;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.child['full_name']);
    _gradeCtrl = TextEditingController(text: widget.child['grade']);
    _genderCtrl = TextEditingController(text: widget.child['gender']);
  }

  Future<void> _updateChild() async {
    if (!_formKey.currentState!.validate()) return;

    await client.from("children").update({
      "full_name": _nameCtrl.text,
      "grade": _gradeCtrl.text,
      "gender": _genderCtrl.text,
    }).eq("id", widget.child["id"]);

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Edit Child")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(children: [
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
            ElevatedButton(
                onPressed: _updateChild, child: const Text("Update")),
          ]),
        ),
      ),
    );
  }
}

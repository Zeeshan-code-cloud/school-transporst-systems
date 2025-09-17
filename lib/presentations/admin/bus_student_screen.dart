
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class BusStudentsScreen extends StatefulWidget {
  final String busNumber;
  const BusStudentsScreen({super.key, required this.busNumber});

  @override
  State<BusStudentsScreen> createState() => _BusStudentsScreenState();
}

class _BusStudentsScreenState extends State<BusStudentsScreen> {
  final client = Supabase.instance.client;
  late Future<List<Map<String, dynamic>>> _studentsFuture;

  @override
  void initState() {
    super.initState();
    _studentsFuture = _fetchStudents();
  }

  Future<List<Map<String, dynamic>>> _fetchStudents() async {
    final res = await client
        .from("children")
        .select("id, full_name, grade, gender,profile_image, user_id, bus_number")
        .eq("bus_number", widget.busNumber);
    return List<Map<String, dynamic>>.from(res);
  }

  Future<void> _refresh() async {
    setState(() {
      _studentsFuture = _fetchStudents();
    });
  }

  Future<void> _editStudent(Map<String, dynamic> student) async {
    final nameController =
    TextEditingController(text: student['full_name'] ?? '');
    final gradeController =
    TextEditingController(text: student['grade'] ?? '');
    final genderController =
    TextEditingController(text: student['gender'] ?? '');

    final result = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Edit Student"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: "Name"),
            ),
            TextField(
              controller: gradeController,
              decoration: const InputDecoration(labelText: "Grade"),
            ),
            TextField(
              controller: genderController,
              decoration: const InputDecoration(labelText: "Gender"),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel")),
          ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text("Save")),
        ],
      ),
    );

    if (result == true) {
      await client.from("children").update({
        "full_name": nameController.text,
        "grade": gradeController.text,
        "gender": genderController.text,
      }).eq("id", student["id"]);
      _refresh();
    }
  }


  Widget _buildShimmer() {
    return ListView.builder(
      itemCount: 5,
      itemBuilder: (context, index) => Shimmer.fromColors(
        baseColor: Colors.grey.shade300,
        highlightColor: Colors.grey.shade100,
        child: ListTile(
          leading: CircleAvatar(backgroundColor: Colors.white, radius: 20),
          title: Container(height: 14, color: Colors.white),
          subtitle: Container(
              height: 12,
              color: Colors.white,
              margin: const EdgeInsets.only(top: 4)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Students in Bus ${widget.busNumber}"),
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: FutureBuilder<List<Map<String, dynamic>>>(
          future: _studentsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return _buildShimmer();
            }
            if (snapshot.hasError) {
              return Center(child: Text("Error: ${snapshot.error}"));
            }

            final students = snapshot.data ?? [];
            if (students.isEmpty) {
              return const Center(child: Text("No students assigned to this bus"));
            }

            return ListView.builder(
              itemCount: students.length,
              itemBuilder: (context, index) {
                final student = students[index];
                return Card(
                  margin:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: ListTile(
                    leading: CircleAvatar(
                        child: Text(student['full_name']
                            .toString()
                            .substring(0, 1)
                            .toUpperCase())),
                    title: Text(student['full_name'] ?? ""),
                    subtitle: Text(
                        "Grade: ${student['grade']} | Gender: ${student['gender']}"),
                    trailing: PopupMenuButton<String>(
                      onSelected: (value) {
                        if (value == 'edit') _editStudent(student);

                      },
                      itemBuilder: (context) => const [
                        PopupMenuItem(value: 'edit', child: Text("Edit")),

                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

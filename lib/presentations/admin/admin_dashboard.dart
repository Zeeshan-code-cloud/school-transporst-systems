import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  final client = Supabase.instance.client;
  late Future<List<Map<String, dynamic>>> _childrenFuture;
  List<Map<String, dynamic>> _allChildren = [];
  List<Map<String, dynamic>> _filteredChildren = [];
  String _searchQuery = "";
  String? driver_name;
  @override
  void initState() {
    super.initState();
    _childrenFuture = _fetchChildren();
  }

  Future<List<Map<String, dynamic>>> _fetchChildren() async {
    final res = await client
        .from("children")
        .select("id, full_name, grade, gender,profile_image,bus_number,  user_id")
        .order("created_at", ascending: false);
    final data = List<Map<String, dynamic>>.from(res);
    _allChildren = data;
    _applyFilter();
    return data;
  }

  void _applyFilter() {
    setState(() {
      if (_searchQuery.isEmpty) {
        _filteredChildren = List.from(_allChildren);
      } else {
        _filteredChildren = _allChildren.where((child) {
          final name = (child['full_name'] ?? '').toString().toLowerCase();
          final grade = (child['grade'] ?? '').toString().toLowerCase();
          return name.contains(_searchQuery.toLowerCase()) ||
              grade.contains(_searchQuery.toLowerCase());
        }).toList();
      }
    });
  }

  Future<void> _refresh() async {
    setState(() {
      _childrenFuture = _fetchChildren();
    });
  }

  Future<void> _deleteChild(int childId) async {
    await client.from("children").delete().eq("id", childId);
    _refresh();
  }

  Future<void> _editChild(Map<String, dynamic> child) async {
    final nameController = TextEditingController(text: child['full_name']);
    final gradeController = TextEditingController(text: child['grade'] ?? '');
    final genderController = TextEditingController(text: child['gender'] ?? '');

    final result = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Edit Child"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameController, decoration: const InputDecoration(labelText: "Full Name")),
            TextField(controller: gradeController, decoration: const InputDecoration(labelText: "Grade")),
            TextField(controller: genderController, decoration: const InputDecoration(labelText: "Gender")),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text("Save")),
        ],
      ),
    );

    if (result == true) {
      await client.from("children").update({
        "full_name": nameController.text,
        "grade": gradeController.text,
        "gender": genderController.text,
      }).eq("id", child['id'].toString());
      _refresh();
    }
  }

  Future<void> _assignBus(Map<String, dynamic> child) async {
    final buses = await client.from("buses").select("bus_id, bus_number, driver_name");
    final List<Map<String, dynamic>> busList = List<Map<String, dynamic>>.from(buses);

    Map<String, dynamic>? selectedBusId;

    final result = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Assign Bus to ${child['full_name']}"),
        content: DropdownButtonFormField<Map<String, dynamic>>(
          decoration: const InputDecoration(labelText: "Select Bus"),
          items: busList.map((bus) {
            return DropdownMenuItem<Map<String, dynamic>>(
              value: bus,
              child: Text("Bus ${bus['bus_number']}"),
            );
          }).toList(),
          onChanged: (value) {
            selectedBusId = value;
          }
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text("Assign")),
        ],
      ),
    );

    if (result == true && selectedBusId != null) {
      // insert into assignments log
      await client.from("bus_assignments").insert({
        "child_name": child['full_name'],
        "bus_number": selectedBusId,
        "child_grad": child["grade"],
        "child_gender": child['gender'],
        "user_id": client.auth.currentUser!.id,
      });

      // ✅ update children table with assigned bus
      await client.from("children").update({
        "bus_number": selectedBusId!["bus_number"],
        "bus_id" : selectedBusId!["bus_id"]
      }).eq("id", child["id"]); // required WHERE clause

      _refresh();
    }
  }


  Widget _buildShimmer() {
    return ListView.builder(
      itemCount: 6,
      itemBuilder: (context, index) => Shimmer.fromColors(
        baseColor: Colors.grey.shade300,
        highlightColor: Colors.grey.shade100,
        child: ListTile(
          leading: CircleAvatar(backgroundColor: Colors.white, radius: 24),
          title: Container(height: 16, color: Colors.white, margin: const EdgeInsets.only(bottom: 6)),
          subtitle: Container(height: 14, color: Colors.white, margin: const EdgeInsets.only(right: 100)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Admin Dashboard"),
        centerTitle: true,
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: TextField(
                decoration: InputDecoration(
                  labelText: "Search by name or grade",
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onChanged: (value) {
                  _searchQuery = value;
                  _applyFilter();
                },
              ),
            ),
            Expanded(
              child: FutureBuilder<List<Map<String, dynamic>>>(
                future: _childrenFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) return _buildShimmer();
                  if (snapshot.hasError) return Center(child: Text("Error: ${snapshot.error}"));

                  final children = _filteredChildren;
                  if (children.isEmpty) return const Center(child: Text("No children found"));

                  final belowGrade7 = children.where((c) {
                    final grade = int.tryParse(c['grade']?.toString() ?? '');
                    return grade != null && grade < 7;
                  }).toList();

                  final grade7AndAbove = children.where((c) {
                    final grade = int.tryParse(c['grade']?.toString() ?? '');
                    return grade != null && grade >= 7;
                  }).toList();

                  belowGrade7.sort((a, b) {
                    final ga = int.tryParse(a['grade']?.toString() ?? '') ?? 0;
                    final gb = int.tryParse(b['grade']?.toString() ?? '') ?? 0;
                    if (ga == gb) {
                      final na = (a['full_name'] ?? '').toString().toLowerCase();
                      final nb = (b['full_name'] ?? '').toString().toLowerCase();
                      return na.compareTo(nb);
                    }
                    return ga.compareTo(gb);
                  });

                  grade7AndAbove.sort((a, b) {
                    final ga = int.tryParse(a['grade']?.toString() ?? '') ?? 0;
                    final gb = int.tryParse(b['grade']?.toString() ?? '') ?? 0;
                    if (ga == gb) {
                      final na = (a['full_name'] ?? '').toString().toLowerCase();
                      final nb = (b['full_name'] ?? '').toString().toLowerCase();
                      return na.compareTo(nb);
                    }
                    return ga.compareTo(gb);
                  });

                  return ListView(
                    children: [
                      if (belowGrade7.isNotEmpty) ...[
                        const Padding(
                          padding: EdgeInsets.all(12),
                          child: Text(
                            "Students Below Grade 7",
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                        ),
                        ...belowGrade7.map((child) => _buildChildCard(child)),
                      ],
                      if (grade7AndAbove.isNotEmpty) ...[
                        const Padding(
                          padding: EdgeInsets.all(12),
                          child: Text(
                            "Students Grade 7 and Above",
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                        ),
                        ...grade7AndAbove.map((child) => _buildChildCard(child)),
                      ],
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChildCard(Map<String, dynamic> child) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ListTile(
        leading: CircleAvatar(
          child: Text(child['full_name'] != null && child['full_name'].toString().isNotEmpty
              ? child['full_name'][0].toUpperCase()
              : '?'),
        ),
        title: Text(child['full_name'] ?? ''),
        subtitle: Row(
          children: [
            Text("Grade: ${child['grade'] ?? 'N/A'}"),
            Spacer(),
            child["bus_number"] == null ?
                Text("No bas assign"):
            Text("Bus assign: ${child["bus_number"]}", style: TextStyle(color: Colors.indigo, fontWeight: FontWeight.bold),)
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'edit') _editChild(child);
            if (value == 'delete') {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text("Delete Child"),
                  content: Text("Are you sure you want to delete ${child['full_name']}?"),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
                    ElevatedButton(
                      onPressed: () async {
                        await _deleteChild(child["id"]);
                        Navigator.of(context).pop();
                      },
                      child: const Text("Delete"),
                    ),
                  ],
                ),
              );
            }
            if (value == 'assign') _assignBus(child);
          },
          itemBuilder: (context) => [
            const PopupMenuItem(value: 'edit', child: Text("Edit")),
            const PopupMenuItem(value: 'delete', child: Text("Delete")),
            const PopupMenuItem(value: 'assign', child: Text("Assign to Bus")),
          ],
        ),
      ),
    );
  }
}

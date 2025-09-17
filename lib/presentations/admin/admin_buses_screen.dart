import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'bus_student_screen.dart';

class AdminBusesScreen extends StatefulWidget {
  const AdminBusesScreen({super.key});

  @override
  State<AdminBusesScreen> createState() => _AdminBusesScreenState();
}

class _AdminBusesScreenState extends State<AdminBusesScreen> {
  final client = Supabase.instance.client;
  late Future<List<Map<String, dynamic>>> _busesFuture;

  @override
  void initState() {
    super.initState();
    _busesFuture = _fetchBuses();
  }

  Future<List<Map<String, dynamic>>> _fetchBuses() async {
    final res = await client
        .from("buses")
        .select("id, bus_number, driver_name, capacity")
        .order("created_at", ascending: false);
    return List<Map<String, dynamic>>.from(res);
  }

  Future<void> _refresh() async {
    setState(() {
      _busesFuture = _fetchBuses();
    });
  }

  Future<void> _addOrEditBus({Map<String, dynamic>? bus}) async {
    final busNumberController =
    TextEditingController(text: bus?['bus_number'] ?? '');
    final driverController =
    TextEditingController(text: bus?['driver_name'] ?? '');
    final capacityController =
    TextEditingController(text: bus?['capacity']?.toString() ?? '');
    final busIdController = TextEditingController(
      text: bus?['bus_id'] ?? '');

    final result = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(bus == null ? "Add Bus" : "Edit Bus"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: busNumberController,
              decoration: const InputDecoration(labelText: "Bus Number"),
            ),
            TextField(
              controller: driverController,
              decoration: const InputDecoration(labelText: "Driver Name"),
            ),
            TextField(
              controller: capacityController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Capacity"),
            ),
            TextField(
              controller: busIdController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "bus Id"),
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
      if (bus == null) {
        await client.from("buses").insert({
          "bus_number": busNumberController.text,
          "driver_name": driverController.text,
          "user_id": client.auth.currentUser!.id,
          "bus_id" : busIdController.text,
          "capacity": int.tryParse(capacityController.text) ?? 0,
        });
      } else {
        await client.from("buses").update({
          "bus_number": busNumberController.text,
          "driver_name": driverController.text,
          "bus_id" : busIdController.text,
          "user_id": client.auth.currentUser!.id,
          "capacity": int.tryParse(capacityController.text) ?? 0,
        }).eq("id", bus["id"]);
      }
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
          leading: CircleAvatar(backgroundColor: Colors.white, radius: 24),
          title: Container(
              height: 16,
              color: Colors.white,
              margin: const EdgeInsets.only(bottom: 6)),
          subtitle: Container(
              height: 14,
              color: Colors.white,
              margin: const EdgeInsets.only(right: 100)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Manage Buses"),
        centerTitle: true,
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: FutureBuilder<List<Map<String, dynamic>>>(
          future: _busesFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return _buildShimmer();
            }
            if (snapshot.hasError) {
              return Center(child: Text("Error: ${snapshot.error}"));
            }

            final buses = snapshot.data ?? [];
            if (buses.isEmpty) {
              return const Center(child: Text("No buses found"));
            }

            return ListView.builder(
              itemCount: buses.length,
              itemBuilder: (context, index) {
                final bus = buses[index];
                return Card(
                  margin:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: ListTile(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => BusStudentsScreen(
                            busNumber: bus['bus_number'],
                          ),
                        ),
                      );
                    },
                    leading: CircleAvatar(
                        child: Text(bus['bus_number']?.toString() ?? '?')),
                    title: Text("Bus ${bus['bus_number']}"),
                    subtitle: Text(
                        "Driver: ${bus['driver_name']} | Capacity: ${bus['capacity']}"),
                    trailing: PopupMenuButton<String>(
                      onSelected: (value) {
                        if (value == 'edit') _addOrEditBus(bus: bus);
                        if (value == 'delete') {
                          showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text("Delete Bus"),
                              content: Text(
                                  "Are you sure you want to delete Bus ${bus['bus_number']}?"),
                              actions: [
                                TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: const Text("Cancel")),
                                ElevatedButton(
                                  onPressed: () async {
                                    await client
                                        .from("buses")
                                        .delete()
                                        .eq("id", bus["id"]);
                                    _refresh();
                                    Navigator.pop(context);
                                  },
                                  child: const Text("Delete"),
                                ),
                              ],
                            ),
                          );
                        }
                      },
                      itemBuilder: (context) => const [
                        PopupMenuItem(value: 'edit', child: Text("Edit")),
                        PopupMenuItem(value: 'delete', child: Text("Delete")),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addOrEditBus(),
        label: const Text("Add Bus"),
        icon: const Icon(Icons.add),
      ),
    );
  }
}


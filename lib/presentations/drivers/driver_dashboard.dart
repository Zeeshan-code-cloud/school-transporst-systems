// lib/screens/driver_dashboard.dart

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DriverDashboard extends StatefulWidget {
  final String id;
  const DriverDashboard({super.key, required this.id});

  @override
  State<DriverDashboard> createState() => _DriverDashboardState();
}

class _DriverDashboardState extends State<DriverDashboard> {
  final client = Supabase.instance.client;
  List<Map<String, dynamic>> students = [];
  bool isLoading = true;

  Timer? _locationTimer;
  bool isUpdatingLocation = false;

  String? driverName;
  String? totalStudents;
  String? studentStatus;

  LatLng? _currentBusPosition;
  GoogleMapController? _mapController;

  @override
  void initState() {
    super.initState();
    _fetchStudents();
    _fetchBusInfo();
    _checkLocationPermission();
    _fetchStudentsStatus();
  }

  @override
  void dispose() {
    _locationTimer?.cancel();
    super.dispose();
  }

  Future<void> _fetchStudentsStatus() async {
    final res = await client
        .from("children")
        .select("status")
        .eq("bus_id", widget.id)
        .maybeSingle()
        .limit(1);
    if (res != null) {
      setState(() {
        studentStatus = res["status"];
      });
      print("Updated student status: $studentStatus");
    }
  }

  Future<void> _fetchStudents() async {
    final res = await client
        .from("children")
        .select("id, full_name, grade, gender, status")
        .eq("bus_id", widget.id);

    setState(() {
      students = List<Map<String, dynamic>>.from(res);
      isLoading = false;
    });
  }

  Future<void> _fetchBusInfo() async {
    try {
      final res = await client
          .from("buses")
          .select("driver_name, capacity")
          .eq("bus_id", widget.id)
          .maybeSingle();

      if (res != null) {
        setState(() {
          driverName = res["driver_name"] ?? "Unknown";
          totalStudents = res["capacity"]?.toString() ?? "0";
        });

        await client.from("bus_current_location_updates").insert({
          "bus_id": widget.id,
          "driver_name": driverName,
          "total_students": totalStudents,
          "status": studentStatus,
          "latitude": null,
          "longitude": null,
          "updated_at": DateTime.now().toIso8601String(),
        });

        print("Initial bus info inserted ✅");
      } else {
        print("No matching bus found for bus_id = ${widget.id}");
      }
    } catch (e) {
      print("Error fetching bus info: $e");
    }
  }

  Future<void> _updateStatusForAll(String status) async {
    try {
      final res = await client
          .from("children")
          .update({"status": status})
          .eq("bus_id", widget.id)
          .select();

      if (res.isNotEmpty) {
        print("Updated all students to $status");
        _fetchStudents();
      }
    } catch (e) {
      print("Error updating status for all: $e");
    }
  }

  Future<void> _updateStatusForChild(String childId, String status) async {
    try {
      final res = await client
          .from("children")
          .update({"status": status})
          .eq("id", int.parse(childId))
          .select();

      if (res.isNotEmpty) {
        print("Updated child $childId → $status");
      }
    } catch (e) {
      print("Error updating child status: $e");
    }
  }

  Future<void> _checkLocationPermission() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.deniedForever ||
        permission == LocationPermission.denied) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Location permission is required.")),
      );
    }
  }

  void _toggleLocationUpdates() {
    if (isUpdatingLocation) {
      _stopLocationUpdates();
    } else {
      _startLocationUpdates();
    }
  }

  void _startLocationUpdates() async {
    if (driverName == null || totalStudents == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Bus info not loaded yet.")),
      );
      return;
    }

    setState(() {
      isUpdatingLocation = true;
    });

    try {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      _updateBusMarker(position.latitude, position.longitude);

      await client.from("bus_current_location_updates").update({
        "latitude": position.latitude,
        "longitude": position.longitude,
        "updated_at": DateTime.now().toIso8601String(),
      }).eq("bus_id", widget.id);
    } catch (e) {
      print("Error getting initial location: $e");
    }

    _locationTimer =
        Timer.periodic(const Duration(seconds: 10), (timer) async {
          try {
            final position = await Geolocator.getCurrentPosition(
              desiredAccuracy: LocationAccuracy.high,
            );

            await client.from("bus_current_location_updates").update({
              "latitude": position.latitude,
              "longitude": position.longitude,
              "updated_at": DateTime.now().toIso8601String(),
            }).eq("bus_id", widget.id);

            _updateBusMarker(position.latitude, position.longitude);
          } catch (e) {
            print("Error updating location: $e");
          }
        });
  }

  void _stopLocationUpdates() {
    _locationTimer?.cancel();
    setState(() {
      isUpdatingLocation = false;
    });
  }

  void _updateBusMarker(double lat, double lng) {
    setState(() {
      _currentBusPosition = LatLng(lat, lng);
    });

    if (_mapController != null && _currentBusPosition != null) {
      _mapController!.animateCamera(
        CameraUpdate.newLatLng(_currentBusPosition!),
      );
    }
  }

  Color? _statusBackgroundColor(String? status) {
    switch (status) {
      case "picked_up":
        return Colors.green[100];
      case "dropped":
        return Colors.blue[100];
      case "waiting":
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
            onPressed: () {
              context.go("/DriverNumberScreen");
            },
            icon: const Icon(Icons.arrow_back_ios_outlined)),
        title: Text("Driver Dashboard - Bus ${widget.id}"),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
        children: [
          // ✅ Google Map Section
          SizedBox(
            height: 250,
            child: GoogleMap(
              initialCameraPosition: CameraPosition(
                target: _currentBusPosition ?? const LatLng(0, 0),
                zoom: 16,
              ),
              onMapCreated: (controller) {
                _mapController = controller;
              },
              markers: _currentBusPosition == null
                  ? {}
                  : {
                Marker(
                  markerId: const MarkerId("bus"),
                  position: _currentBusPosition!,
                  infoWindow: InfoWindow(title: "Bus ${widget.id}"),
                ),
              },
            ),
          ),

          // ✅ Student List
          Expanded(
            child: ListView.builder(
              itemCount: students.length,
              itemBuilder: (context, index) {
                final student = students[index];
                return Card(
                  margin: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 6),
                  color: _statusBackgroundColor(student['status']),
                  child: ListTile(
                    leading: CircleAvatar(
                      child: Text(student['full_name'][0].toUpperCase()),
                    ),
                    title: Text(student['full_name']),
                    subtitle: Text(
                      "Grade: ${student['grade']} | Gender: ${student['gender']}",
                    ),
                    trailing: DropdownButton<String>(
                      value:
                      (student['status'] ?? 'waiting').toString(),
                      items: const [
                        DropdownMenuItem(
                            value: "waiting", child: Text("Waiting")),
                        DropdownMenuItem(
                            value: "picked_up",
                            child: Text("Picked Up")),
                        DropdownMenuItem(
                            value: "dropped", child: Text("Dropped")),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            students[index]['status'] = value;
                          });
                          _updateStatusForChild(
                              student['id'].toString(), value);
                        }
                      },
                      dropdownColor: Colors.white,
                    ),
                  ),
                );
              },
            ),
          ),

          // ✅ Control Buttons
          Padding(
            padding: const EdgeInsets.all(2.0),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _updateStatusForAll("picked_up"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                    ),
                    child: const Text(
                      "Picked All",
                      style: TextStyle(
                          fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(width: 2),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _updateStatusForAll("dropped"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                    ),
                    child: const Text(
                      "Dropped All",
                      style: TextStyle(
                          fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(width: 2),
                Expanded(
                  child: ElevatedButton(
                    onPressed: (driverName != null &&
                        totalStudents != null)
                        ? _toggleLocationUpdates
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                    ),
                    child: Text(
                      isUpdatingLocation
                          ? "Stop Location"
                          : "Start Location",
                      style: const TextStyle(
                          fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

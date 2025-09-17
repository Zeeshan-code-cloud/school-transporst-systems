// lib/screens/parent_dashboard.dart

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:parent_app/presentations/parent/child_details_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shimmer/shimmer.dart';

class ParentDashboard extends StatefulWidget {
  const ParentDashboard({Key? key}) : super(key: key);

  @override
  State<ParentDashboard> createState() => _ParentDashboardState();
}

class _ParentDashboardState extends State<ParentDashboard> {
  final client = Supabase.instance.client;
  List<Map<String, dynamic>> _children = [];
  bool _isLoading = true;

  double? latitude;
  double? longitude;
  DateTime? updatedAt;

  @override
  void initState() {
    super.initState();
    _loadChildren();
    _subscribeToRealtime();
    _fetchLatestLocation();
  }

  Future<void> _loadChildren() async {
    final user = client.auth.currentUser;
    if (user == null) throw Exception("Not logged in");

    final res = await client
        .from('children')
        .select("id, full_name, grade, gender, status, bus_id")
        .eq('user_id', user.id)
        .order('created_at', ascending: false);

    setState(() {
      _children = List<Map<String, dynamic>>.from(res);
      _isLoading = false;
    });
  }

  /// Fetch the latest bus location once when screen loads
  Future<void> _fetchLatestLocation() async {
    final response = await client
        .from('bus_current_location_updates')
        .select()
        .order('updated_at', ascending: false)
        .limit(1);

    if (response.isNotEmpty) {
      final row = response.first;
      setState(() {
        latitude = (row['latitude'] as num).toDouble();
        longitude = (row['longitude'] as num).toDouble();
        updatedAt = DateTime.parse(row['updated_at']);
      });
    }
  }



  /// Listen for realtime updates (when new row is inserted/updated)
  void _subscribeToRealtime() {
    client
        .channel('bus_location_channel')
        .onPostgresChanges(
      event: PostgresChangeEvent.all,
      schema: 'public',
      table: 'bus_current_location_updates',
      callback: (payload) {
        final updated = payload.newRecord;
        setState(() {
          latitude = (updated['latitude'] as num).toDouble();
          longitude = (updated['longitude'] as num).toDouble();
          updatedAt = DateTime.parse(updated['updated_at']);
        });
      },
    )
        .subscribe();
  }


  Future<void> _refresh() async {
    await _loadChildren();
  }

  Widget _buildShimmerList() {
    return ListView.builder(
      itemCount: 5,
      itemBuilder: (_, __) => Shimmer.fromColors(
        baseColor: Colors.grey.shade300,
        highlightColor: Colors.grey.shade100,
        child: Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: ListTile(
            title: Container(height: 16, color: Colors.white),
            subtitle: Container(height: 14, color: Colors.white),
            trailing: Container(height: 14, width: 40, color: Colors.white),
          ),
        ),
      ),
    );
  }

  /// --- Tab 1: Google Maps with markers ---
  Widget _buildMapTab() {
    final markers = <Marker>{};

    if (latitude != null && longitude != null) {
      markers.add(
        Marker(
          markerId: const MarkerId("bus"),
          position: LatLng(latitude!, longitude!),
          infoWindow: InfoWindow(
            title: "Bus Location",
            snippet: "Updated at: ${updatedAt ?? 'unknown'}",
          ),
        ),
      );
    }

    return Scaffold(
      body: GoogleMap(
        initialCameraPosition: CameraPosition(
          target: LatLng(latitude!, longitude!),
          zoom: 15,
        ),
        markers: markers,
      ),
      floatingActionButton: FloatingActionButton(onPressed: (){
        print(latitude);
        print(longitude);
      }, child: Text("print"),),
    );
  }

  /// --- Tab 2: Children List ---
  Widget _buildChildrenListTab() {
    return Scaffold(
      body: ListView.builder(
        itemCount: _children.length,
        itemBuilder: (context, index) {
          final child = _children[index];
          final status = (child['status'] ?? "waiting").toString();
      
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: ListTile(
              title: Text(child['full_name'] ?? ''),
              subtitle: Text(
                "Grade: ${child['grade'] ?? 'N/A'} | Gender: ${child['gender'] ?? 'N/A'}",
              ),
              trailing: Text(
                status,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: status == "picked_up"
                      ? Colors.green
                      : status == "dropped"
                      ? Colors.blue
                      : Colors.orange,
                ),
              ),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => ChildDetailScreen(child: child),
                ),
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          context.go("/addChild_screen");
        },
        label: const Text("Add"),
        icon: const Icon(Icons.add),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2, // Two tabs
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Parent Dashboard"),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.map), text: "Live Location"),
              Tab(icon: Icon(Icons.list), text: "Children"),
            ],
          ),
        ),
        body: RefreshIndicator(
          onRefresh: _refresh,
          child: _isLoading
              ? _buildShimmerList()
              : _children.isEmpty
              ? const Center(child: Text("No children added yet"))
              : TabBarView(
            children: [
              _buildMapTab(),
              _buildChildrenListTab(),
            ],
          ),
        ),

      ),
    );
  }
}

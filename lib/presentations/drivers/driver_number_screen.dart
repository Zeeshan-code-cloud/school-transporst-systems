import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ndialog/ndialog.dart';
import 'package:parent_app/presentations/drivers/driver_dashboard.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DriverNumberScreen extends StatefulWidget {
  const DriverNumberScreen({super.key});

  @override
  State<DriverNumberScreen> createState() => _DriverNumberScreenState();
}

class _DriverNumberScreenState extends State<DriverNumberScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _numberController = TextEditingController();
  late AnimationController _animationController;


  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _numberController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(

        elevation: 0,
        backgroundColor: Colors.transparent,
        leading: IconButton(onPressed: (){
          context.go("/login");
        }, icon: Icon(Icons.arrow_back_ios_outlined)),
      ),
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          AnimatedBuilder(
            animation: _animationController,
            builder: (context, child) {
              return Stack(
                children: [
                  _buildAnimatedContainer(Colors.blueAccent, 150, 100),
                  _buildAnimatedContainer(Colors.pinkAccent, 250, 200),
                  _buildAnimatedContainer(Colors.orangeAccent, 350, 300),
                ],
              );
            },
          ),
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 50, sigmaY: 50),
            child: Container(color: Colors.black.withOpacity(0.2)),
          ),
          Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [

                  const SizedBox(height: 20),
                  TextField(
                    controller: _numberController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      hintText: "Enter your bus id",
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.8),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                      prefixIcon: const Icon(Icons.badge),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () async {
                        final busIdInput = _numberController.text.trim();

                        if (busIdInput.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("Please enter a bus ID")),
                          );
                          return;
                        }

                        ProgressDialog progressDialog = ProgressDialog(
                          context,
                          title: const Text("Processing"),
                          message: const Text("Please wait"),
                        );
                        progressDialog.show();

                        try {
                          // Fetch one row where bus_id matches
                          final response = await Supabase.instance.client
                              .from("children")
                              .select("bus_id")
                              .eq("bus_id", busIdInput)
                              .limit(1);  // 👈 prevent multiple row error

                          if (response.isNotEmpty) {
                            final id = response.first["bus_id"].toString();
                            print("your bus id is : $id");
                            progressDialog.dismiss();

                            context.go('/driverDashboard/$id');
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text("Bus ID is incorrect")),
                            );
                          }

                          progressDialog.dismiss();
                        } on PostgrestException catch (e) {
                          progressDialog.dismiss();
                          print("Supabase error: ${e.message}");
                        } catch (e) {
                          progressDialog.dismiss();
                          print("Unexpected error: $e");
                        }
                      },

                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepPurple,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text(
                        "Continue",
                        style: TextStyle(
                            color : Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnimatedContainer(Color color, double top, double left) {
    return AnimatedPositioned(
      duration: const Duration(seconds: 5),
      top: top + (10 * _animationController.value),
      left: left + (20 * _animationController.value),
      child: Container(
        width: 200,
        height: 200,
        decoration: BoxDecoration(
          color: color.withOpacity(0.4),
          borderRadius: BorderRadius.circular(100),
        ),
      ),
    );
  }
}

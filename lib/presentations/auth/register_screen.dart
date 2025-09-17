import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';
import 'package:parent_app/presentations/auth_bloc/auth_bloc.dart';

class RegisterScreen extends StatelessWidget {
  RegisterScreen({Key? key}) : super(key: key);

  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _roleController = TextEditingController();
  final TextEditingController _nameController  = TextEditingController();

  final List<String> _roles = ["parent", "admin"];
  File? profile_img;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFBCFBFF),
      body: Stack(
        children: [
          SizedBox(
            height: 200,
            width: 200,
            child: Positioned(
              top: MediaQuery.of(context).size.height * 0.18,
              left: -MediaQuery.of(context).size.width * 0.32,
              child: Lottie.asset(
                "assets/animations/Loading_circles.json",
                fit: BoxFit.cover,
                repeat: true,
              ),
            ),
          ),
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 400, sigmaY: 400),
            child: Container(color: Colors.white38),
          ),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Welcome! \nCreate your account \nto continue",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        const SizedBox(height: 40),
                        Stack(
                          children : [
                            CircleAvatar(
                              radius: 40,
                              child:  profile_img == null ?
                              Icon(Icons.person) :
                              Image.network(""),
                            ),
                            Positioned(
                              top: 45,
                                left: 20,
                                child:   IconButton(onPressed: (){

                                }, icon: Icon(Icons.add_circle)))
                          ]
                        ),
                         const SizedBox(height: 20,),
                        TextFormField(
                          controller: _nameController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: InputDecoration(
                            labelText: "Name",
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            prefixIcon: const Icon(Icons.person),
                          ),
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                          validator: (value) {
                            if (value == null || value.length < 3) {
                              return "Please enter valid name";
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 20),
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: InputDecoration(
                            labelText: "Email",
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            prefixIcon: const Icon(Icons.email),
                          ),
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return "Please enter your email";
                            }
                            if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
                              return "Enter a valid email";
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 20),
                        TextFormField(
                          controller: _passwordController,
                          obscureText: true,
                          decoration: InputDecoration(
                            labelText: "Password",
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            prefixIcon: const Icon(Icons.lock),
                          ),
                          autovalidateMode: AutovalidateMode.onUserInteraction,

                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return "Please enter your password";
                            }
                            if (value.length < 6) {
                              return "Password must be at least 6 characters";
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),
                        DropdownButtonFormField<String>(
                          decoration: InputDecoration(
                            labelText: "Role",
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            prefixIcon: const Icon(Icons.account_circle),
                          ),
                          value: _roles.first,
                          items: _roles
                              .map((role) =>
                              DropdownMenuItem(value: role, child: Text(role)))
                              .toList(),
                          onChanged: (value) {
                            if (value != null) {
                              _roleController.text = value;
                            }
                          },
                          validator: (value) =>
                          value == null ? "Please select a role" : null,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text("Already have account"),
                      const SizedBox(width: 10),
                      GestureDetector(
                        onTap: () => context.go('/login'),
                        child: const Text(
                          "Login",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.blueAccent,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),


                  BlocConsumer<AuthBloc, AuthState>(
                    listener: (context, state) {
                      if (state is AuthSuccess) {
                        if (state.navigateTo == "parent") {
                          context.go('/parent_dashboard');
                        } else {
                          context.go('/admin_home');
                        }
                      } else if (state is AuthFailure) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(state.message ?? 'Something went wrong')),
                        );
                      }
                    },
                    builder: (context, state) {
                      if (state is AuthLoading) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      return SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blueAccent,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () {
                            if (_formKey.currentState!.validate()) {
                              final email = _emailController.text.trim();
                              final password = _passwordController.text.trim();
                              final role = _roleController.text.trim();
                              final name = _nameController.text.trim();

                              print("Email entered: '$email'"); // debug
                              print("password entered : $password");


                              context.read<AuthBloc>().add(
                                SignUp(
                                  name: name,
                                  profile_image : "",
                                  email: email,
                                  password: password,
                                  role: role,),
                              );
                            }
                          },
                          child: const Text(
                            "Create",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      );
                    },
                  )

                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

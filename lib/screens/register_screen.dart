// import 'dart:ui';
// import 'package:flutter/material.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'login_screen.dart';
//
// class RegisterScreen extends StatefulWidget {
//   const RegisterScreen({super.key});
//
//   @override
//   State<RegisterScreen> createState() => _RegisterScreenState();
// }
//
// class _RegisterScreenState extends State<RegisterScreen> {
//   final _formKey = GlobalKey<FormState>();
//   final TextEditingController _nameController = TextEditingController();
//   final TextEditingController _emailController = TextEditingController();
//   final TextEditingController _passwordController = TextEditingController();
//   bool _loading = false;
//
//   Future<void> _register() async {
//     if (!_formKey.currentState!.validate()) return;
//
//     setState(() => _loading = true);
//     try {
//       // Create user with Firebase Auth
//       final credential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
//         email: _emailController.text.trim(),
//         password: _passwordController.text.trim(),
//       );
//
//       // Store user data in Firestore
//       await FirebaseFirestore.instance
//           .collection('users')
//           .doc(credential.user!.uid)
//           .set({
//         'uid': credential.user!.uid,
//         'name': _nameController.text.trim(),
//         'email': _emailController.text.trim(),
//         'createdAt': Timestamp.now(),
//       });
//
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Registration successful!')),
//       );
//
//       Navigator.pushReplacement(
//         context,
//         MaterialPageRoute(builder: (context) => const LoginScreen()),
//       );
//     } on FirebaseAuthException catch (e) {
//       String message = 'Something went wrong';
//       if (e.code == 'email-already-in-use') message = 'Email already in use';
//       else if (e.code == 'invalid-email') message = 'Invalid email';
//       else if (e.code == 'weak-password') message = 'Weak password';
//
//       ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
//     } finally {
//       setState(() => _loading = false);
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Stack(
//         children: [
//           // Gradient background
//           Container(
//             decoration: const BoxDecoration(
//               gradient: LinearGradient(
//                 begin: Alignment.topLeft,
//                 end: Alignment.bottomRight,
//                 colors: [
//                   Color(0xFF0f2027),
//                   Color(0xFF203a43),
//                   Color(0xFF2c5364),
//                 ],
//               ),
//             ),
//           ),
//
//           // Glassmorphic container
//           Center(
//             child: Padding(
//               padding: const EdgeInsets.all(24),
//               child: ClipRRect(
//                 borderRadius: BorderRadius.circular(24),
//                 child: BackdropFilter(
//                   filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
//                   child: Container(
//                     width: double.infinity,
//                     padding: const EdgeInsets.all(24),
//                     decoration: BoxDecoration(
//                       color: Colors.white.withOpacity(0.2),
//                       borderRadius: BorderRadius.circular(24),
//                       border: Border.all(
//                         color: Colors.white.withOpacity(0.3),
//                         width: 1.5,
//                       ),
//                     ),
//                     child: Form(
//                       key: _formKey,
//                       child: Column(
//                         mainAxisSize: MainAxisSize.min,
//                         children: [
//                           const Text(
//                             'Create Account',
//                             style: TextStyle(
//                               fontSize: 28,
//                               fontWeight: FontWeight.bold,
//                               color: Colors.white,
//                             ),
//                           ),
//                           const SizedBox(height: 10),
//                           const Text(
//                             'Sign up to get started',
//                             style: TextStyle(fontSize: 16, color: Colors.white70),
//                           ),
//                           const SizedBox(height: 30),
//
//                           // Name Field
//                           TextFormField(
//                             controller: _nameController,
//                             style: const TextStyle(color: Colors.white),
//                             decoration: InputDecoration(
//                               prefixIcon: const Icon(Icons.person, color: Colors.white),
//                               labelText: 'Full Name',
//                               labelStyle: const TextStyle(color: Colors.white70),
//                               enabledBorder: OutlineInputBorder(
//                                 borderSide: const BorderSide(color: Colors.white54),
//                                 borderRadius: BorderRadius.circular(12),
//                               ),
//                               focusedBorder: OutlineInputBorder(
//                                 borderSide: const BorderSide(color: Colors.white),
//                                 borderRadius: BorderRadius.circular(12),
//                               ),
//                             ),
//                             validator: (v) =>
//                             v != null && v.isNotEmpty ? null : 'Enter your name',
//                           ),
//                           const SizedBox(height: 20),
//
//                           // Email Field
//                           TextFormField(
//                             controller: _emailController,
//                             style: const TextStyle(color: Colors.white),
//                             decoration: InputDecoration(
//                               prefixIcon: const Icon(Icons.email, color: Colors.white),
//                               labelText: 'Email',
//                               labelStyle: const TextStyle(color: Colors.white70),
//                               enabledBorder: OutlineInputBorder(
//                                 borderSide: const BorderSide(color: Colors.white54),
//                                 borderRadius: BorderRadius.circular(12),
//                               ),
//                               focusedBorder: OutlineInputBorder(
//                                 borderSide: const BorderSide(color: Colors.white),
//                                 borderRadius: BorderRadius.circular(12),
//                               ),
//                             ),
//                             validator: (v) =>
//                             v != null && v.contains('@') ? null : 'Enter a valid email',
//                           ),
//                           const SizedBox(height: 20),
//
//                           // Password Field
//                           TextFormField(
//                             controller: _passwordController,
//                             obscureText: true,
//                             style: const TextStyle(color: Colors.white),
//                             decoration: InputDecoration(
//                               prefixIcon: const Icon(Icons.lock, color: Colors.white),
//                               labelText: 'Password',
//                               labelStyle: const TextStyle(color: Colors.white70),
//                               enabledBorder: OutlineInputBorder(
//                                 borderSide: const BorderSide(color: Colors.white54),
//                                 borderRadius: BorderRadius.circular(12),
//                               ),
//                               focusedBorder: OutlineInputBorder(
//                                 borderSide: const BorderSide(color: Colors.white),
//                                 borderRadius: BorderRadius.circular(12),
//                               ),
//                             ),
//                             validator: (v) =>
//                             v != null && v.length >= 6 ? null : 'Min 6 characters',
//                           ),
//                           const SizedBox(height: 30),
//
//                           // Register Button
//                           SizedBox(
//                             width: double.infinity,
//                             child: ElevatedButton(
//                               onPressed: _loading ? null : _register,
//                               style: ElevatedButton.styleFrom(
//                                 backgroundColor: Colors.white.withOpacity(0.3),
//                                 foregroundColor: Colors.white,
//                                 padding: const EdgeInsets.symmetric(vertical: 14),
//                                 shape: RoundedRectangleBorder(
//                                   borderRadius: BorderRadius.circular(12),
//                                 ),
//                                 elevation: 0,
//                               ),
//                               child: _loading
//                                   ? const CircularProgressIndicator(color: Colors.white)
//                                   : const Text(
//                                 'REGISTER',
//                                 style: TextStyle(
//                                   fontSize: 18,
//                                   fontWeight: FontWeight.bold,
//                                   letterSpacing: 1,
//                                 ),
//                               ),
//                             ),
//                           ),
//                           const SizedBox(height: 10),
//
//                           TextButton(
//                             onPressed: () {
//                               Navigator.pushReplacement(
//                                 context,
//                                 MaterialPageRoute(builder: (context) => const LoginScreen()),
//                               );
//                             },
//                             child: const Text(
//                               'Already have an account? Login',
//                               style: TextStyle(color: Colors.white70),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }


import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _loading = false;

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);
    try {
      final credential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      await FirebaseFirestore.instance.collection('users').doc(credential.user!.uid).set({
        'uid': credential.user!.uid,
        'name': _nameController.text.trim(),
        'email': _emailController.text.trim(),
        'createdAt': Timestamp.now(),
        'infoCompleted': false,
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Registration successful!')),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    } on FirebaseAuthException catch (e) {
      String message = 'Something went wrong';
      if (e.code == 'email-already-in-use') message = 'Email already in use';
      else if (e.code == 'invalid-email') message = 'Invalid email';
      else if (e.code == 'weak-password') message = 'Weak password';

      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF0f2027), Color(0xFF203a43), Color(0xFF2c5364)],
              ),
            ),
          ),
          Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: Colors.white.withOpacity(0.3), width: 1.5),
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('Create Account',
                              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
                          const SizedBox(height: 10),
                          const Text('Sign up to get started',
                              style: TextStyle(fontSize: 16, color: Colors.white70)),
                          const SizedBox(height: 30),
                          TextFormField(
                            controller: _nameController,
                            style: const TextStyle(color: Colors.white),
                            decoration: const InputDecoration(
                              prefixIcon: Icon(Icons.person, color: Colors.white),
                              labelText: 'Full Name',
                              labelStyle: TextStyle(color: Colors.white70),
                              enabledBorder: OutlineInputBorder(
                                borderSide: BorderSide(color: Colors.white54),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderSide: BorderSide(color: Colors.white),
                              ),
                            ),
                            validator: (v) => v!.isNotEmpty ? null : 'Enter your name',
                          ),
                          const SizedBox(height: 20),
                          TextFormField(
                            controller: _emailController,
                            style: const TextStyle(color: Colors.white),
                            decoration: const InputDecoration(
                              prefixIcon: Icon(Icons.email, color: Colors.white),
                              labelText: 'Email',
                              labelStyle: TextStyle(color: Colors.white70),
                              enabledBorder: OutlineInputBorder(
                                borderSide: BorderSide(color: Colors.white54),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderSide: BorderSide(color: Colors.white),
                              ),
                            ),
                            validator: (v) => v!.contains('@') ? null : 'Enter valid email',
                          ),
                          const SizedBox(height: 20),
                          TextFormField(
                            controller: _passwordController,
                            obscureText: true,
                            style: const TextStyle(color: Colors.white),
                            decoration: const InputDecoration(
                              prefixIcon: Icon(Icons.lock, color: Colors.white),
                              labelText: 'Password',
                              labelStyle: TextStyle(color: Colors.white70),
                              enabledBorder: OutlineInputBorder(
                                borderSide: BorderSide(color: Colors.white54),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderSide: BorderSide(color: Colors.white),
                              ),
                            ),
                            validator: (v) => v!.length >= 6 ? null : 'Min 6 characters',
                          ),
                          const SizedBox(height: 30),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: _loading ? null : _register,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white.withOpacity(0.3),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 14),
                              ),
                              child: _loading
                                  ? const CircularProgressIndicator(color: Colors.white)
                                  : const Text('REGISTER', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                            ),
                          ),
                          const SizedBox(height: 10),
                          TextButton(
                            onPressed: () {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(builder: (context) => const LoginScreen()),
                              );
                            },
                            child: const Text('Already have an account? Login',
                                style: TextStyle(color: Colors.white70)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

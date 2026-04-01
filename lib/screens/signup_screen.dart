import 'package:flutter/material.dart';
import '../models/user_model.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  _SignUpScreenState createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  String name = '', email = '', password = '';
  double height = 0, weight = 0;
  int age = 0;
  String gender = 'Male', allergies = '', disease = '', diabeticStatus = 'Non-Diabetic';

  void _register() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      UserModel newUser = UserModel(
        name: name,
        email: email,
        height: height,
        weight: weight,
        age: age,
        gender: gender,
        allergies: allergies,
        disease: disease,
        diabeticStatus: diabeticStatus,
      );

      print("✅ Registered user: ${newUser.name}");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("User registered locally (no DB yet)")),
      );

      Navigator.pushReplacementNamed(context, '/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Sign Up")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(decoration: const InputDecoration(labelText: "Name"), onSaved: (v) => name = v!),
              TextFormField(decoration: const InputDecoration(labelText: "Email"), onSaved: (v) => email = v!),
              TextFormField(decoration: const InputDecoration(labelText: "Password"), obscureText: true, onSaved: (v) => password = v!),
              TextFormField(decoration: const InputDecoration(labelText: "Height (cm)"), keyboardType: TextInputType.number, onSaved: (v) => height = double.parse(v!)),
              TextFormField(decoration: const InputDecoration(labelText: "Weight (kg)"), keyboardType: TextInputType.number, onSaved: (v) => weight = double.parse(v!)),
              TextFormField(decoration: const InputDecoration(labelText: "Age"), keyboardType: TextInputType.number, onSaved: (v) => age = int.parse(v!)),
              DropdownButtonFormField(
                value: gender,
                items: ['Male', 'Female', 'Other'].map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
                onChanged: (v) => gender = v!,
                decoration: const InputDecoration(labelText: "Gender"),
              ),
              TextFormField(decoration: const InputDecoration(labelText: "Allergic Foods"), onSaved: (v) => allergies = v!),
              TextFormField(decoration: const InputDecoration(labelText: "Disease (if any)"), onSaved: (v) => disease = v!),
              DropdownButtonFormField(
                value: diabeticStatus,
                items: ['Diabetic', 'Non-Diabetic'].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                onChanged: (v) => diabeticStatus = v!,
                decoration: const InputDecoration(labelText: "Diabetic Status"),
              ),
              const SizedBox(height: 20),
              ElevatedButton(onPressed: _register, child: const Text("Register")),
            ],
          ),
        ),
      ),
    );
  }
}

// import 'dart:math';
// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:nutri/screens/weekly_diet_screen.dart';
// import 'nutrition_trends_screen.dart';
//
// class UserInfoScreen extends StatefulWidget {
//   const UserInfoScreen({super.key});
//
//   @override
//   State<UserInfoScreen> createState() => _UserInfoScreenState();
// }
//
// class _UserInfoScreenState extends State<UserInfoScreen> {
//   final _formKey = GlobalKey<FormState>();
//   final _ageController = TextEditingController();
//   final _heightController = TextEditingController();
//   final _weightController = TextEditingController();
//   final _allergyController = TextEditingController();
//   final _diseaseController = TextEditingController();
//
//   String _gender = "Male";
//   String _foodType = "Veg";
//   bool _isDiabetic = false;
//   bool _isLoading = false;
//   bool _isFetching = true;
//
//   @override
//   void initState() {
//     super.initState();
//     _loadUserData();
//   }
//
//   Future<void> _loadUserData() async {
//     try {
//       final user = FirebaseAuth.instance.currentUser;
//       if (user == null) return;
//
//       final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
//
//       if (doc.exists) {
//         final data = doc.data()!;
//         setState(() {
//           _ageController.text = (data['age'] ?? '').toString();
//           _heightController.text = (data['height'] ?? '').toString();
//           _weightController.text = (data['weight'] ?? '').toString();
//           _allergyController.text = data['allergies'] ?? '';
//           _diseaseController.text = data['diseases'] ?? '';
//           _gender = data['gender'] ?? "Male";
//           _foodType = (data['foodType'] ?? 'Veg').toString().capitalize();
//           _isDiabetic = data['diabetic'] ?? false;
//         });
//       }
//     } catch (e) {
//       ScaffoldMessenger.of(context)
//           .showSnackBar(SnackBar(content: Text("Error loading user data: $e")));
//     } finally {
//       setState(() => _isFetching = false);
//     }
//   }
//
//   Future<void> _submit() async {
//     if (!_formKey.currentState!.validate()) return;
//
//     setState(() => _isLoading = true);
//     try {
//       final user = FirebaseAuth.instance.currentUser;
//       if (user == null) {
//         ScaffoldMessenger.of(context)
//             .showSnackBar(const SnackBar(content: Text("User not logged in")));
//         return;
//       }
//
//       final uid = user.uid;
//       final userData = {
//         "age": int.tryParse(_ageController.text) ?? 0,
//         "height": double.tryParse(_heightController.text) ?? 0.0,
//         "weight": double.tryParse(_weightController.text) ?? 0.0,
//         "gender": _gender,
//         "foodType": _foodType.toLowerCase(),
//         "allergies": _allergyController.text.trim(),
//         "diseases": _diseaseController.text.trim(),
//         "diabetic": _isDiabetic,
//         "timestamp": FieldValue.serverTimestamp(),
//       };
//
//       await FirebaseFirestore.instance.collection('users').doc(uid).set(
//         userData,
//         SetOptions(merge: true),
//       );
//
//       final nutritionData = _generateWeeklyNutrition(userData);
//
//       await FirebaseFirestore.instance
//           .collection('nutrition_trends')
//           .doc(uid)
//           .set(nutritionData, SetOptions(merge: true));
//
//       ScaffoldMessenger.of(context)
//           .showSnackBar(const SnackBar(content: Text("All data saved successfully!")));
//
//       if (mounted) {
//         Navigator.pushReplacement(
//           context,
//           MaterialPageRoute(
//             builder: (context) => WeeklyDietScreen(userData: userData),
//           ),
//         );
//       }
//     } catch (e) {
//       ScaffoldMessenger.of(context)
//           .showSnackBar(SnackBar(content: Text("Error saving data: $e")));
//     } finally {
//       setState(() => _isLoading = false);
//     }
//   }
//
//   Map<String, dynamic> _generateWeeklyNutrition(Map<String, dynamic> userData) {
//     final double weight = (userData['weight'] ?? 60).toDouble();
//     final double height = (userData['height'] ?? 160).toDouble();
//     final int age = (userData['age'] ?? 25).toInt();
//     final String gender = userData['gender'] ?? "Male";
//     final bool diabetic = userData['diabetic'] ?? false;
//
//     double bmr = gender == "Male"
//         ? 10 * weight + 6.25 * height - 5 * age + 5
//         : 10 * weight + 6.25 * height - 5 * age - 161;
//
//     if (diabetic) bmr *= 0.9;
//
//     final rand = Random();
//     List<double> randomize(double base, double percent) {
//       return List.generate(7, (_) {
//         final variation = base * percent * (rand.nextDouble() * 2 - 1);
//         return double.parse((base + variation).toStringAsFixed(1));
//       });
//     }
//
//     return {
//       "calories": randomize(bmr, 0.1),
//       "protein": randomize((bmr * 0.2) / 4, 0.1),
//       "carbs": randomize((bmr * 0.55) / 4, 0.1),
//       "fat": randomize((bmr * 0.25) / 9, 0.1),
//       "lastUpdated": FieldValue.serverTimestamp(),
//     };
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     if (_isFetching) {
//       return const Scaffold(body: Center(child: CircularProgressIndicator()));
//     }
//
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("User Information"),
//         backgroundColor: Colors.green,
//       ),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(18),
//         child: Card(
//           elevation: 4,
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//           child: Padding(
//             padding: const EdgeInsets.all(18),
//             child: Form(
//               key: _formKey,
//               child: Column(
//                 children: [
//                   _buildTextField(_ageController, "Age", "Enter your age", TextInputType.number),
//                   const SizedBox(height: 15),
//                   _buildTextField(_heightController, "Height (cm)", "Enter your height", TextInputType.number),
//                   const SizedBox(height: 15),
//                   _buildTextField(_weightController, "Weight (kg)", "Enter your weight", TextInputType.number),
//                   const SizedBox(height: 15),
//                   DropdownButtonFormField<String>(
//                     value: _gender,
//                     decoration: const InputDecoration(
//                       labelText: 'Gender',
//                       border: OutlineInputBorder(),
//                     ),
//                     items: const [
//                       DropdownMenuItem(value: "Male", child: Text("Male")),
//                       DropdownMenuItem(value: "Female", child: Text("Female")),
//                       DropdownMenuItem(value: "Other", child: Text("Other")),
//                     ],
//                     onChanged: (val) => setState(() => _gender = val!),
//                   ),
//                   const SizedBox(height: 15),
//                   _buildTextField(_allergyController, "Allergies", "Enter any allergies", TextInputType.text),
//                   const SizedBox(height: 15),
//                   _buildTextField(_diseaseController, "Diseases", "Enter known diseases", TextInputType.text),
//                   const SizedBox(height: 15),
//
//                   // ✅ Veg / Non-Veg toggle
//                   // ✅ Veg / Nonveg toggle
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       ChoiceChip(
//                         label: const Text('Veg'),
//                         selected: _foodType == 'Veg',
//                         selectedColor: Colors.green.shade300,
//                         onSelected: (_) => setState(() => _foodType = 'Veg'),
//                       ),
//                       const SizedBox(width: 12),
//                       ChoiceChip(
//                         label: const Text('Nonveg'), // updated text here
//                         selected: _foodType == 'Nonveg', // updated comparison here
//                         selectedColor: Colors.red.shade300,
//                         onSelected: (_) => setState(() => _foodType = 'Nonveg'), // updated assignment
//                       ),
//                     ],
//                   ),
//
//                   const SizedBox(height: 15),
//                   SwitchListTile(
//                     title: const Text('Diabetic'),
//                     value: _isDiabetic,
//                     onChanged: (val) => setState(() => _isDiabetic = val),
//                   ),
//                   const SizedBox(height: 20),
//                   ElevatedButton(
//                     onPressed: _isLoading ? null : _submit,
//                     style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
//                     child: _isLoading
//                         ? const CircularProgressIndicator(color: Colors.white)
//                         : const Text('Save & Continue', style: TextStyle(color: Colors.white)),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildTextField(
//       TextEditingController controller, String label, String hint, TextInputType inputType) {
//     return TextFormField(
//       controller: controller,
//       keyboardType: inputType,
//       decoration: InputDecoration(
//         labelText: label,
//         hintText: hint,
//         border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
//       ),
//     );
//   }
// }
//
// extension StringCap on String {
//   String capitalize() => isEmpty ? this : '${this[0].toUpperCase()}${substring(1)}';
// }

import 'dart:math';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:nutri/screens/weekly_diet_screen.dart';
import 'nutrition_trends_screen.dart';

class UserInfoScreen extends StatefulWidget {
  const UserInfoScreen({super.key});

  @override
  State<UserInfoScreen> createState() => _UserInfoScreenState();
}

class _UserInfoScreenState extends State<UserInfoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _ageController = TextEditingController();
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();
  final _allergyController = TextEditingController();
  final _diseaseController = TextEditingController();

  String _gender = "Male";
  String _foodType = "Veg";
  bool _isDiabetic = false;
  bool _isLoading = false;
  bool _isFetching = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();

      if (doc.exists) {
        final data = doc.data()!;
        setState(() {
          _ageController.text = (data['age'] ?? '').toString();
          _heightController.text = (data['height'] ?? '').toString();
          _weightController.text = (data['weight'] ?? '').toString();
          _allergyController.text = data['allergies'] ?? '';
          _diseaseController.text = data['diseases'] ?? '';
          _gender = data['gender'] ?? "Male";
          _foodType = (data['foodType'] ?? 'Veg').toString().capitalize();
          _isDiabetic = data['diabetic'] ?? false;
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error loading user data: $e")),
      );
    } finally {
      setState(() => _isFetching = false);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("User not logged in")),
        );
        return;
      }

      final uid = user.uid;
      final userData = {
        "age": int.tryParse(_ageController.text) ?? 0,
        "height": double.tryParse(_heightController.text) ?? 0.0,
        "weight": double.tryParse(_weightController.text) ?? 0.0,
        "gender": _gender,
        "foodType": _foodType.toLowerCase(),
        "allergies": _allergyController.text.trim(),
        "diseases": _diseaseController.text.trim(),
        "diabetic": _isDiabetic,
        "timestamp": FieldValue.serverTimestamp(),
      };

      await FirebaseFirestore.instance.collection('users').doc(uid).set(
        userData,
        SetOptions(merge: true),
      );

      final nutritionData = _generateWeeklyNutrition(userData);

      await FirebaseFirestore.instance
          .collection('nutrition_trends')
          .doc(uid)
          .set(nutritionData, SetOptions(merge: true));

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("All data saved successfully!")),
      );

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => WeeklyDietScreen(userData: userData),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Error saving data: $e")));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Map<String, dynamic> _generateWeeklyNutrition(Map<String, dynamic> userData) {
    final double weight = (userData['weight'] ?? 60).toDouble();
    final double height = (userData['height'] ?? 160).toDouble();
    final int age = (userData['age'] ?? 25).toInt();
    final String gender = userData['gender'] ?? "Male";
    final bool diabetic = userData['diabetic'] ?? false;

    double bmr = gender == "Male"
        ? 10 * weight + 6.25 * height - 5 * age + 5
        : 10 * weight + 6.25 * height - 5 * age - 161;

    if (diabetic) bmr *= 0.9;

    final rand = Random();
    List<double> randomize(double base, double percent) {
      return List.generate(7, (_) {
        final variation = base * percent * (rand.nextDouble() * 2 - 1);
        return double.parse((base + variation).toStringAsFixed(1));
      });
    }

    return {
      "calories": randomize(bmr, 0.1),
      "protein": randomize((bmr * 0.2) / 4, 0.1),
      "carbs": randomize((bmr * 0.55) / 4, 0.1),
      "fat": randomize((bmr * 0.25) / 9, 0.1),
      "lastUpdated": FieldValue.serverTimestamp(),
    };
  }

  // ✅ Handle Android back button safely
  Future<bool> _onWillPop() async {
    Navigator.pop(context);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    if (_isFetching) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("User Information"),
          backgroundColor: Colors.green,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Card(
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    _buildTextField(_ageController, "Age", "Enter your age", TextInputType.number),
                    const SizedBox(height: 15),
                    _buildTextField(_heightController, "Height (cm)", "Enter your height", TextInputType.number),
                    const SizedBox(height: 15),
                    _buildTextField(_weightController, "Weight (kg)", "Enter your weight", TextInputType.number),
                    const SizedBox(height: 15),
                    DropdownButtonFormField<String>(
                      value: _gender,
                      decoration: const InputDecoration(
                        labelText: 'Gender',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(value: "Male", child: Text("Male")),
                        DropdownMenuItem(value: "Female", child: Text("Female")),
                        DropdownMenuItem(value: "Other", child: Text("Other")),
                      ],
                      onChanged: (val) => setState(() => _gender = val!),
                    ),
                    const SizedBox(height: 15),
                    _buildTextField(_allergyController, "Allergies", "Enter any allergies", TextInputType.text),
                    const SizedBox(height: 15),
                    _buildTextField(_diseaseController, "Diseases", "Enter known diseases", TextInputType.text),
                    const SizedBox(height: 15),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ChoiceChip(
                          label: const Text('Veg'),
                          selected: _foodType == 'Veg',
                          selectedColor: Colors.green.shade300,
                          onSelected: (_) => setState(() => _foodType = 'Veg'),
                        ),
                        const SizedBox(width: 12),
                        ChoiceChip(
                          label: const Text('Nonveg'),
                          selected: _foodType == 'Nonveg',
                          selectedColor: Colors.red.shade300,
                          onSelected: (_) => setState(() => _foodType = 'Nonveg'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 15),
                    SwitchListTile(
                      title: const Text('Diabetic'),
                      value: _isDiabetic,
                      onChanged: (val) => setState(() => _isDiabetic = val),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: _isLoading ? null : _submit,
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                      child: _isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text('Save & Continue', style: TextStyle(color: Colors.white)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, String hint, TextInputType inputType) {
    return TextFormField(
      controller: controller,
      keyboardType: inputType,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}

extension StringCap on String {
  String capitalize() => isEmpty ? this : '${this[0].toUpperCase()}${substring(1)}';
}

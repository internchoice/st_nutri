// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'package:flutter_dotenv/flutter_dotenv.dart';
// import 'diet_plan_result_screen.dart';
//
// class DietPlanGeneratorScreen extends StatefulWidget {
//   const DietPlanGeneratorScreen({super.key});
//
//   @override
//   State<DietPlanGeneratorScreen> createState() => _DietPlanGeneratorScreenState();
// }
//
// class _DietPlanGeneratorScreenState extends State<DietPlanGeneratorScreen> {
//   String? selectedPlanType;
//   final TextEditingController _preferenceController = TextEditingController();
//   bool isLoading = false;
//
//   final List<String> planTypes = [
//     "Daily",
//     "Weekly",
//     "Weight Loss Focus",
//     "Muscle Gain Focus",
//     "Balanced Nutrition"
//   ];
//
//   // ✅ Ensure dotenv is loaded safely here
//   Future<void> _ensureEnvLoaded() async {
//     if (!dotenv.isInitialized) {
//       try {
//         await dotenv.load(fileName: ".env");
//         print("✅ dotenv loaded inside screen");
//       } catch (e) {
//         print("⚠️ Failed to load .env inside screen: $e");
//       }
//     }
//   }
//
//   Future<void> _generateDietPlan() async {
//     if (selectedPlanType == null || _preferenceController.text.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Please select plan type and enter preference.")),
//       );
//       return;
//     }
//
//     setState(() => isLoading = true);
//
//     try {
//       // 👇 Ensure env is loaded first
//       await _ensureEnvLoaded();
//
//       final apiKey = dotenv.env['OPENROUTER_API_KEY'];
//       if (apiKey == null || apiKey.isEmpty) {
//         throw Exception("API key not found. Please check your .env setup.");
//       }
//
//       print("🚀 Sending request to OpenRouter...");
//
//       final response = await http.post(
//         Uri.parse("https://openrouter.ai/api/v1/chat/completions"),
//         headers: {
//           "Content-Type": "application/json",
//           "Authorization": "Bearer $apiKey",
//         },
//         body: jsonEncode({
//           "model": "gpt-3.5-turbo",
//           "messages": [
//             {
//               "role": "system",
//               "content": "You are a professional nutritionist. Create detailed, balanced diet plans."
//             },
//             {
//               "role": "user",
//               "content":
//               "Generate a ${selectedPlanType!.toLowerCase()} diet plan for a ${_preferenceController.text} person. Include breakfast, lunch, snacks, dinner, portion sizes, and one health tip."
//             }
//           ]
//         }),
//       );
//
//       print("✅ Status Code: ${response.statusCode}");
//       print("🧾 Response Body: ${response.body}");
//
//       if (response.statusCode == 200) {
//         final data = jsonDecode(response.body);
//         final plan = data['choices'][0]['message']['content'];
//
//         if (!mounted) return;
//         Navigator.push(
//           context,
//           MaterialPageRoute(
//             builder: (context) => DietResultScreen(
//               planType: selectedPlanType!,
//               preference: _preferenceController.text,
//               generatedPlan: plan,
//             ),
//           ),
//         );
//       } else {
//         final error = jsonDecode(response.body);
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text("Failed: ${error['error']['message']}")),
//         );
//       }
//     } catch (e) {
//       print("❌ Error: $e");
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("Error: $e")),
//       );
//     } finally {
//       setState(() => isLoading = false);
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("AI Diet Plan Generator"),
//         centerTitle: true,
//         backgroundColor: Colors.green.shade600,
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(20),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.stretch,
//           children: [
//             const SizedBox(height: 20),
//             DropdownButtonFormField<String>(
//               decoration: const InputDecoration(
//                 labelText: "Select Plan Type",
//                 border: OutlineInputBorder(),
//               ),
//               value: selectedPlanType,
//               items: planTypes.map((plan) {
//                 return DropdownMenuItem(
//                   value: plan,
//                   child: Text(plan),
//                 );
//               }).toList(),
//               onChanged: (value) => setState(() => selectedPlanType = value),
//             ),
//             const SizedBox(height: 20),
//             TextField(
//               controller: _preferenceController,
//               decoration: const InputDecoration(
//                 labelText: "Enter Food Preference (e.g. Veg, Non-Veg, Vegan)",
//                 border: OutlineInputBorder(),
//               ),
//             ),
//             const SizedBox(height: 30),
//             ElevatedButton.icon(
//               onPressed: isLoading ? null : _generateDietPlan,
//               icon: const Icon(Icons.auto_awesome),
//               label: Text(isLoading ? "Generating..." : "Generate Diet Plan"),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'package:flutter_dotenv/flutter_dotenv.dart';
// import 'diet_plan_result_screen.dart';
//
// class DietPlanGeneratorScreen extends StatefulWidget {
//   const DietPlanGeneratorScreen({super.key});
//
//   @override
//   State<DietPlanGeneratorScreen> createState() => _DietPlanGeneratorScreenState();
// }
//
// class _DietPlanGeneratorScreenState extends State<DietPlanGeneratorScreen> {
//   String? selectedPlanType;
//   final TextEditingController _preferenceController = TextEditingController();
//   bool isLoading = false;
//
//   final List<String> planTypes = [
//     "Daily",
//     "Weekly",
//     "Weight Loss Focus",
//     "Muscle Gain Focus",
//     "Balanced Nutrition"
//   ];
//
//   // ✅ Ensure dotenv is loaded safely
//   Future<void> _ensureEnvLoaded() async {
//     if (!dotenv.isInitialized) {
//       try {
//         await dotenv.load(fileName: ".env");
//         print("✅ dotenv loaded inside screen");
//       } catch (e) {
//         print("⚠️ Failed to load .env inside screen: $e");
//       }
//     }
//   }
//
//   Future<void> _generateDietPlan() async {
//     if (selectedPlanType == null || _preferenceController.text.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Please select plan type and enter preference.")),
//       );
//       return;
//     }
//
//     setState(() => isLoading = true);
//
//     try {
//       await _ensureEnvLoaded();
//       final apiKey = dotenv.env['OPENROUTER_API_KEY'];
//       if (apiKey == null || apiKey.isEmpty) {
//         throw Exception("API key not found. Please check your .env setup.");
//       }
//
//       print("🚀 Sending request to OpenRouter...");
//
//       final response = await http.post(
//         Uri.parse("https://openrouter.ai/api/v1/chat/completions"),
//         headers: {
//           "Content-Type": "application/json",
//           "Authorization": "Bearer $apiKey",
//         },
//         body: jsonEncode({
//           "model": "gpt-3.5-turbo",
//           "messages": [
//             {
//               "role": "system",
//               "content": "You are a professional nutritionist. Create detailed, balanced diet plans."
//             },
//             {
//               "role": "user",
//               "content":
//               "Generate a ${selectedPlanType!.toLowerCase()} diet plan for a ${_preferenceController.text} person. Include breakfast, lunch, snacks, dinner, portion sizes, and one health tip."
//             }
//           ]
//         }),
//       );
//
//       print("✅ Status Code: ${response.statusCode}");
//       print("🧾 Response Body: ${response.body}");
//
//       if (response.statusCode == 200) {
//         final data = jsonDecode(response.body);
//         final plan = data['choices'][0]['message']['content'];
//
//         if (!mounted) return;
//         Navigator.push(
//           context,
//           MaterialPageRoute(
//             builder: (context) => DietResultScreen(
//               planType: selectedPlanType!,
//               preference: _preferenceController.text,
//               generatedPlan: plan,
//             ),
//           ),
//         );
//       } else {
//         final error = jsonDecode(response.body);
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text("Failed: ${error['error']['message']}")),
//         );
//       }
//     } catch (e) {
//       print("❌ Error: $e");
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("Error: $e")),
//       );
//     } finally {
//       setState(() => isLoading = false);
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("AI Diet Plan Generator"),
//         centerTitle: true,
//         backgroundColor: Colors.green.shade600,
//       ),
//       body: Container(
//         decoration: const BoxDecoration(
//           gradient: LinearGradient(
//             colors: [Color(0xFFA8E063), Color(0xFF56AB2F)],
//             begin: Alignment.topLeft,
//             end: Alignment.bottomRight,
//           ),
//         ),
//         child: Padding(
//           padding: const EdgeInsets.all(20),
//           child: SingleChildScrollView(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.stretch,
//               children: [
//                 const SizedBox(height: 20),
//                 const Text(
//                   "Generate Personalized AI Diet Plan",
//                   style: TextStyle(
//                     fontSize: 20,
//                     fontWeight: FontWeight.bold,
//                     color: Colors.white,
//                   ),
//                   textAlign: TextAlign.center,
//                 ),
//                 const SizedBox(height: 30),
//
//                 // Plan Type Dropdown
//                 Container(
//                   decoration: BoxDecoration(
//                     color: Colors.white.withOpacity(0.9),
//                     borderRadius: BorderRadius.circular(16),
//                   ),
//                   child: DropdownButtonFormField<String>(
//                     decoration: const InputDecoration(
//                       labelText: "Select Plan Type",
//                       border: OutlineInputBorder(borderSide: BorderSide.none),
//                       contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//                     ),
//                     dropdownColor: Colors.white,
//                     borderRadius: BorderRadius.circular(16),
//                     value: selectedPlanType,
//                     items: planTypes.map((plan) {
//                       return DropdownMenuItem(
//                         value: plan,
//                         child: Text(plan),
//                       );
//                     }).toList(),
//                     onChanged: (value) => setState(() => selectedPlanType = value),
//                   ),
//                 ),
//                 const SizedBox(height: 20),
//
//                 // Preference TextField
//                 Container(
//                   decoration: BoxDecoration(
//                     color: Colors.white.withOpacity(0.9),
//                     borderRadius: BorderRadius.circular(16),
//                   ),
//                   child: TextField(
//                     controller: _preferenceController,
//                     decoration: const InputDecoration(
//                       labelText: "Enter Food Preference (e.g. Veg, Non-Veg, Vegan)",
//                       border: OutlineInputBorder(borderSide: BorderSide.none),
//                       contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 30),
//
//                 // Generate Button
//                 ElevatedButton.icon(
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.green.shade700,
//                     padding: const EdgeInsets.symmetric(vertical: 14),
//                     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
//                   ),
//                   onPressed: isLoading ? null : _generateDietPlan,
//                   icon: const Icon(Icons.auto_awesome),
//                   label: Text(isLoading ? "Generating..." : "Generate Diet Plan"),
//                 ),
//
//                 const SizedBox(height: 30),
//
//                 if (isLoading)
//                   const Center(
//                     child: Column(
//                       children: [
//                         CircularProgressIndicator(color: Colors.white),
//                         SizedBox(height: 10),
//                         Text(
//                           "Generating your personalized plan...",
//                           style: TextStyle(color: Colors.white70),
//                         ),
//                       ],
//                     ),
//                   ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'package:flutter_dotenv/flutter_dotenv.dart';
// import 'package:salomon_bottom_bar/salomon_bottom_bar.dart';
// import 'diet_plan_result_screen.dart';
// import 'home_screen.dart'; // 👈 Update with your actual HomePage import
//
// class DietPlanGeneratorScreen extends StatefulWidget {
//   const DietPlanGeneratorScreen({super.key});
//
//   @override
//   State<DietPlanGeneratorScreen> createState() => _DietPlanGeneratorScreenState();
// }
//
// class _DietPlanGeneratorScreenState extends State<DietPlanGeneratorScreen> {
//   String? selectedPlanType;
//   final TextEditingController _preferenceController = TextEditingController();
//   bool isLoading = false;
//   int _currentIndex = 1;
//
//   final List<String> planTypes = [
//     "Daily",
//     "Weekly",
//     "Weight Loss Focus",
//     "Muscle Gain Focus",
//     "Balanced Nutrition"
//   ];
//
//   Future<void> _ensureEnvLoaded() async {
//     if (!dotenv.isInitialized) {
//       try {
//         await dotenv.load(fileName: ".env");
//         print("✅ dotenv loaded inside screen");
//       } catch (e) {
//         print("⚠️ Failed to load .env inside screen: $e");
//       }
//     }
//   }
//
//   Future<void> _generateDietPlan() async {
//     if (selectedPlanType == null || _preferenceController.text.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Please select plan type and enter preference.")),
//       );
//       return;
//     }
//
//     setState(() => isLoading = true);
//
//     try {
//       await _ensureEnvLoaded();
//       final apiKey = dotenv.env['OPENROUTER_API_KEY'];
//       if (apiKey == null || apiKey.isEmpty) {
//         throw Exception("API key not found. Please check your .env setup.");
//       }
//
//       print("🚀 Sending request to OpenRouter...");
//
//       final response = await http.post(
//         Uri.parse("https://openrouter.ai/api/v1/chat/completions"),
//         headers: {
//           "Content-Type": "application/json",
//           "Authorization": "Bearer $apiKey",
//         },
//         body: jsonEncode({
//           "model": "gpt-3.5-turbo",
//           "messages": [
//             {
//               "role": "system",
//               "content": "You are a professional nutritionist. Create detailed, balanced diet plans."
//             },
//             {
//               "role": "user",
//               "content":
//               "Generate a ${selectedPlanType!.toLowerCase()} diet plan for a ${_preferenceController.text} person. Include breakfast, lunch, snacks, dinner, portion sizes, and one health tip."
//             }
//           ]
//         }),
//       );
//
//       print("✅ Status Code: ${response.statusCode}");
//       print("🧾 Response Body: ${response.body}");
//
//       if (response.statusCode == 200) {
//         final data = jsonDecode(response.body);
//         final plan = data['choices'][0]['message']['content'];
//
//         if (!mounted) return;
//         Navigator.push(
//           context,
//           MaterialPageRoute(
//             builder: (context) => DietResultScreen(
//               planType: selectedPlanType!,
//               preference: _preferenceController.text,
//               generatedPlan: plan,
//             ),
//           ),
//         );
//       } else {
//         final error = jsonDecode(response.body);
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text("Failed: ${error['error']['message']}")),
//         );
//       }
//     } catch (e) {
//       print("❌ Error: $e");
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("Error: $e")),
//       );
//     } finally {
//       setState(() => isLoading = false);
//     }
//   }
//
//   // 👇 Prevent closing app when pressing back
//   Future<bool> _onWillPop() async {
//     Navigator.pushReplacement(
//       context,
//       MaterialPageRoute(builder: (context) => const HomeScreen()),
//     );
//     return false;
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return WillPopScope(
//       onWillPop: _onWillPop,
//       child: Scaffold(
//         appBar: AppBar(
//           title: const Text("AI Diet Plan Generator"),
//           centerTitle: true,
//           backgroundColor: Colors.green.shade600,
//         ),
//         body: Container(
//           decoration: const BoxDecoration(
//             gradient: LinearGradient(
//               colors: [Color(0xFFA8E063), Color(0xFF56AB2F)],
//               begin: Alignment.topLeft,
//               end: Alignment.bottomRight,
//             ),
//           ),
//           child: Padding(
//             padding: const EdgeInsets.all(20),
//             child: SingleChildScrollView(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.stretch,
//                 children: [
//                   const SizedBox(height: 20),
//                   const Text(
//                     "Generate Personalized AI Diet Plan",
//                     style: TextStyle(
//                       fontSize: 20,
//                       fontWeight: FontWeight.bold,
//                       color: Colors.white,
//                     ),
//                     textAlign: TextAlign.center,
//                   ),
//                   const SizedBox(height: 30),
//
//                   // Plan Type Dropdown
//                   Container(
//                     decoration: BoxDecoration(
//                       color: Colors.white.withOpacity(0.9),
//                       borderRadius: BorderRadius.circular(16),
//                     ),
//                     child: DropdownButtonFormField<String>(
//                       decoration: const InputDecoration(
//                         labelText: "Select Plan Type",
//                         border: OutlineInputBorder(borderSide: BorderSide.none),
//                         contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//                       ),
//                       dropdownColor: Colors.white,
//                       borderRadius: BorderRadius.circular(16),
//                       value: selectedPlanType,
//                       items: planTypes.map((plan) {
//                         return DropdownMenuItem(
//                           value: plan,
//                           child: Text(plan),
//                         );
//                       }).toList(),
//                       onChanged: (value) => setState(() => selectedPlanType = value),
//                     ),
//                   ),
//                   const SizedBox(height: 20),
//
//                   // Preference TextField
//                   Container(
//                     decoration: BoxDecoration(
//                       color: Colors.white.withOpacity(0.9),
//                       borderRadius: BorderRadius.circular(16),
//                     ),
//                     child: TextField(
//                       controller: _preferenceController,
//                       decoration: const InputDecoration(
//                         labelText: "Enter Food Preference (e.g. Veg, Non-Veg, Vegan)",
//                         border: OutlineInputBorder(borderSide: BorderSide.none),
//                         contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 30),
//
//                   // Generate Button
//                   ElevatedButton.icon(
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Colors.green.shade700,
//                       padding: const EdgeInsets.symmetric(vertical: 14),
//                       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
//                     ),
//                     onPressed: isLoading ? null : _generateDietPlan,
//                     icon: const Icon(Icons.auto_awesome),
//                     label: Text(isLoading ? "Generating..." : "Generate Diet Plan"),
//                   ),
//
//                   const SizedBox(height: 30),
//
//                   if (isLoading)
//                     const Center(
//                       child: Column(
//                         children: [
//                           CircularProgressIndicator(color: Colors.white),
//                           SizedBox(height: 10),
//                           Text(
//                             "Generating your personalized plan...",
//                             style: TextStyle(color: Colors.white70),
//                           ),
//                         ],
//                       ),
//                     ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//
//         // ✅ Bottom Navigation Bar
//         bottomNavigationBar: SalomonBottomBar(
//           currentIndex: _currentIndex,
//           onTap: (index) {
//             setState(() => _currentIndex = index);
//             if (index == 0) {
//               Navigator.pushReplacement(
//                 context,
//                 MaterialPageRoute(builder: (context) => const HomeScreen()),
//               );
//             } else if (index == 1) {
//               // Stay on current screen
//             }
//           },
//           items: [
//             SalomonBottomBarItem(
//               icon: const Icon(Icons.home),
//               title: const Text("Home"),
//               selectedColor: Colors.green,
//             ),
//             SalomonBottomBarItem(
//               icon: const Icon(Icons.restaurant_menu),
//               title: const Text("Generate"),
//               selectedColor: Colors.green,
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:salomon_bottom_bar/salomon_bottom_bar.dart';
import 'diet_plan_result_screen.dart';
import 'home_screen.dart';

class DietPlanGeneratorScreen extends StatefulWidget {
  const DietPlanGeneratorScreen({super.key});

  @override
  State<DietPlanGeneratorScreen> createState() => _DietPlanGeneratorScreenState();
}

class _DietPlanGeneratorScreenState extends State<DietPlanGeneratorScreen> {
  String? selectedPlanType;
  final TextEditingController _preferenceController = TextEditingController();
  bool isLoading = false;
  int _currentIndex = 1;

  final List<String> planTypes = [
    "Daily",
    "Weekly",
    "Weight Loss Focus",
    "Muscle Gain Focus",
    "Balanced Nutrition"
  ];

  Future<void> _ensureEnvLoaded() async {
    if (!dotenv.isInitialized) {
      try {
        await dotenv.load(fileName: ".env");
        print("✅ dotenv loaded inside screen");
      } catch (e) {
        print("⚠️ Failed to load .env inside screen: $e");
      }
    }
  }

  Future<void> _generateDietPlan() async {
    if (selectedPlanType == null || _preferenceController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select plan type and enter preference.")),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      await _ensureEnvLoaded();
      final apiKey = dotenv.env['OPENROUTER_API_KEY'];
      if (apiKey == null || apiKey.isEmpty) {
        throw Exception("API key not found. Please check your .env setup.");
      }

      print("🚀 Sending request to OpenRouter...");

      final response = await http.post(
        Uri.parse("https://openrouter.ai/api/v1/chat/completions"),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $apiKey",
        },
        body: jsonEncode({
          "model": "gpt-3.5-turbo",
          "messages": [
            {
              "role": "system",
              "content": "You are a professional nutritionist. Create detailed, balanced diet plans."
            },
            {
              "role": "user",
              "content":
              "Generate a ${selectedPlanType!.toLowerCase()} diet plan for a ${_preferenceController.text} person. Include breakfast, lunch, snacks, dinner, portion sizes, and one health tip."
            }
          ]
        }),
      );

      print("✅ Status Code: ${response.statusCode}");
      print("🧾 Response Body: ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final plan = data['choices'][0]['message']['content'];

        if (!mounted) return;
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DietResultScreen(
              planType: selectedPlanType!,
              preference: _preferenceController.text,
              generatedPlan: plan,
            ),
          ),
        );
      } else {
        final error = jsonDecode(response.body);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed: ${error['error']['message']}")),
        );
      }
    } catch (e) {
      print("❌ Error: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  // ✅ Proper back behavior (prevents closing app)
  Future<bool> _onWillPop() async {
    Navigator.pop(context); // go back to previous page
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("AI Diet Plan Generator"),
          centerTitle: true,
          backgroundColor: Colors.green.shade600,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context), // ✅ back button works
          ),
        ),
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFA8E063), Color(0xFF56AB2F)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 20),
                  const Text(
                    "Generate Personalized AI Diet Plan",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 30),

                  // Plan Type Dropdown
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: DropdownButtonFormField<String>(
                      decoration: const InputDecoration(
                        labelText: "Select Plan Type",
                        border: OutlineInputBorder(borderSide: BorderSide.none),
                        contentPadding:
                        EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                      dropdownColor: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      value: selectedPlanType,
                      items: planTypes.map((plan) {
                        return DropdownMenuItem(
                          value: plan,
                          child: Text(plan),
                        );
                      }).toList(),
                      onChanged: (value) => setState(() => selectedPlanType = value),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Preference TextField
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: TextField(
                      controller: _preferenceController,
                      decoration: const InputDecoration(
                        labelText:
                        "Enter Food Preference (e.g. Veg, Non-Veg, Vegan)",
                        border: OutlineInputBorder(borderSide: BorderSide.none),
                        contentPadding:
                        EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),

                  // Generate Button
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green.shade700,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: isLoading ? null : _generateDietPlan,
                    icon: const Icon(Icons.auto_awesome),
                    label: Text(
                        isLoading ? "Generating..." : "Generate Diet Plan"),
                  ),

                  const SizedBox(height: 30),

                  if (isLoading)
                    const Center(
                      child: Column(
                        children: [
                          CircularProgressIndicator(color: Colors.white),
                          SizedBox(height: 10),
                          Text(
                            "Generating your personalized plan...",
                            style: TextStyle(color: Colors.white70),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),

        // ✅ Bottom Navigation Bar
        bottomNavigationBar: SalomonBottomBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() => _currentIndex = index);
            if (index == 0) {
              Navigator.popUntil(context, (route) => route.isFirst); // go home
            }
          },
          items: [
            SalomonBottomBarItem(
              icon: const Icon(Icons.home),
              title: const Text("Home"),
              selectedColor: Colors.green,
            ),
            SalomonBottomBarItem(
              icon: const Icon(Icons.restaurant_menu),
              title: const Text("Generate"),
              selectedColor: Colors.green,
            ),
          ],
        ),
      ),
    );
  }
}

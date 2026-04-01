// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:salomon_bottom_bar/salomon_bottom_bar.dart';
// import 'user_info_screen.dart';
//
// class WeeklyDietScreen extends StatefulWidget {
//   final Map<String, dynamic>? userData;
//
//   const WeeklyDietScreen({super.key, this.userData});
//
//   @override
//   State<WeeklyDietScreen> createState() => _WeeklyDietScreenState();
// }
//
// class _WeeklyDietScreenState extends State<WeeklyDietScreen> {
//   bool isLoading = true;
//   List<Map<String, dynamic>> weeklyPlan = [];
//   String? foodType;
//   String? description;
//   int _currentIndex = 0;
//
//   @override
//   void initState() {
//     super.initState();
//     fetchUserAndDiet();
//   }
//
//   Future<void> fetchUserAndDiet() async {
//     try {
//       final user = FirebaseAuth.instance.currentUser;
//       if (user == null) return;
//
//       final userDoc =
//       await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
//
//       if (!userDoc.exists) {
//         if (!mounted) return;
//         setState(() {
//           isLoading = false;
//         });
//         return;
//       }
//
//       final userData = userDoc.data() ?? {};
//       foodType = (userData['foodType']?.toString().toLowerCase() ?? 'veg').replaceAll(' ', '-');
//       print("User food type: $foodType");
//
//       await fetchDietPlan(foodType!);
//     } catch (e) {
//       print("❌ Error fetching user or diet: $e");
//     } finally {
//       if (!mounted) return;
//       setState(() {
//         isLoading = false;
//       });
//     }
//   }
//
//   Future<void> fetchDietPlan(String foodType) async {
//     try {
//       final doc = await FirebaseFirestore.instance
//           .collection('dietPlans')
//           .doc(foodType)
//           .collection('week1')
//           .doc('plan')
//           .get();
//
//       if (!doc.exists) {
//         print("⚠️ No diet plan document found for $foodType");
//         return;
//       }
//
//       final data = doc.data();
//       description = data?['description'];
//
//       final planMap = data?['plan'] as Map<String, dynamic>?;
//
//       if (planMap != null) {
//         final List<Map<String, dynamic>> tempPlan = [];
//
//         planMap.forEach((day, value) {
//           final mealData = value as Map<String, dynamic>;
//           tempPlan.add({
//             'day': day,
//             'breakfast': mealData['breakfast'] ?? '',
//             'lunch': mealData['lunch'] ?? '',
//             'dinner': mealData['dinner'] ?? '',
//             'nutrition': mealData['nutrition'] ?? {},
//           });
//         });
//
//         // Sort days in correct order
//         final dayOrder = [
//           'Monday',
//           'Tuesday',
//           'Wednesday',
//           'Thursday',
//           'Friday',
//           'Saturday',
//           'Sunday'
//         ];
//         tempPlan.sort((a, b) => dayOrder.indexOf(a['day']) - dayOrder.indexOf(b['day']));
//
//         if (!mounted) return;
//         setState(() {
//           weeklyPlan = tempPlan;
//         });
//       }
//     } catch (e) {
//       print("❌ Error loading plan: $e");
//     }
//   }
//
//   void _onTabSelected(int index) {
//     setState(() => _currentIndex = index);
//     if (index == 1) {
//       Navigator.push(
//         context,
//         MaterialPageRoute(builder: (_) => const UserInfoScreen()),
//       );
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     if (isLoading) {
//       return const Scaffold(body: Center(child: CircularProgressIndicator()));
//     }
//
//     if (weeklyPlan.isEmpty) {
//       return Scaffold(
//         appBar: AppBar(title: const Text("Weekly Diet Plan")),
//         body: const Center(
//           child: Text("No diet plan found. Please update your profile."),
//         ),
//       );
//     }
//
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Weekly Diet Plan"),
//         backgroundColor: Colors.green,
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: ListView.builder(
//           itemCount: weeklyPlan.length,
//           itemBuilder: (context, index) {
//             final meal = weeklyPlan[index];
//             return Card(
//               margin: const EdgeInsets.symmetric(vertical: 8),
//               elevation: 3,
//               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//               child: Padding(
//                 padding: const EdgeInsets.all(12.0),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       meal['day'] ?? '',
//                       style: const TextStyle(
//                         fontWeight: FontWeight.bold,
//                         fontSize: 18,
//                         color: Colors.green,
//                       ),
//                     ),
//                     const SizedBox(height: 8),
//                     Text("Breakfast: ${meal['breakfast']}"),
//                     Text("Lunch: ${meal['lunch']}"),
//                     Text("Dinner: ${meal['dinner']}"),
//                     if (meal['nutrition'] != null && meal['nutrition'] is Map)
//                       Padding(
//                         padding: const EdgeInsets.only(top: 8.0),
//                         child: Text(
//                           "Calories: ${meal['nutrition']['calories'] ?? '-'}, "
//                               "Carbs: ${meal['nutrition']['carbs'] ?? '-'}, "
//                               "Protein: ${meal['nutrition']['protein'] ?? '-'}, "
//                               "Fat: ${meal['nutrition']['fat'] ?? '-'}",
//                           style: const TextStyle(color: Colors.grey),
//                         ),
//                       ),
//                   ],
//                 ),
//               ),
//             );
//           },
//         ),
//       ),
//     );
//   }
// }

// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:nutri/screens/home_screen.dart';
// import 'nutrition_trends_screen.dart';
// import 'diet_plan_generator_screen.dart';
// import 'user_info_screen.dart';
//
// class WeeklyDietScreen extends StatefulWidget {
//   final Map<String, dynamic>? userData;
//
//   const WeeklyDietScreen({super.key, this.userData});
//
//   @override
//   State<WeeklyDietScreen> createState() => _WeeklyDietScreenState();
// }
//
// class _WeeklyDietScreenState extends State<WeeklyDietScreen> {
//   bool isLoading = true;
//   List<Map<String, dynamic>> weeklyPlan = [];
//   String? foodType;
//   String? description;
//
//   @override
//   void initState() {
//     super.initState();
//     fetchUserAndDiet();
//   }
//
//   Future<void> fetchUserAndDiet() async {
//     try {
//       final user = FirebaseAuth.instance.currentUser;
//       if (user == null) return;
//
//       final userDoc =
//       await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
//
//       if (!userDoc.exists) {
//         if (!mounted) return;
//         setState(() {
//           isLoading = false;
//         });
//         return;
//       }
//
//       final userData = userDoc.data() ?? {};
//       foodType = (userData['foodType']?.toString().toLowerCase() ?? 'veg')
//           .replaceAll(' ', '-');
//       await fetchDietPlan(foodType!);
//     } catch (e) {
//       print("❌ Error fetching user or diet: $e");
//     } finally {
//       if (!mounted) return;
//       setState(() {
//         isLoading = false;
//       });
//     }
//   }
//
//   Future<void> fetchDietPlan(String foodType) async {
//     try {
//       final doc = await FirebaseFirestore.instance
//           .collection('dietPlans')
//           .doc(foodType)
//           .collection('week1')
//           .doc('plan')
//           .get();
//
//       if (!doc.exists) {
//         print("⚠️ No diet plan document found for $foodType");
//         return;
//       }
//
//       final data = doc.data();
//       description = data?['description'];
//
//       final planMap = data?['plan'] as Map<String, dynamic>?;
//
//       if (planMap != null) {
//         final List<Map<String, dynamic>> tempPlan = [];
//
//         planMap.forEach((day, value) {
//           final mealData = value as Map<String, dynamic>;
//           tempPlan.add({
//             'day': day,
//             'breakfast': mealData['breakfast'] ?? '',
//             'lunch': mealData['lunch'] ?? '',
//             'dinner': mealData['dinner'] ?? '',
//             'nutrition': mealData['nutrition'] ?? {},
//           });
//         });
//
//         final dayOrder = [
//           'Monday',
//           'Tuesday',
//           'Wednesday',
//           'Thursday',
//           'Friday',
//           'Saturday',
//           'Sunday'
//         ];
//         tempPlan.sort((a, b) => dayOrder.indexOf(a['day']) - dayOrder.indexOf(b['day']));
//
//         if (!mounted) return;
//         setState(() {
//           weeklyPlan = tempPlan;
//         });
//       }
//     } catch (e) {
//       print("❌ Error loading plan: $e");
//     }
//   }
//
//   void _handleBack() {
//     if (Navigator.of(context).canPop()) {
//       Navigator.of(context).pop();
//     } else {
//       Navigator.pushReplacement(
//         context,
//         MaterialPageRoute(builder: (_) => const HomeScreen()),
//       );
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return WillPopScope(
//       onWillPop: () async {
//         _handleBack();
//         return false; // prevent app from closing
//       },
//       child: Scaffold(
//         appBar: AppBar(
//           title: const Text("Weekly Diet Plan"),
//           backgroundColor: Colors.green,
//           leading: IconButton(
//             icon: const Icon(Icons.arrow_back),
//             onPressed: _handleBack,
//           ),
//         ),
//
//         body: isLoading
//             ? const Center(child: CircularProgressIndicator())
//             : weeklyPlan.isEmpty
//             ? const Center(
//           child: Text("No diet plan found. Please update your profile."),
//         )
//             : Padding(
//           padding: const EdgeInsets.all(16.0),
//           child: ListView.builder(
//             itemCount: weeklyPlan.length,
//             itemBuilder: (context, index) {
//               final meal = weeklyPlan[index];
//               return Card(
//                 margin: const EdgeInsets.symmetric(vertical: 8),
//                 elevation: 3,
//                 shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(10)),
//                 child: Padding(
//                   padding: const EdgeInsets.all(12.0),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         meal['day'] ?? '',
//                         style: const TextStyle(
//                           fontWeight: FontWeight.bold,
//                           fontSize: 18,
//                           color: Colors.green,
//                         ),
//                       ),
//                       const SizedBox(height: 8),
//                       Text("Breakfast: ${meal['breakfast']}"),
//                       Text("Lunch: ${meal['lunch']}"),
//                       Text("Dinner: ${meal['dinner']}"),
//                       if (meal['nutrition'] != null &&
//                           meal['nutrition'] is Map)
//                         Padding(
//                           padding: const EdgeInsets.only(top: 8.0),
//                           child: Text(
//                             "Calories: ${meal['nutrition']['calories'] ?? '-'}, "
//                                 "Carbs: ${meal['nutrition']['carbs'] ?? '-'}, "
//                                 "Protein: ${meal['nutrition']['protein'] ?? '-'}, "
//                                 "Fat: ${meal['nutrition']['fat'] ?? '-'}",
//                             style:
//                             const TextStyle(color: Colors.grey),
//                           ),
//                         ),
//                     ],
//                   ),
//                 ),
//               );
//             },
//           ),
//         ),
//
//         floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
//         floatingActionButton: Padding(
//           padding: const EdgeInsets.symmetric(horizontal: 20.0),
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Expanded(
//                 child: ElevatedButton.icon(
//                   icon: const Icon(Icons.show_chart),
//                   label: const Text("View Graph Trends"),
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.teal.shade600,
//                     padding: const EdgeInsets.symmetric(vertical: 14),
//                     shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(12)),
//                   ),
//                   onPressed: () {
//                     Navigator.push(
//                       context,
//                       MaterialPageRoute(
//                         builder: (context) =>
//                             NutritionTrendsScreen(userData: widget.userData ?? {}),
//                       ),
//                     );
//                   },
//                 ),
//               ),
//               const SizedBox(width: 10),
//               Expanded(
//                 child: ElevatedButton.icon(
//                   icon: const Icon(Icons.auto_awesome),
//                   label: const Text("Generate AI Plan"),
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.orange.shade700,
//                     padding: const EdgeInsets.symmetric(vertical: 14),
//                     shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(12)),
//                   ),
//                   onPressed: () {
//                     Navigator.push(
//                       context,
//                       MaterialPageRoute(
//                           builder: (_) => const DietPlanGeneratorScreen()),
//                     );
//                   },
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }


import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:nutri/screens/home_screen.dart';
import 'nutrition_trends_screen.dart';
import 'diet_plan_generator_screen.dart';
import 'user_info_screen.dart';

class WeeklyDietScreen extends StatefulWidget {
  final Map<String, dynamic>? userData;

  const WeeklyDietScreen({super.key, this.userData});

  @override
  State<WeeklyDietScreen> createState() => _WeeklyDietScreenState();
}

class _WeeklyDietScreenState extends State<WeeklyDietScreen> {
  bool isLoading = true;
  bool noUserData = false;
  List<Map<String, dynamic>> weeklyPlan = [];
  String? foodType;
  String? description;

  @override
  void initState() {
    super.initState();
    fetchUserAndDiet();
  }

  /// ✅ Fetch user profile and diet plan
  Future<void> fetchUserAndDiet() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      final userDoc =
      await FirebaseFirestore.instance.collection('users').doc(user.uid).get();

      if (!userDoc.exists || userDoc.data() == null) {
        setState(() {
          isLoading = false;
          noUserData = true;
        });
        return;
      }

      final userData = userDoc.data()!;
      final hasValidInfo = userData.containsKey('age') &&
          userData.containsKey('weight') &&
          userData.containsKey('height') &&
          userData['age'] != null &&
          userData['weight'] != null &&
          userData['height'] != null &&
          userData['age'] != 0;

      if (!hasValidInfo) {
        setState(() {
          isLoading = false;
          noUserData = true;
        });
        return;
      }

      foodType = (userData['foodType']?.toString().toLowerCase() ?? 'veg')
          .replaceAll(' ', '-');

      await fetchDietPlan(foodType!);
    } catch (e) {
      print("❌ Error fetching user or diet: $e");
      if (!mounted) return;
      setState(() => noUserData = true);
    } finally {
      if (!mounted) return;
      setState(() => isLoading = false);
    }
  }

  /// ✅ Fetch diet plan from Firestore
  Future<void> fetchDietPlan(String foodType) async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('dietPlans')
          .doc(foodType)
          .collection('week1')
          .doc('plan')
          .get();

      if (!doc.exists) {
        print("⚠️ No diet plan found for $foodType");
        return;
      }

      final data = doc.data();
      description = data?['description'];
      final planMap = data?['plan'] as Map<String, dynamic>?;

      if (planMap != null) {
        final List<Map<String, dynamic>> tempPlan = [];

        planMap.forEach((day, value) {
          final mealData = value as Map<String, dynamic>;
          tempPlan.add({
            'day': day,
            'breakfast': mealData['breakfast'] ?? '',
            'lunch': mealData['lunch'] ?? '',
            'dinner': mealData['dinner'] ?? '',
            'nutrition': mealData['nutrition'] ?? {},
          });
        });

        const dayOrder = [
          'Monday',
          'Tuesday',
          'Wednesday',
          'Thursday',
          'Friday',
          'Saturday',
          'Sunday'
        ];

        tempPlan.sort((a, b) => dayOrder.indexOf(a['day']) - dayOrder.indexOf(b['day']));

        if (!mounted) return;
        setState(() {
          weeklyPlan = tempPlan;
        });
      }
    } catch (e) {
      print("❌ Error loading plan: $e");
    }
  }

  /// ✅ Handle device or appbar back press
  void _handleBack() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        _handleBack();
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Weekly Diet Plan"),
          backgroundColor: Colors.green,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: _handleBack,
          ),
        ),
        body: isLoading
            ? const Center(child: CircularProgressIndicator())
            : noUserData
            ? _buildNoUserDataView(context)
            : weeklyPlan.isEmpty
            ? const Center(
          child: Text(
            "No diet plan found. Please update your profile.",
            textAlign: TextAlign.center,
          ),
        )
            : _buildDietPlanList(),

        /// ✅ Floating buttons (only show if user data exists)
        floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
        floatingActionButton: !noUserData
            ? Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.show_chart),
                  label: const Text("View Graph Trends"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal.shade600,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () {
                    try {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => NutritionTrendsScreen(
                            userData: widget.userData ?? {},
                          ),
                        ),
                      );
                    } catch (e) {
                      print("❌ Error navigating to trends: $e");
                    }
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.auto_awesome),
                  label: const Text("Generate AI Plan"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange.shade700,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () {
                    try {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const DietPlanGeneratorScreen()),
                      );
                    } catch (e) {
                      print("❌ Error navigating to AI Plan: $e");
                    }
                  },
                ),
              ),
            ],
          ),
        )
            : null,
      ),
    );
  }

  /// ✅ If no user data exists
  Widget _buildNoUserDataView(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 80),
            const SizedBox(height: 20),
            const Text(
              "No user data found for this account.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text(
              "Please fill in your profile to generate a weekly diet plan.",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 25),
            ElevatedButton.icon(
              icon: const Icon(Icons.person_add),
              label: const Text("Add Profile"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                padding:
                const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const UserInfoScreen()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  /// ✅ Weekly diet UI builder
  Widget _buildDietPlanList() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: ListView.builder(
        itemCount: weeklyPlan.length,
        itemBuilder: (context, index) {
          final meal = weeklyPlan[index];
          return Card(
            margin: const EdgeInsets.symmetric(vertical: 8),
            elevation: 3,
            shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    meal['day'] ?? '',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: Colors.green,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text("Breakfast: ${meal['breakfast']}"),
                  Text("Lunch: ${meal['lunch']}"),
                  Text("Dinner: ${meal['dinner']}"),
                  if (meal['nutrition'] != null && meal['nutrition'] is Map)
                    Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(
                        "Calories: ${meal['nutrition']['calories'] ?? '-'}, "
                            "Carbs: ${meal['nutrition']['carbs'] ?? '-'}, "
                            "Protein: ${meal['nutrition']['protein'] ?? '-'}, "
                            "Fat: ${meal['nutrition']['fat'] ?? '-'}",
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

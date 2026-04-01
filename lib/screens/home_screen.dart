//
//
// import 'package:flutter/material.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:salomon_bottom_bar/salomon_bottom_bar.dart';
//
// import 'user_info_screen.dart';
// import 'weekly_diet_screen.dart';
// import 'login_screen.dart';
// import 'diet_plan_generator_screen.dart'; // AI Plan screen
// import 'diet_plan_result_screen.dart'; // AI Plan screen
//
// class HomeScreen extends StatefulWidget {
//   const HomeScreen({super.key});
//
//   @override
//   State<HomeScreen> createState() => _HomeScreenState();
// }
//
// class _HomeScreenState extends State<HomeScreen> {
//   String? userName;
//   bool isLoading = true;
//   int _currentIndex = 0;
//
//   int calories = 0;
//   int protein = 0;
//   int water = 0;
//
//   @override
//   void initState() {
//     super.initState();
//     _fetchUserData();
//   }
//
//   Future<void> _fetchUserData() async {
//     try {
//       final user = FirebaseAuth.instance.currentUser;
//       if (user == null) return;
//
//       // Fetch user info
//       final userDoc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
//       userName = userDoc.data()?['name'] ?? 'User';
//       final foodTypeRaw = userDoc.data()?['foodType'] ?? 'veg';
//       final foodType = foodTypeRaw.toString().toLowerCase().replaceAll(' ', '-');
//
//       // Fetch today's diet
//       await _fetchTodaysDiet(foodType);
//
//     } catch (e) {
//       debugPrint('Error fetching user data: $e');
//     } finally {
//       setState(() {
//         isLoading = false;
//       });
//     }
//   }
//
//   Future<void> _fetchTodaysDiet(String foodType) async {
//     try {
//       final today = DateTime.now();
//       final weekdays = [
//         'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'
//       ];
//       final todayName = weekdays[today.weekday - 1];
//
//       debugPrint("📅 Today is: $todayName");
//       debugPrint("🍽️ Fetching diet plan for foodType: $foodType");
//
//       final doc = await FirebaseFirestore.instance
//           .collection('dietPlans')
//           .doc(foodType)
//           .collection('week1')
//           .doc('plan')
//           .get();
//
//       if (!doc.exists) {
//         debugPrint("⚠️ No diet plan document found for $foodType");
//         return;
//       }
//
//       final data = doc.data();
//       debugPrint("📄 Full document data: $data");
//
//       if (data == null || data['plan'] == null) {
//         debugPrint("⚠️ No 'plan' field found in Firestore document");
//         return;
//       }
//
//       // Firestore plan should be a Map<String, dynamic>
//       final Map<String, dynamic> planMap = Map<String, dynamic>.from(data['plan']);
//       debugPrint("📘 Plan keys (days): ${planMap.keys.toList()}");
//
//       final todayPlan = planMap[todayName];
//       debugPrint("📗 Today's plan data: $todayPlan");
//
//       if (todayPlan != null && todayPlan is Map<String, dynamic>) {
//         final nutrition = todayPlan['nutrition'];
//         debugPrint("🥗 Today's nutrition map: $nutrition");
//
//         if (nutrition != null && nutrition is Map<String, dynamic>) {
//           final parsedCalories = _parseNumber(nutrition['calories']);
//           final parsedProtein = _parseNumber(nutrition['protein']);
//           final parsedWater = _parseNumber(nutrition['water'] ?? 8);
//
//           debugPrint("✅ Parsed nutrition values -> Calories: $parsedCalories, Protein: $parsedProtein, Water: $parsedWater");
//
//           setState(() {
//             calories = parsedCalories;
//             protein = parsedProtein;
//             water = parsedWater;
//           });
//         } else {
//           debugPrint("⚠️ 'nutrition' field is missing or not a Map");
//         }
//       } else {
//         debugPrint("⚠️ No plan found for $todayName");
//       }
//     } catch (e, st) {
//       debugPrint('❌ Error fetching diet plan: $e');
//       debugPrint('$st');
//     }
//   }
//
//   int _parseNumber(dynamic value) {
//     if (value is num) return value.toInt();
//     if (value is String) return int.tryParse(value) ?? 0;
//     return 0;
//   }
//
//   Future<void> _logout(BuildContext context) async {
//     await FirebaseAuth.instance.signOut();
//     Navigator.pushAndRemoveUntil(
//       context,
//       MaterialPageRoute(builder: (_) => const LoginScreen()),
//           (route) => false,
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final pages = [
//       _buildHomePage(context),
//       const WeeklyDietScreen(userData: {}),
//       const DietPlanGeneratorScreen(),
//       const UserInfoScreen(),
//       const SizedBox.shrink(), // Logout placeholder
//     ];
//
//     return Scaffold(
//       backgroundColor: Colors.white,
//       body: pages[_currentIndex],
//       bottomNavigationBar: _buildBottomBar(context),
//     );
//   }
//
//   Widget _buildBottomBar(BuildContext context) {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.1),
//             blurRadius: 10,
//             offset: const Offset(0, -2),
//           ),
//         ],
//       ),
//       child: SalomonBottomBar(
//         currentIndex: _currentIndex,
//         onTap: (index) async {
//           if (index == 4) {
//             final shouldLogout = await showDialog<bool>(
//               context: context,
//               builder: (context) => AlertDialog(
//                 shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//                 title: const Text('Confirm Logout', style: TextStyle(fontWeight: FontWeight.bold)),
//                 content: const Text('Do you really want to logout from your account?'),
//                 actionsAlignment: MainAxisAlignment.end,
//                 actions: [
//                   TextButton(
//                     onPressed: () => Navigator.of(context).pop(false),
//                     child: const Text('Cancel'),
//                   ),
//                   ElevatedButton(
//                     style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
//                     onPressed: () => Navigator.of(context).pop(true),
//                     child: const Text('Logout'),
//                   ),
//                 ],
//               ),
//             );
//
//             if (shouldLogout == true) {
//               await _logout(context);
//             }
//           } else {
//             setState(() => _currentIndex = index);
//           }
//         },
//         items: [
//           SalomonBottomBarItem(
//             icon: const Icon(Icons.home_outlined),
//             title: const Text("Home"),
//             selectedColor: Colors.green,
//           ),
//           SalomonBottomBarItem(
//             icon: const Icon(Icons.calendar_month_outlined),
//             title: const Text("Weekly Diet"),
//             selectedColor: Colors.orange,
//           ),
//           SalomonBottomBarItem(
//             icon: const Icon(Icons.auto_awesome_outlined),
//             title: const Text("AI Plan"),
//             selectedColor: Colors.teal,
//           ),
//           SalomonBottomBarItem(
//             icon: const Icon(Icons.person_outline),
//             title: const Text("Profile"),
//             selectedColor: Colors.blueAccent,
//           ),
//           SalomonBottomBarItem(
//             icon: const Icon(Icons.person_outline),
//             title: const Text("Camera"),
//             selectedColor: Colors.blueAccent,
//           ),
//           SalomonBottomBarItem(
//             icon: const Icon(Icons.logout),
//             title: const Text("Logout"),
//             selectedColor: Colors.redAccent,
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildHomePage(BuildContext context) {
//     final size = MediaQuery.of(context).size;
//     final isTablet = size.width > 600;
//     final horizontalPadding = size.width * 0.06;
//     final cardWidth = isTablet ? size.width * 0.25 : 130.0;
//     final cardHeight = isTablet ? size.width * 0.25 : 140.0;
//     final textScale = MediaQuery.of(context).textScaleFactor;
//
//     return Container(
//       decoration: const BoxDecoration(
//         gradient: LinearGradient(
//           colors: [Color(0xFF43CEA2), Color(0xFF185A9D)],
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//         ),
//       ),
//       child: Center(
//         child: isLoading
//             ? const CircularProgressIndicator(color: Colors.white)
//             : SingleChildScrollView(
//           padding: EdgeInsets.symmetric(
//             horizontal: horizontalPadding,
//             vertical: size.height * 0.05,
//           ),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.center,
//             children: [
//               AnimatedContainer(
//                 duration: const Duration(milliseconds: 500),
//                 padding: EdgeInsets.all(isTablet ? 32 : 24),
//                 decoration: BoxDecoration(
//                   color: Colors.white,
//                   borderRadius: BorderRadius.circular(25),
//                   boxShadow: [
//                     BoxShadow(
//                       color: Colors.black26.withOpacity(0.15),
//                       blurRadius: 10,
//                       offset: const Offset(0, 5),
//                     ),
//                   ],
//                 ),
//                 child: Column(
//                   children: [
//                     Icon(Icons.emoji_emotions,
//                         color: Colors.green, size: isTablet ? 64 : 48),
//                     const SizedBox(height: 12),
//                     Text(
//                       "Welcome, $userName 👋",
//                       textAlign: TextAlign.center,
//                       style: TextStyle(
//                         fontSize: isTablet ? 28 : 22,
//                         fontWeight: FontWeight.bold,
//                         color: Colors.black87,
//                       ),
//                     ),
//                     const SizedBox(height: 10),
//                     Text(
//                       "Your AI-powered diet planner is ready to guide your healthy journey!",
//                       textAlign: TextAlign.center,
//                       style: TextStyle(
//                         fontSize: isTablet ? 18 : 15,
//                         color: Colors.black54,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//
//               const SizedBox(height: 40),
//
//               Wrap(
//                 alignment: WrapAlignment.center,
//                 spacing: 20,
//                 runSpacing: 20,
//                 children: [
//                   _buildFeatureCard(
//                     icon: Icons.auto_awesome,
//                     title: "AI Diet Plan",
//                     color: Colors.white60,
//                     onTap: () => setState(() => _currentIndex = 2),
//                     width: cardWidth,
//                     height: cardHeight,
//                     textScale: textScale,
//                   ),
//                   _buildFeatureCard(
//                     icon: Icons.restaurant,
//                     title: "View Diet Plan",
//                     color: Colors.white60,
//                     onTap: () => setState(() => _currentIndex = 1),
//                     width: cardWidth,
//                     height: cardHeight,
//                     textScale: textScale,
//                   ),
//                   _buildFeatureCard(
//                     icon: Icons.person,
//                     title: "Edit Profile",
//                     color: Colors.white60,
//                     onTap: () => setState(() => _currentIndex = 3),
//                     width: cardWidth,
//                     height: cardHeight,
//                     textScale: textScale,
//                   ),
//                 ],
//               ),
//
//               const SizedBox(height: 30),
//
//               Card(
//                 color: Colors.white.withOpacity(0.9),
//                 elevation: 8,
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(20),
//                 ),
//                 child: Padding(
//                   padding: const EdgeInsets.all(20),
//                   child: Column(
//                     children: [
//                       Text(
//                         "Daily Insights 🍎",
//                         style: TextStyle(
//                           fontSize: isTablet ? 22 : 18,
//                           fontWeight: FontWeight.bold,
//                           color: Colors.black87,
//                         ),
//                       ),
//                       const SizedBox(height: 15),
//                       _buildInsightTile(
//                         "Calories",
//                         "You need $calories kcal today.",
//                         Icons.local_fire_department,
//                         Colors.redAccent,
//                         isTablet,
//                       ),
//                       const Divider(),
//                       _buildInsightTile(
//                         "Proteins",
//                         "You must meet $protein% of your daily protein goal.",
//                         Icons.fitness_center,
//                         Colors.green,
//                         isTablet,
//                       ),
//                       const Divider(),
//                       _buildInsightTile(
//                         "Water Intake",
//                         "You must drink $water of 8 glasses today.",
//                         Icons.water_drop,
//                         Colors.blue,
//                         isTablet,
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildFeatureCard({
//     required IconData icon,
//     required String title,
//     required Color color,
//     required VoidCallback onTap,
//     required double width,
//     required double height,
//     required double textScale,
//   }) {
//     return InkWell(
//       onTap: onTap,
//       borderRadius: BorderRadius.circular(20),
//       child: AnimatedContainer(
//         duration: const Duration(milliseconds: 300),
//         width: width,
//         height: height,
//         padding: const EdgeInsets.all(16),
//         decoration: BoxDecoration(
//           color: color.withOpacity(0.1),
//           borderRadius: BorderRadius.circular(20),
//           border: Border.all(color: color.withOpacity(0.7), width: 2),
//           boxShadow: [
//             BoxShadow(
//               color: color.withOpacity(0.3),
//               blurRadius: 8,
//               offset: const Offset(0, 4),
//             ),
//           ],
//         ),
//         child: FittedBox(
//           fit: BoxFit.scaleDown,
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Icon(icon, color: color, size: width * 0.3),
//               const SizedBox(height: 8),
//               Text(
//                 title,
//                 textAlign: TextAlign.center,
//                 style: TextStyle(
//                   color: color.withOpacity(0.9),
//                   fontWeight: FontWeight.bold,
//                   fontSize: 14 * textScale,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildInsightTile(
//       String title,
//       String desc,
//       IconData icon,
//       Color color,
//       bool isTablet,
//       ) {
//     return Row(
//       children: [
//         Icon(icon, color: color, size: isTablet ? 30 : 26),
//         const SizedBox(width: 10),
//         Expanded(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(title,
//                   style: TextStyle(
//                       fontWeight: FontWeight.bold,
//                       fontSize: isTablet ? 18 : 16)),
//               const SizedBox(height: 4),
//               Text(desc,
//                   style: TextStyle(
//                       color: Colors.black54,
//                       fontSize: isTablet ? 16 : 14)),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
// }

//
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:salomon_bottom_bar/salomon_bottom_bar.dart';

import 'user_info_screen.dart';
import 'weekly_diet_screen.dart';
import 'login_screen.dart';
import 'diet_plan_generator_screen.dart'; // AI Plan screen
import 'diet_plan_result_screen.dart'; // AI Plan screen
import 'camera_capture_screen.dart'; // <-- Import camera screen

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? userName;
  bool isLoading = true;
  int _currentIndex = 0;

  int calories = 0;
  int protein = 0;
  int water = 0;

  @override
  void initState() {
    super.initState();
    _fetchUserData();
  }

  Future<void> _fetchUserData() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      // Fetch user info
      final userDoc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      userName = userDoc.data()?['name'] ?? 'User';
      final foodTypeRaw = userDoc.data()?['foodType'] ?? 'veg';
      final foodType = foodTypeRaw.toString().toLowerCase().replaceAll(' ', '-');

      // Fetch today's diet
      await _fetchTodaysDiet(foodType);

    } catch (e) {
      debugPrint('Error fetching user data: $e');
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> _fetchTodaysDiet(String foodType) async {
    try {
      final today = DateTime.now();
      final weekdays = [
        'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'
      ];
      final todayName = weekdays[today.weekday - 1];

      debugPrint("📅 Today is: $todayName");
      debugPrint("🍽️ Fetching diet plan for foodType: $foodType");

      final doc = await FirebaseFirestore.instance
          .collection('dietPlans')
          .doc(foodType)
          .collection('week1')
          .doc('plan')
          .get();

      if (!doc.exists) {
        debugPrint("⚠️ No diet plan document found for $foodType");
        return;
      }

      final data = doc.data();
      debugPrint("📄 Full document data: $data");

      if (data == null || data['plan'] == null) {
        debugPrint("⚠️ No 'plan' field found in Firestore document");
        return;
      }

      // Firestore plan should be a Map<String, dynamic>
      final Map<String, dynamic> planMap = Map<String, dynamic>.from(data['plan']);
      debugPrint("📘 Plan keys (days): ${planMap.keys.toList()}");

      final todayPlan = planMap[todayName];
      debugPrint("📗 Today's plan data: $todayPlan");

      if (todayPlan != null && todayPlan is Map<String, dynamic>) {
        final nutrition = todayPlan['nutrition'];
        debugPrint("🥗 Today's nutrition map: $nutrition");

        if (nutrition != null && nutrition is Map<String, dynamic>) {
          final parsedCalories = _parseNumber(nutrition['calories']);
          final parsedProtein = _parseNumber(nutrition['protein']);
          final parsedWater = _parseNumber(nutrition['water'] ?? 8);

          debugPrint("✅ Parsed nutrition values -> Calories: $parsedCalories, Protein: $parsedProtein, Water: $parsedWater");

          setState(() {
            calories = parsedCalories;
            protein = parsedProtein;
            water = parsedWater;
          });
        } else {
          debugPrint("⚠️ 'nutrition' field is missing or not a Map");
        }
      } else {
        debugPrint("⚠️ No plan found for $todayName");
      }
    } catch (e, st) {
      debugPrint('❌ Error fetching diet plan: $e');
      debugPrint('$st');
    }
  }

  int _parseNumber(dynamic value) {
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  Future<void> _logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _buildHomePage(context),
      const WeeklyDietScreen(userData: {}),
      const DietPlanGeneratorScreen(),
      const UserInfoScreen(),
       CameraCaptureScreen(), // <-- Camera screen
    ];

    return Scaffold(
      backgroundColor: Colors.white,
      body: pages[_currentIndex],
      bottomNavigationBar: _buildBottomBar(context),
    );
  }

  Widget _buildBottomBar(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SalomonBottomBar(
        currentIndex: _currentIndex,
        onTap: (index) async {
          if (index == 5) { // logout index
            final shouldLogout = await showDialog<bool>(
              context: context,
              builder: (context) => AlertDialog(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                title: const Text('Confirm Logout', style: TextStyle(fontWeight: FontWeight.bold)),
                content: const Text('Do you really want to logout from your account?'),
                actionsAlignment: MainAxisAlignment.end,
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: const Text('Cancel'),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
                    onPressed: () => Navigator.of(context).pop(true),
                    child: const Text('Logout'),
                  ),
                ],
              ),
            );

            if (shouldLogout == true) {
              await _logout(context);
            }
          } else {
            setState(() => _currentIndex = index);
          }
        },
        items: [
          SalomonBottomBarItem(
            icon: const Icon(Icons.home_outlined),
            title: const Text("Home"),
            selectedColor: Colors.green,
          ),
          SalomonBottomBarItem(
            icon: const Icon(Icons.calendar_month_outlined),
            title: const Text("Weekly Diet"),
            selectedColor: Colors.orange,
          ),
          SalomonBottomBarItem(
            icon: const Icon(Icons.auto_awesome_outlined),
            title: const Text("AI Plan"),
            selectedColor: Colors.teal,
          ),
          SalomonBottomBarItem(
            icon: const Icon(Icons.person_outline),
            title: const Text("Profile"),
            selectedColor: Colors.blueAccent,
          ),
          SalomonBottomBarItem(
            icon: const Icon(Icons.camera_alt_outlined),
            title: const Text("Camera"),
            selectedColor: Colors.purple,
          ),
          SalomonBottomBarItem(
            icon: const Icon(Icons.logout),
            title: const Text("Logout"),
            selectedColor: Colors.redAccent,
          ),
        ],
      ),
    );
  }

  Widget _buildHomePage(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isTablet = size.width > 600;
    final horizontalPadding = size.width * 0.06;
    final cardWidth = isTablet ? size.width * 0.25 : 130.0;
    final cardHeight = isTablet ? size.width * 0.25 : 140.0;
    final textScale = MediaQuery.of(context).textScaleFactor;

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF43CEA2), Color(0xFF185A9D)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: isLoading
            ? const CircularProgressIndicator(color: Colors.white)
            : SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: horizontalPadding,
            vertical: size.height * 0.05,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 500),
                padding: EdgeInsets.all(isTablet ? 32 : 24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black26.withOpacity(0.15),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Icon(Icons.emoji_emotions,
                        color: Colors.green, size: isTablet ? 64 : 48),
                    const SizedBox(height: 12),
                    Text(
                      "Welcome, $userName 👋",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: isTablet ? 28 : 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      "Your AI-powered diet planner is ready to guide your healthy journey!",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: isTablet ? 18 : 15,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 20,
                runSpacing: 20,
                children: [
                  _buildFeatureCard(
                    icon: Icons.auto_awesome,
                    title: "AI Diet Plan",
                    color: Colors.white60,
                    onTap: () => setState(() => _currentIndex = 2),
                    width: cardWidth,
                    height: cardHeight,
                    textScale: textScale,
                  ),
                  _buildFeatureCard(
                    icon: Icons.restaurant,
                    title: "View Diet Plan",
                    color: Colors.white60,
                    onTap: () => setState(() => _currentIndex = 1),
                    width: cardWidth,
                    height: cardHeight,
                    textScale: textScale,
                  ),
                  _buildFeatureCard(
                    icon: Icons.person,
                    title: "Edit Profile",
                    color: Colors.white60,
                    onTap: () => setState(() => _currentIndex = 3),
                    width: cardWidth,
                    height: cardHeight,
                    textScale: textScale,
                  ),
                ],
              ),
              const SizedBox(height: 30),
              Card(
                color: Colors.white.withOpacity(0.9),
                elevation: 8,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Text(
                        "Daily Insights 🍎",
                        style: TextStyle(
                          fontSize: isTablet ? 22 : 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 15),
                      _buildInsightTile(
                        "Calories",
                        "You need $calories kcal today.",
                        Icons.local_fire_department,
                        Colors.redAccent,
                        isTablet,
                      ),
                      const Divider(),
                      _buildInsightTile(
                        "Proteins",
                        "You must meet $protein% of your daily protein goal.",
                        Icons.fitness_center,
                        Colors.green,
                        isTablet,
                      ),
                      const Divider(),
                      _buildInsightTile(
                        "Water Intake",
                        "You must drink $water of 8 glasses today.",
                        Icons.water_drop,
                        Colors.blue,
                        isTablet,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureCard({
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
    required double width,
    required double height,
    required double textScale,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: width,
        height: height,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.7), width: 2),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: width * 0.3),
              const SizedBox(height: 8),
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: color.withOpacity(0.9),
                  fontWeight: FontWeight.bold,
                  fontSize: 14 * textScale,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInsightTile(
      String title,
      String desc,
      IconData icon,
      Color color,
      bool isTablet,
      ) {
    return Row(
      children: [
        Icon(icon, color: color, size: isTablet ? 30 : 26),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: isTablet ? 18 : 16)),
              const SizedBox(height: 4),
              Text(desc,
                  style: TextStyle(
                      color: Colors.black54,
                      fontSize: isTablet ? 16 : 14)),
            ],
          ),
        ),
      ],
    );
  }
}

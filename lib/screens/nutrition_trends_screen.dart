// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:fl_chart/fl_chart.dart';
// import 'package:flutter/material.dart';
// import 'package:nutri/screens/user_info_screen.dart';
// import 'package:nutri/screens/weekly_diet_screen.dart';
// import 'update_info_screen.dart';
//
// class NutritionTrendsScreen extends StatefulWidget {
//   final Map<String, dynamic> userData;
//   const NutritionTrendsScreen({super.key, required this.userData});
//
//   @override
//   State<NutritionTrendsScreen> createState() => _NutritionTrendsScreenState();
// }
//
// class _NutritionTrendsScreenState extends State<NutritionTrendsScreen> {
//   final user = FirebaseAuth.instance.currentUser;
//
//   /// ✅ Helper navigation
//   void _navigateTo(BuildContext context, Widget screen) {
//     Navigator.push(context, MaterialPageRoute(builder: (context) => screen));
//   }
//
//   /// ✅ Logout
//   Future<void> _logout(BuildContext context) async {
//     await FirebaseAuth.instance.signOut();
//     if (mounted) {
//       Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
//     }
//   }
//
//   /// ✅ Converts Firestore lists to double lists safely
//   List<double> _toDoubleList(dynamic list) {
//     if (list == null) return [];
//     return List<double>.from(
//       (list as List).map((e) => (e as num).toDouble()),
//     );
//   }
//
//   /// ✅ Ensures 7 values (Mon–Sun)
//   List<double> _normalizeTo7Days(List<double> list) {
//     List<double> fixed = List<double>.filled(7, 0);
//     for (int i = 0; i < list.length && i < 7; i++) {
//       fixed[i] = list[i];
//     }
//     return fixed;
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     if (user == null) {
//       return const Scaffold(
//         body: Center(child: Text('User not logged in')),
//       );
//     }
//
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Weekly Nutrition Trends"),
//         centerTitle: true,
//         elevation: 0,
//         flexibleSpace: Container(
//           decoration: const BoxDecoration(
//             gradient: LinearGradient(
//               colors: [Colors.green, Colors.teal],
//               begin: Alignment.topLeft,
//               end: Alignment.bottomRight,
//             ),
//           ),
//         ),
//         actions: [
//           PopupMenuButton<String>(
//             icon: const Icon(Icons.more_vert, color: Colors.white),
//             color: Colors.white,
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(12),
//             ),
//             onSelected: (value) {
//               switch (value) {
//                 case 'userInfo':
//                   _navigateTo(context, const UserInfoScreen());
//                   break;
//                 case 'weeklyDiet':
//                   _navigateTo(context, const WeeklyDietScreen(userData: {}));
//                   break;
//                 case 'logout':
//                   _logout(context);
//                   break;
//               }
//             },
//             itemBuilder: (context) => [
//               const PopupMenuItem(
//                 value: 'userInfo',
//                 child: Row(
//                   children: [
//                     Icon(Icons.person_outline, color: Colors.black54),
//                     SizedBox(width: 8),
//                     Text('User Information'),
//                   ],
//                 ),
//               ),
//               const PopupMenuItem(
//                 value: 'weeklyDiet',
//                 child: Row(
//                   children: [
//                     Icon(Icons.restaurant_menu, color: Colors.black54),
//                     SizedBox(width: 8),
//                     Text('Weekly Diet Plan'),
//                   ],
//                 ),
//               ),
//               const PopupMenuDivider(),
//               const PopupMenuItem(
//                 value: 'logout',
//                 child: Row(
//                   children: [
//                     Icon(Icons.logout, color: Colors.redAccent),
//                     SizedBox(width: 8),
//                     Text('Logout'),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//
//       // Body: Real-time Firestore updates
//       body: StreamBuilder<DocumentSnapshot>(
//         stream: FirebaseFirestore.instance
//             .collection('nutrition_trends')
//             .doc(user!.uid)
//             .snapshots(),
//         builder: (context, snapshot) {
//           if (snapshot.connectionState == ConnectionState.waiting) {
//             return const Center(
//                 child: CircularProgressIndicator(color: Colors.green));
//           }
//
//           if (!snapshot.hasData || !snapshot.data!.exists) {
//             return const Center(
//               child: Text(
//                 "No nutrition data available yet.",
//                 style: TextStyle(fontSize: 16, color: Colors.black54),
//               ),
//             );
//           }
//
//           final data = snapshot.data!.data() as Map<String, dynamic>;
//
//           // ✅ Convert numeric arrays to List<double>
//           List<double> calories = _normalizeTo7Days(_toDoubleList(data['calories']));
//           List<double> protein = _normalizeTo7Days(_toDoubleList(data['protein']));
//           List<double> carbs = _normalizeTo7Days(_toDoubleList(data['carbs']));
//           List<double> fat = _normalizeTo7Days(_toDoubleList(data['fat']));
//
//           return SingleChildScrollView(
//             padding: const EdgeInsets.all(18),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.center,
//               children: [
//                 const Text(
//                   "Weekly Nutritional Intake",
//                   style: TextStyle(
//                     fontSize: 20,
//                     fontWeight: FontWeight.bold,
//                     color: Colors.green,
//                   ),
//                 ),
//                 const SizedBox(height: 25),
//
//                 // Charts
//                 if (calories.isNotEmpty)
//                   _buildLineChart("Calories (kcal)", Colors.orange, _toFlSpots(calories)),
//                 if (protein.isNotEmpty)
//                   _buildLineChart("Protein (g)", Colors.blue, _toFlSpots(protein)),
//                 if (carbs.isNotEmpty)
//                   _buildLineChart("Carbs (g)", Colors.green, _toFlSpots(carbs)),
//                 if (fat.isNotEmpty)
//                   _buildLineChart("Fat (g)", Colors.purple, _toFlSpots(fat)),
//
//                 const SizedBox(height: 30),
//
//                 // Update Button
//                 // ElevatedButton.icon(
//                 //   onPressed: () {
//                 //     Navigator.push(
//                 //       context,
//                 //       MaterialPageRoute(
//                 //         builder: (context) =>
//                 //             UpdateInfoScreen(oldUserData: widget.userData),
//                 //       ),
//                 //     );
//                 //   },
//                 //   icon: const Icon(Icons.update, color: Colors.white),
//                 //   label: const Text(
//                 //     "Update Personal Data (Monthly)",
//                 //     style: TextStyle(fontSize: 16, color: Colors.white),
//                 //   ),
//                 //   style: ElevatedButton.styleFrom(
//                 //     backgroundColor: Colors.green,
//                 //     shape: RoundedRectangleBorder(
//                 //         borderRadius: BorderRadius.circular(25)),
//                 //     padding:
//                 //     const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
//                 //     shadowColor: Colors.greenAccent,
//                 //     elevation: 5,
//                 //   ),
//                 // ),
//               ],
//             ),
//           );
//         },
//       ),
//     );
//   }
//
//   /// ✅ Converts a list of values into chart points
//   List<FlSpot> _toFlSpots(List<double> values) {
//     return List.generate(values.length, (i) => FlSpot(i.toDouble(), values[i]));
//   }
//
//   /// ✅ Beautiful Chart Card
//   Widget _buildLineChart(String title, Color color, List<FlSpot> spots) {
//     return Card(
//       elevation: 6,
//       shadowColor: color.withOpacity(0.3),
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//       margin: const EdgeInsets.only(bottom: 20),
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           children: [
//             Text(
//               title,
//               style: TextStyle(
//                 color: color,
//                 fontSize: 16,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//             const SizedBox(height: 12),
//             SizedBox(
//               height: 180,
//               child: LineChart(
//                 LineChartData(
//                   gridData: const FlGridData(show: false),
//                   titlesData: FlTitlesData(
//                     leftTitles: const AxisTitles(
//                         sideTitles: SideTitles(showTitles: false)),
//                     rightTitles: const AxisTitles(
//                         sideTitles: SideTitles(showTitles: false)),
//                     topTitles: const AxisTitles(
//                         sideTitles: SideTitles(showTitles: false)),
//                     bottomTitles: AxisTitles(
//                       sideTitles: SideTitles(
//                         showTitles: true,
//                         getTitlesWidget: (value, meta) {
//                           const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
//                           if (value.toInt() >= 0 && value.toInt() < days.length) {
//                             return Text(
//                               days[value.toInt()],
//                               style: const TextStyle(
//                                   fontSize: 12, color: Colors.black54),
//                             );
//                           }
//                           return const SizedBox.shrink();
//                         },
//                       ),
//                     ),
//                   ),
//                   borderData: FlBorderData(show: false),
//                   lineBarsData: [
//                     LineChartBarData(
//                       spots: spots,
//                       isCurved: true,
//                       color: color,
//                       barWidth: 3,
//                       belowBarData:
//                       BarAreaData(show: true, color: color.withOpacity(0.25)),
//                       dotData: const FlDotData(show: false),
//                     ),
//                   ],
//                 ),
//                 duration: const Duration(milliseconds: 900),
//                 curve: Curves.easeInOutCubic,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:salomon_bottom_bar/salomon_bottom_bar.dart';
import 'package:nutri/screens/user_info_screen.dart';
import 'package:nutri/screens/weekly_diet_screen.dart';
import 'update_info_screen.dart';

class NutritionTrendsScreen extends StatefulWidget {
  final Map<String, dynamic> userData;
  const NutritionTrendsScreen({super.key, required this.userData});

  @override
  State<NutritionTrendsScreen> createState() => _NutritionTrendsScreenState();
}

class _NutritionTrendsScreenState extends State<NutritionTrendsScreen> {
  final user = FirebaseAuth.instance.currentUser;
  int _currentIndex = 2; // Default: AI Plan / Trends tab

  /// ✅ Logout
  Future<void> _logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
    if (mounted) {
      Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
    }
  }

  /// ✅ Handle tab navigation
  void _onTabSelected(int index) async {
    if (index == 4) {
      await _logout(context);
      return;
    }

    setState(() => _currentIndex = index);

    if (!mounted) return;

    // Delay navigation safely
    Future.microtask(() {
      switch (index) {
        case 0:
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => WeeklyDietScreen(userData: widget.userData),
            ),
          );
          break;
        case 1:
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => WeeklyDietScreen(userData: widget.userData),
            ),
          );
          break;
        case 2:
        // Stay here
          break;
        case 3:
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const UserInfoScreen()),
          );
          break;
      }
    });
  }


  /// ✅ Convert Firestore list to List<double>
  List<double> _toDoubleList(dynamic list) {
    if (list == null) return [];
    return List<double>.from(
      (list as List).map((e) => (e as num).toDouble()),
    );
  }

  /// ✅ Normalize to 7 days
  List<double> _normalizeTo7Days(List<double> list) {
    List<double> fixed = List<double>.filled(7, 0);
    for (int i = 0; i < list.length && i < 7; i++) {
      fixed[i] = list[i];
    }
    return fixed;
  }

  /// ✅ Bottom bar widget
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
        onTap: _onTabSelected,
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
            icon: const Icon(Icons.logout),
            title: const Text("Logout"),
            selectedColor: Colors.redAccent,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('User not logged in')),
      );
    }

    return WillPopScope(
      onWillPop: () async {
        // Prevent app close: go back to Home tab instead
        if (_currentIndex != 0) {
          _onTabSelected(0);
          return false;
        }
        return true;
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Weekly Nutrition Trends"),
          centerTitle: true,
          elevation: 0,
          flexibleSpace: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.green, Colors.teal],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
        ),

        body: StreamBuilder<DocumentSnapshot>(
          stream: FirebaseFirestore.instance
              .collection('nutrition_trends')
              .doc(user!.uid)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator(color: Colors.green));
            }

            if (!snapshot.hasData || !snapshot.data!.exists) {
              return const Center(
                child: Text(
                  "No nutrition data available yet.",
                  style: TextStyle(fontSize: 16, color: Colors.black54),
                ),
              );
            }

            final data = snapshot.data!.data() as Map<String, dynamic>;

            List<double> calories = _normalizeTo7Days(_toDoubleList(data['calories']));
            List<double> protein = _normalizeTo7Days(_toDoubleList(data['protein']));
            List<double> carbs = _normalizeTo7Days(_toDoubleList(data['carbs']));
            List<double> fat = _normalizeTo7Days(_toDoubleList(data['fat']));

            return SingleChildScrollView(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Text(
                    "Weekly Nutritional Intake",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                  const SizedBox(height: 25),

                  if (calories.isNotEmpty)
                    _buildLineChart("Calories (kcal)", Colors.orange, _toFlSpots(calories)),
                  if (protein.isNotEmpty)
                    _buildLineChart("Protein (g)", Colors.blue, _toFlSpots(protein)),
                  if (carbs.isNotEmpty)
                    _buildLineChart("Carbs (g)", Colors.green, _toFlSpots(carbs)),
                  if (fat.isNotEmpty)
                    _buildLineChart("Fat (g)", Colors.purple, _toFlSpots(fat)),
                ],
              ),
            );
          },
        ),

        bottomNavigationBar: _buildBottomBar(context),
      ),
    );
  }

  /// ✅ Converts list into chart points
  List<FlSpot> _toFlSpots(List<double> values) {
    return List.generate(values.length, (i) => FlSpot(i.toDouble(), values[i]));
  }

  /// ✅ Line Chart Card
  Widget _buildLineChart(String title, Color color, List<FlSpot> spots) {
    return Card(
      elevation: 6,
      shadowColor: color.withOpacity(0.3),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: const EdgeInsets.only(bottom: 20),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              title,
              style: TextStyle(
                color: color,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 180,
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: false),
                  titlesData: FlTitlesData(
                    leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
                          if (value.toInt() >= 0 && value.toInt() < days.length) {
                            return Text(
                              days[value.toInt()],
                              style: const TextStyle(fontSize: 12, color: Colors.black54),
                            );
                          }
                          return const SizedBox.shrink();
                        },
                      ),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      spots: spots,
                      isCurved: true,
                      color: color,
                      barWidth: 3,
                      belowBarData: BarAreaData(show: true, color: color.withOpacity(0.25)),
                      dotData: const FlDotData(show: false),
                    ),
                  ],
                ),
                duration: const Duration(milliseconds: 900),
                curve: Curves.easeInOutCubic,
              ),
            ),
          ],
        ),
      ),
    );
  }
}


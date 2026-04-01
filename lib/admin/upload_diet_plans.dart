import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DietPlanUploader {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  Future<void> uploadDietPlans() async {
    try {
      // Load JSON file
      final String jsonString = await rootBundle.loadString('assets/dietPlans.json');
      final Map<String, dynamic> data = jsonDecode(jsonString)['dietPlans'];

      for (final foodType in data.keys) {
        final foodTypeData = data[foodType] as Map<String, dynamic>;
        for (final week in foodTypeData.keys) {
          final weekData = foodTypeData[week];
          await firestore
              .collection('dietPlans')
              .doc(foodType)
              .collection(week)
              .doc('plan')
              .set(weekData);
          print('✅ Added $foodType → $week');
        }
      }

      print("🎉 All diet plans uploaded successfully!");
    } catch (e) {
      print("❌ Error uploading diet plans: $e");
    }
  }
}

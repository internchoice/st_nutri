// import 'package:flutter/material.dart';
//
// class UpdateInfoScreen extends StatefulWidget {
//   final Map<String, dynamic> oldUserData;
//   const UpdateInfoScreen({super.key, required this.oldUserData});
//
//   @override
//   State<UpdateInfoScreen> createState() => _UpdateInfoScreenState();
// }
//
// class _UpdateInfoScreenState extends State<UpdateInfoScreen> {
//   final _formKey = GlobalKey<FormState>();
//   late TextEditingController _ageController;
//   late TextEditingController _weightController;
//
//   double? oldWeight;
//
//   @override
//   void initState() {
//     super.initState();
//     _ageController = TextEditingController(text: widget.oldUserData['age']);
//     _weightController = TextEditingController(text: widget.oldUserData['weight']);
//     oldWeight = double.tryParse(widget.oldUserData['weight'] ?? '0');
//   }
//
//   void _updateData() {
//     if (_formKey.currentState!.validate()) {
//       double newWeight = double.tryParse(_weightController.text) ?? 0;
//       double weightChange = (newWeight - (oldWeight ?? newWeight));
//
//       showDialog(
//         context: context,
//         builder: (_) => AlertDialog(
//           title: const Text("Progress Summary"),
//           content: Text(
//             weightChange == 0
//                 ? "No weight change recorded this month."
//                 : weightChange > 0
//                 ? "You gained ${weightChange.toStringAsFixed(1)} kg this month."
//                 : "You lost ${weightChange.abs().toStringAsFixed(1)} kg this month. Great job!",
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.pop(context),
//               child: const Text("OK"),
//             )
//           ],
//         ),
//       );
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text("Update Personal Data")),
//       body: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Form(
//           key: _formKey,
//           child: Column(
//             children: [
//               TextFormField(
//                 controller: _ageController,
//                 keyboardType: TextInputType.number,
//                 decoration: const InputDecoration(
//                   labelText: 'New Age',
//                   border: OutlineInputBorder(),
//                 ),
//                 validator: (v) => v!.isEmpty ? 'Enter new age' : null,
//               ),
//               const SizedBox(height: 20),
//               TextFormField(
//                 controller: _weightController,
//                 keyboardType: TextInputType.number,
//                 decoration: const InputDecoration(
//                   labelText: 'New Weight (kg)',
//                   border: OutlineInputBorder(),
//                 ),
//                 validator: (v) => v!.isEmpty ? 'Enter new weight' : null,
//               ),
//               const SizedBox(height: 30),
//               ElevatedButton(
//                 onPressed: _updateData,
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Colors.green,
//                   padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 14),
//                 ),
//                 child: const Text("Save & Show Progress"),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';

class UpdateInfoScreen extends StatefulWidget {
  final Map<String, dynamic> oldUserData;
  const UpdateInfoScreen({super.key, required this.oldUserData});

  @override
  State<UpdateInfoScreen> createState() => _UpdateInfoScreenState();
}

class _UpdateInfoScreenState extends State<UpdateInfoScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _ageController;
  late TextEditingController _weightController;

  double? oldWeight;

  @override
  void initState() {
    super.initState();
    _ageController =
        TextEditingController(text: widget.oldUserData['age']?.toString() ?? '');
    _weightController = TextEditingController(
        text: widget.oldUserData['weight']?.toString() ?? '');
    oldWeight =
        double.tryParse(widget.oldUserData['weight']?.toString() ?? '0');
  }

  void _updateData() {
    if (_formKey.currentState!.validate()) {
      double newWeight = double.tryParse(_weightController.text) ?? 0;
      double weightChange = (newWeight - (oldWeight ?? newWeight));

      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text("Progress Summary"),
          content: Text(
            weightChange == 0
                ? "No weight change recorded this month."
                : weightChange > 0
                ? "You gained ${weightChange.toStringAsFixed(1)} kg this month."
                : "You lost ${weightChange.abs().toStringAsFixed(1)} kg this month. Great job!",
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("OK"),
            )
          ],
        ),
      );
    }
  }

  // ✅ Prevent app close on Android back
  Future<bool> _onWillPop() async {
    Navigator.pop(context);
    return false; // block default close behavior
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Update Personal Data"),
          centerTitle: true,
          backgroundColor: Colors.green.shade600,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context), // ✅ Back button in appbar
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 20),
                TextFormField(
                  controller: _ageController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'New Age',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: Colors.grey.shade100,
                  ),
                  validator: (v) => v!.isEmpty ? 'Enter new age' : null,
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _weightController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'New Weight (kg)',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: Colors.grey.shade100,
                  ),
                  validator: (v) => v!.isEmpty ? 'Enter new weight' : null,
                ),
                const SizedBox(height: 40),
                ElevatedButton.icon(
                  onPressed: _updateData,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade700,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.save),
                  label: const Text(
                    "Save & Show Progress",
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

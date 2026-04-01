// import 'package:flutter/material.dart';
// import 'package:firebase_core/firebase_core.dart';
// import 'firebase_options.dart';
// import 'admin/upload_diet_plans.dart';
// import 'screens/splash_screen.dart';
//
// Future<void> main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//   await Firebase.initializeApp(
//     options: DefaultFirebaseOptions.currentPlatform,
//   );
//   runApp(const NutriVisionApp());
// }
//
// class NutriVisionApp extends StatelessWidget {
//   const NutriVisionApp({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'NutriVision',
//       debugShowCheckedModeBanner: false,
//       theme: ThemeData(
//         primarySwatch: Colors.green,
//         scaffoldBackgroundColor: Colors.white,
//         appBarTheme: const AppBarTheme(
//           backgroundColor: Colors.green,
//           foregroundColor: Colors.white,
//         ),
//       ),
//       // Temporarily use uploader screen
//       home: const UploadScreen(),
//     );
//   }
// }
//
// class UploadScreen extends StatefulWidget {
//   const UploadScreen({super.key});
//
//   @override
//   State<UploadScreen> createState() => _UploadScreenState();
// }
//
// class _UploadScreenState extends State<UploadScreen> {
//   bool uploading = false;
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text("Upload Diet Plans")),
//       body: Center(
//         child: uploading
//             ? const CircularProgressIndicator()
//             : ElevatedButton(
//           onPressed: () async {
//             setState(() => uploading = true);
//             final uploader = DietPlanUploader();
//             await uploader.uploadDietPlans();
//             setState(() => uploading = false);
//
//             ScaffoldMessenger.of(context).showSnackBar(
//               const SnackBar(content: Text('Upload Complete ✅')),
//             );
//           },
//           child: const Text("Upload dietPlans.json to Firestore"),
//         ),
//       ),
//     );
//   }
// }

// import 'package:flutter/material.dart';
// import 'package:firebase_core/firebase_core.dart';
// import 'firebase_options.dart';
// import 'screens/splash_screen.dart';
//
// Future<void> main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//   await Firebase.initializeApp(
//     options: DefaultFirebaseOptions.currentPlatform,
//   );
//   runApp(const NutriVisionApp());
// }
//
// class NutriVisionApp extends StatelessWidget {
//   const NutriVisionApp({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'NutriVision',
//       debugShowCheckedModeBanner: false,
//       theme: ThemeData(
//         primarySwatch: Colors.green,
//         scaffoldBackgroundColor: Colors.white,
//         appBarTheme: const AppBarTheme(
//           backgroundColor: Colors.green,
//           foregroundColor: Colors.white,
//         ),
//       ),
//       home: const GlobalBackHandler(child: SplashScreen()),
//     );
//   }
// }
//
// /// ✅ Global Back Button Handler
// class GlobalBackHandler extends StatelessWidget {
//   final Widget child;
//   const GlobalBackHandler({super.key, required this.child});
//
//   @override
//   Widget build(BuildContext context) {
//     return WillPopScope(
//       onWillPop: () async {
//         final canPop = Navigator.of(context).canPop();
//         if (canPop) {
//           Navigator.of(context).pop();
//           return false;
//         } else {
//           // Show confirmation before closing app
//           final shouldExit = await showDialog<bool>(
//             context: context,
//             builder: (context) => AlertDialog(
//               title: const Text("Exit App"),
//               content: const Text("Do you really want to close NutriVision?"),
//               actions: [
//                 TextButton(
//                   onPressed: () => Navigator.of(context).pop(false),
//                   child: const Text("Cancel"),
//                 ),
//                 TextButton(
//                   onPressed: () => Navigator.of(context).pop(true),
//                   child: const Text("Exit"),
//                 ),
//               ],
//             ),
//           );
//           return shouldExit ?? false;
//         }
//       },
//       child: child,
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart'; // 👈 for environment variables
import 'firebase_options.dart';
import 'screens/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 👇 Load environment variables safely
  try {
    await dotenv.load(fileName: ".env");
    debugPrint("✅ Environment file loaded successfully.");
    debugPrint("🔑 Loaded OpenRouter API Key: ${dotenv.env['OPENROUTER_API_KEY']?.substring(0, 10)}********");
  } catch (e) {
    debugPrint("❌ Failed to load .env file: $e");
  }

  // 👇 Initialize Firebase
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    debugPrint("✅ Firebase initialized successfully.");
  } catch (e) {
    debugPrint("❌ Firebase initialization failed: $e");
  }

  runApp(const NutriVisionApp());
}

class NutriVisionApp extends StatelessWidget {
  const NutriVisionApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NutriVision',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.green,
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.green,
          foregroundColor: Colors.white,
        ),
      ),
      home: const GlobalBackHandler(child: SplashScreen()),
    );
  }
}

/// ✅ Global Back Button Handler
class GlobalBackHandler extends StatelessWidget {
  final Widget child;
  const GlobalBackHandler({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        final canPop = Navigator.of(context).canPop();
        if (canPop) {
          Navigator.of(context).pop();
          return false;
        } else {
          // Show confirmation before closing app
          final shouldExit = await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text("Exit App"),
              content: const Text("Do you really want to close NutriVision?"),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const Text("Cancel"),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: const Text("Exit"),
                ),
              ],
            ),
          );
          return shouldExit ?? false;
        }
      },
      child: child,
    );
  }
}

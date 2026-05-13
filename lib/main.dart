import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'ui/auth/login_screen.dart'; // Import yang benar setelah pindah folder

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const HanimurApp());
}

class HanimurApp extends StatelessWidget {
  const HanimurApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hanimur Finance',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blueGrey),
        // useMaterialDesign: true, // Baris ini boleh dihapus atau dibiarkan saja
      ),
      home: const LoginScreen(),
    );
  }
}
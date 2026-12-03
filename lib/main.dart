import 'package:flutter/material.dart';
import 'screens/login_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Donat Bahagia',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF8B4513)),
        useMaterial3: true,
      ),
      builder: (context, child) {
        return Container(
          color: const Color(0xFFEDE8E1), // Background hangat kafe di layar lebar
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480), // Ukuran ideal smartphone agar tetap rapih seperti layar kecil
              child: Container(
                decoration: const BoxDecoration(
                  color: Color(0xFFFAF7F2),
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x18000000),
                      blurRadius: 28,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipRect(
                  child: child ?? const SizedBox(),
                ),
              ),
            ),
          ),
        );
      },
      home: const LoginScreen(),
    );
  }
}

import 'package:flutter/material.dart';

import 'screens/product_list_screen.dart';

void main() {
  runApp(const CloudProductExplorerApp());
}

class CloudProductExplorerApp extends StatelessWidget {
  const CloudProductExplorerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Cloud Product Explorer',

      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF6F0E8),

        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF795548),
        ),

        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF6F0E8),
          foregroundColor: Color(0xFF4E342E),
          elevation: 0,
        ),
      ),

      home: const ProductListScreen(),
    );
  }
}

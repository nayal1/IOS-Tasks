
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/cart_provider.dart';
import 'screens/catalog_screen.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => CartProvider(),
      child: const GlobalCartApp(),
    ),
  );
}

class GlobalCartApp extends StatelessWidget {
  const GlobalCartApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Global Book Cart',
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
      home: const CatalogScreen(),
    );
  }
}


import 'package:flutter/material.dart';

import '../models/product.dart';
import '../services/product_service.dart';
import '../widgets/product_card.dart';
import '../widgets/error_state.dart';
import 'product_detail_screen.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() =>
      _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final ProductService _productService = ProductService();

  late Future<List<Product>> _productsFuture;

  @override
  void initState() {
    super.initState();
    _productsFuture = _productService.fetchProducts();
  }

  // Load products again
  void _retryConnection() {
    setState(() {
      _productsFuture = _productService.fetchProducts();
    });
  }

  // Pull-to-refresh
  Future<void> _refreshProducts() async {
    final newFuture = _productService.fetchProducts();

    setState(() {
      _productsFuture = newFuture;
    });

    try {
      await newFuture;
    } catch (_) {
      // FutureBuilder will display the error state
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Cloud Product Explorer',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF4E342E),
            fontSize: 19,
          ),
        ),
        centerTitle: true,
      ),

      body: FutureBuilder<List<Product>>(
        future: _productsFuture,
        builder: (context, snapshot) {
          // Loading state
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF795548),
              ),
            );
          }

          // Error state
          if (snapshot.hasError) {
            return ErrorState(
              message: snapshot.error.toString(),
              onRetry: _retryConnection,
            );
          }

          // Success state
          if (snapshot.hasData) {
            final products = snapshot.data!;

            if (products.isEmpty) {
              return const Center(
                child: Text('No products found.'),
              );
            }

            return RefreshIndicator(
              color: const Color(0xFF795548),
              onRefresh: _refreshProducts,
              child: ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(vertical: 10),
                itemCount: products.length,

                separatorBuilder: (context, index) {
                  return const SizedBox(height: 4);
                },

                itemBuilder: (context, index) {
                  final product = products[index];

                  return ProductCard(
                    product: product,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) {
                            return ProductDetailScreen(
                              product: product,
                            );
                          },
                        ),
                      );
                    },
                  );
                },
              ),
            );
          }

          return const Center(
            child: Text('Something went wrong.'),
          );
        },
      ),
    );
  }
}

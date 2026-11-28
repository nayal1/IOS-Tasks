
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/cart_bloc.dart';
import '../bloc/cart_event.dart';
import '../bloc/cart_state.dart';
import '../models/product.dart';
import 'cart_screen.dart';

class CatalogScreen extends StatelessWidget {
  final String username;

  const CatalogScreen({
    super.key,
    required this.username,
  });

  @override
  Widget build(BuildContext context) {
    final products = Product.products;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Bookstore',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),

        actions: [
          BlocBuilder<CartBloc, CartState>(
            builder: (context, state) {
              return Padding(
                padding: const EdgeInsets.only(right: 16),
                child: IconButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const CartScreen(),
                      ),
                    );
                  },
                  icon: Badge(
                    label: Text('${state.count}'),
                    isLabelVisible: state.count > 0,
                    child: const Icon(
                      Icons.shopping_cart_outlined,
                      size: 27,
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hello, $username!',
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),

              const SizedBox(height: 5),

              Text(
                'Discover your next favorite book.',
                style: TextStyle(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurfaceVariant,
                ),
              ),

              const SizedBox(height: 20),

              Expanded(
                child: GridView.builder(
                  itemCount: products.length,
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.68,
                  ),
                  itemBuilder: (context, index) {
                    final product = products[index];

                    return _buildProductCard(context, product);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProductCard(
    BuildContext context,
    Product product,
  ) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFEDE5D8),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  product.icon,
                  size: 65,
                  color: const Color(0xFF8D735A),
                ),
              ),
            ),

            const SizedBox(height: 10),

            Text(
              product.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),

            const SizedBox(height: 3),

            Text(
              product.author,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                color: Theme.of(context)
                    .colorScheme
                    .onSurfaceVariant,
              ),
            ),

            const SizedBox(height: 7),

            Text(
              '${product.price.toStringAsFixed(0)} ₸',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFF8D735A),
                fontSize: 15,
              ),
            ),

            const SizedBox(height: 8),

            BlocBuilder<CartBloc, CartState>(
              builder: (context, state) {
                final bool isAdded = state.items.any(
                  (item) => item.id == product.id,
                );

                return SizedBox(
                  height: 36,
                  child: ElevatedButton(
                    onPressed: () {
                      if (!isAdded) {
                        context.read<CartBloc>().add(
                              AddProductEvent(product),
                            );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'This book is already in your cart.',
                            ),
                            duration: Duration(seconds: 1),
                          ),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.zero,
                      backgroundColor: isAdded
                          ? Colors.grey.shade400
                          : const Color(0xFF8D735A),
                      foregroundColor: Colors.white,
                    ),
                    child: Text(
                      isAdded ? 'Added' : 'Add',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

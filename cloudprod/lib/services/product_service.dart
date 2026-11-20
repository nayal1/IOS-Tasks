
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/product.dart';

class ProductService {
  static const String apiUrl =
      'https://fakestoreapi.com/products';

  Future<List<Product>> fetchProducts() async {
    try {
      final response = await http
          .get(Uri.parse(apiUrl))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);

        return data.map((item) {
          return Product.fromJson(
            Map<String, dynamic>.from(item),
          );
        }).toList();
      } else if (response.statusCode == 404) {
        throw Exception('Products were not found (404).');
      } else if (response.statusCode == 500) {
        throw Exception('Server error. Please try again later (500).');
      } else {
        throw Exception(
          'Failed to load products. Status code: ${response.statusCode}',
        );
      }
    } catch (e) {
      if (e.toString().contains('TimeoutException')) {
        throw Exception('Connection timed out. Please try again.');
      }

      rethrow;
    }
  }
}

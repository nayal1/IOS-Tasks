
import 'package:equatable/equatable.dart';

import '../models/product.dart';

class CartState extends Equatable {
  final List<Product> items;
  final double totalPrice;
  final int count;

  CartState({
    List<Product> items = const [],
  })  : items = List.unmodifiable(items),
        totalPrice = items.fold(
          0.0,
          (total, product) => total + product.price,
        ),
        count = items.length;

  @override
  List<Object?> get props => [
        items,
        totalPrice,
        count,
      ];
}

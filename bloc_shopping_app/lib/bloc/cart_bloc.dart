
import 'package:flutter_bloc/flutter_bloc.dart';

// ignore: unused_import
import '../models/product.dart';
import 'cart_event.dart';
import 'cart_state.dart';

class CartBloc extends Bloc<CartEvent, CartState> {
  CartBloc() : super(CartState()) {
    // Add product.
    on<AddProductEvent>((event, emit) {
      final updatedItems = [
        ...state.items,
        event.product,
      ];

      emit(CartState(items: updatedItems));
    });

    // Remove product.
    on<RemoveProductEvent>((event, emit) {
      final updatedItems = state.items
          .where((product) => product.id != event.productId)
          .toList();

      emit(CartState(items: updatedItems));
    });

    // Clear cart.
    on<ClearCartEvent>((event, emit) {
      emit(CartState());
    });
  }
}

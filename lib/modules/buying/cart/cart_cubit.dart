import 'dart:convert';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../utils/constants.dart';
import '../../../utils/helpers/dio_helper2.dart';
import 'cart_model.dart';
import 'cart_states.dart';

class CartCubit extends Cubit<CartState> {
  CartCubit() : super(CartInitial());
  static CartCubit get(context) => BlocProvider.of(context);

  double get totalPrice => cartItems2.fold(
    0.0,
    (sum, item) =>
        sum +
        ((item.product.discountedPrice != 0.0
                ? item.product.discountedPrice
                : item.product.salePrice) *
            item.quantity),
  );

  List<CartItemModel> cartItems2 = [];

  Future<void> fetchCartItems2() async {
    emit(CartLoading());
    try {
      final response = await DioHelper2.getData(url: '/showCart', token: token);
      final cartData = response?.data['data']['items'];
      print("Raw response: ${response?.data}");

      cartItems2 = List<CartItemModel>.from(
        cartData.map((item) => CartItemModel.fromJson(item)),
      );

      // Debugging output
      for (var item in cartItems2) {
        print("Product: ${item.product.name}, Quantity: ${item.quantity}");
      }

      if (!isClosed) emit(CartSuccess());
    } catch (e) {
      if (!isClosed) emit(CartError(e.toString()));
      print(e);
    }
  }

  Future<void> deleteFromCart({int? id}) async {
    emit(DeleteLoading());

    try {
      print('removing item with id: $id');

      final response = await DioHelper2.deleteData(
        url: "/deleteCartItem/$id",
        token: token,
      );

      dynamic responseData = response!.data;

      if (responseData is String) {
        responseData = jsonDecode(responseData);
      }

      if (responseData != null && responseData['status'] == true) {
        cartItems2.removeWhere((item) => item.id == id);
        emit(DeleteSuccess());
      } else {
        String errorMessage =
            responseData['message'] ?? 'Unknown error occurred';
        emit(DeleteError(errorMessage));
        print(errorMessage);
      }
    } catch (e) {
      emit(DeleteError('Network or server error: ${e.toString()}'));
      print(e);
    }
  }

  Future<void> editCart({int? id, int? quantity}) async {
    emit(EditLoading());

    try {
      final response = await DioHelper2.postData(
        url: "/updateCartItem/$id",
        token: token,
        data: {"quantity": quantity},
      );

      dynamic responseData = response!.data;
      if (responseData is String) {
        responseData = jsonDecode(responseData);
      }

      if (responseData['status'] == true && responseData['data'] != null) {
        final index = cartItems2.indexWhere((item) => item.id == id);
        if (index != -1) {
          cartItems2[index] = cartItems2[index].copyWith(quantity: quantity);
        }
        emit(EditSuccess());
      } else {
        emit(EditError(responseData['message'] ?? 'Unexpected error'));
      }
    } catch (e) {
      emit(EditError('Failed to save: ${e.toString()}'));
      print(e);
    }
  }

  Future<void> confirmCart() async {
    emit(ConfirmCartLoading());
    try {
      final response = await DioHelper2.getData(
        url: '/confirmCart',
        token: token,
      );

      print("Confirm Cart Response: ${response?.data}");

      if (!isClosed) {
        cartItems2.clear();
        emit(ConfirmCartSuccess());
      }
    } catch (e) {
      if (!isClosed) emit(ConfirmCartError(e.toString()));
      print(e);
    }
  }
}

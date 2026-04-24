import 'dart:convert';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../utils/constants.dart';
import '../../../utils/helpers/dio_helper2.dart';
import 'product_details_model.dart';
import 'product_details_states.dart';

class ProductDetailsCubit extends Cubit<ProductDetailsState> {
  ProductDetailsCubit() : super(ProductDetailsInitial());

  static ProductDetailsCubit get(context) => BlocProvider.of(context);

  ProductDetailsModel? productDetail;

  Future<void> fetchProductDetails(int id) async {
    emit(ProductDetailsLoading());
    try {
      final response = await DioHelper2.getData(
        url: '/showProduct/$id',
        token: token,
      );
      // print(response?.data);
      productDetail = ProductDetailsModel.fromJson(response?.data['data']);
      emit(ProductDetailsSuccess());
    } catch (e) {
      emit(ProductDetailsError(e.toString()));
    }
  }

  //image switcher
  int currentImageIndex = 0;

  void nextImage(int maxIndex) {
    if (currentImageIndex < maxIndex) {
      currentImageIndex++;
      emit(ImageSwitchState());
    }
  }

  void previousImage() {
    if (currentImageIndex > 0) {
      currentImageIndex--;
      emit(ImageSwitchState());
    }
  }

  void resetImageIndex() {
    currentImageIndex = 0;
    emit(ImageSwitchState());
  }

  void addToWishlist({int? id}) async {
    emit(ProductSaveLoading());

    try {
      final response = await DioHelper2.postData(
        url: "/add_save",
        token: token,
        data: {"product_id": id},
      );

      dynamic responseData = response!.data;
      if (responseData is String) {
        responseData = jsonDecode(responseData);
      }

      if (responseData['status'] == true && responseData['data'] != null) {
        final saveModel = SaveModel.fromJson(responseData['data']);
        emit(ProductSaveSuccess(saveModel));
      } else {
        emit(ProductSaveError(responseData['message'] ?? 'Unexpected error'));
      }
    } catch (e) {
      emit(ProductSaveError('Failed to save: ${e.toString()}'));
      print(e);
    }
  }

  void addToCart({int? id, int? quantity}) async {
    emit(AddToCartLoading());

    try {
      final response = await DioHelper2.postData(
        url: "/addCartItem/$id",
        token: token,
        data: {"quantity": quantity},
      );

      dynamic responseData = response!.data;
      if (responseData is String) {
        responseData = jsonDecode(responseData);
      }

      if (responseData['status'] == true && responseData['data'] != null) {
        emit(AddToCartSuccess());
      } else {
        emit(AddToCartError(responseData['message'] ?? 'Unexpected error'));
      }
    } catch (e) {
      emit(AddToCartError('Failed to save: ${e.toString()}'));
      print(e);
    }
  }
}

import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../utils/constants.dart';
import '../../../utils/helpers/dio_helper2.dart';
import '../product_details/product_details_model.dart';
import '../product_discover/products_model.dart';
import 'compare_products_states.dart';

class CompareProductsCubit extends Cubit<CompareProductsState> {
  CompareProductsCubit() : super(CompareProductsInitial());

  static CompareProductsCubit get(context) => BlocProvider.of(context);

  bool isFetchingMore = false;
  List<ProductModel> products = [];
  List<ProductModel> baseListProducts = [];
  int currentPageProduct = 1;
  int lastPageProduct = 1;
  String category = '';

  Future<void> fetchPaginatedProducts({
    bool isInitial = false,
    required String subcategory,
  }) async {
    category = subcategory;
    if (isFetchingMore) return;

    if (isInitial) {
      emit(LoadingState());
    } else {
      isFetchingMore = true;
      emit(LoadingMore());
    }

    try {
      // Construct query parameters
      final queryParams = {
        'type': 'product',
        'page': currentPageProduct,
        'subcategory': subcategory,
      };

      final response = await DioHelper2.getData(
        url: '/showAllProducts',
        query: queryParams,
        token: token,
      );

      final data = response?.data['data'];
      final List<dynamic> items = data['data'];
      lastPageProduct = data['last_page'];
      print(response?.data);
      final newProducts = List<ProductModel>.from(
        items.map((item) => ProductModel.fromJson(item)),
      );

      if (isInitial) {
        products = newProducts;
      } else {
        products.addAll(newProducts);
      }

      emit(ProductsSuccess());
    } catch (e) {
      emit(BrandsError(e.toString()));
      print(e);
    } finally {
      isFetchingMore = false;
    }
  }

  void goToPageProduct(int page) {
    if (page > 0 && page <= lastPageProduct && page != currentPageProduct) {
      currentPageProduct = page;
      emit(PageChangedState());
      fetchPaginatedProducts(isInitial: true, subcategory: category);
    }
  }

  //comparing
  ProductDetailsModel? product1;
  ProductDetailsModel? product2;

  Future<void> fetchBothProductDetails(int id1, int id2) async {
    emit(CompareProductsLoading());
    try {
      final response1 = await DioHelper2.getData(
        url: '/showProduct/$id1',
        token: token,
      );
      final response2 = await DioHelper2.getData(
        url: '/showProduct/$id2',
        token: token,
      );

      product1 = ProductDetailsModel.fromJson(response1?.data['data']);
      product2 = ProductDetailsModel.fromJson(response2?.data['data']);

      emit(CompareProductsSuccess());
    } catch (e) {
      emit(CompareProductsError(e.toString()));
    }
  }
}

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:final_project_user/modules/products/sales/sales_model.dart';
import '../../../utils/constants.dart';
import '../../../utils/helpers/dio_helper2.dart';
import 'sales_states.dart';

class SalesCubit extends Cubit<SalesState> {
  SalesCubit() : super(SalesInitial());

  static SalesCubit get(context) => BlocProvider.of(context);

  List<OfferSetModel> filteredSets = [];
  List<OfferProductModel> filteredList = [];

  int currentPage = 1;
  int currentPageSet = 1;
  int lastPage = 1;
  int lastPageSet = 1;
  bool isFetchingMore = false;

  Future<void> fetchPaginatedProducts({bool isInitial = false}) async {
    if (isFetchingMore) return;

    if (isInitial) {
      emit(LoadingState());
    } else {
      isFetchingMore = true;
      emit(LoadingMore());
    }

    try {
      final response = await DioHelper2.getData(
        url: '/get_all_sales',
        query: {
          'type': 'product',
          'page': currentPage,
        }, // uses value from cubit
        token: token,
      );

      final data = response?.data['data'];
      final List<dynamic> items = data['data'];
      lastPage = data['last_page'];
      print(currentPage); // should now reflect actual currentPage
      final newProducts = List<OfferProductModel>.from(
        items.map((item) => OfferProductModel.fromJson(item)),
      );

      if (isInitial) {
        filteredList = newProducts;
      } else {
        filteredList.addAll(newProducts);
      }

      emit(SalesSuccess());
    } catch (e) {
      emit(SalesError(e.toString()));
    } finally {
      isFetchingMore = false;
    }
  }

  Future<void> fetchPaginatedSets({bool isInitial = false}) async {
    if (isFetchingMore) return;

    if (isInitial) {
      emit(LoadingState());
    } else {
      isFetchingMore = true;
      emit(LoadingMore());
    }

    try {
      final response = await DioHelper2.getData(
        url: '/get_all_sales',
       
        query: {'type': 'preBuilt_set', 'page': currentPage},
        token: token,
      );

      final data = response?.data['data'];
      final List<dynamic> items = data['data'];
      lastPageSet = data['last_page'];
      print(lastPageSet);
      // print(response?.data);
      final newSets = List<OfferSetModel>.from(
        items.map((item) => OfferSetModel.fromJson(item)),
      );

      if (isInitial) {
        filteredSets = newSets;
      } else {
        filteredSets.addAll(newSets);
      }

      emit(SalesSuccess());
    } catch (e) {
      emit(SalesError(e.toString()));
    } finally {
      isFetchingMore = false;
    }
  }

  void fetchSales(String type) {
    if (type == "المنتجات") {
      fetchPaginatedProducts(isInitial: true);
    } else {
      // Keep sets logic as-is
      fetchPaginatedSets();
    }
  }

  

  void goToPageProduct(int page) {
    if (page > 0 && page <= lastPage && page != currentPage) {
      currentPage = page;
      emit(PageChangedState());
      fetchPaginatedProducts(isInitial: true);
    }
  }

  void goToPageSet(int page) {
    if (page > 0 && page <= lastPageSet && page != currentPage) {
      currentPage = page;
      emit(PageChangedState());
      fetchPaginatedSets(isInitial: true);
    }
  }

}

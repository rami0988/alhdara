import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../utils/constants.dart';
import '../../../utils/helpers/dio_helper2.dart';
import '../product_details/product_details_model.dart';
import '../product_discover/products_model.dart';
import 'compare_sets_states.dart';

class CompareSetsCubit extends Cubit<CompareSetsState> {
  CompareSetsCubit() : super(CompareSetsInitial());

  static CompareSetsCubit get(context) => BlocProvider.of(context);

  bool isFetchingMore = false;
  List<SetModel> sets = [];
  List<SetModel> baseListProducts = [];
  int currentPageSet = 1;
  int lastPageSet = 1;

  Future<void> fetchPaginatedSets({bool isInitial = false}) async {
    if (isFetchingMore) return;

    if (isInitial) {
      emit(LoadingState());
    } else {
      isFetchingMore = true;
      emit(LoadingMore());
    }

    try {
      // Construct query parameters
      final queryParams = {'type': 'preBuilt_set', 'page': currentPageSet};

      final response = await DioHelper2.getData(
        url: '/showAllProducts',
        query: queryParams,
        token: token,
      );

      final data = response?.data['data'];
      final List<dynamic> items = data['data'];
      lastPageSet = data['last_page'];
      print(response?.data);
      final newSets = List<SetModel>.from(
        items.map((item) => SetModel.fromJson(item)),
      );

      if (isInitial) {
        sets = newSets;
      } else {
        sets.addAll(newSets);
      }

      emit(SetsSuccess());
    } catch (e) {
      emit(SetsError(e.toString()));
      print(e);
    } finally {
      isFetchingMore = false;
    }
  }

  void goToPageSet(int page) {
    if (page > 0 && page <= lastPageSet && page != currentPageSet) {
      currentPageSet = page;
      emit(PageChangedState());
      fetchPaginatedSets(isInitial: true);
    }
  }

  //comparing
  ProductDetailsModel? set1;
  ProductDetailsModel? set2;

  Future<void> fetchBothSetDetails(int id1, int id2) async {
    emit(CompareSetsLoading());
    try {
      final response1 = await DioHelper2.getData(
        url: '/showProduct/$id1',
        token: token,
      );
      final response2 = await DioHelper2.getData(
        url: '/showProduct/$id2',
        token: token,
      );

      set1 = ProductDetailsModel.fromJson(response1?.data['data']);
      set2 = ProductDetailsModel.fromJson(response2?.data['data']);

      emit(CompareSetsSuccess());
    } catch (e) {
      emit(CompareSetsError(e.toString()));
    }
  }
}

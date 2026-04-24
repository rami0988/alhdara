import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../utils/constants.dart';
import '../../../utils/helpers/dio_helper2.dart';
import 'warranties_model.dart';
import 'warranties_states.dart';

class WarrantiesCubit extends Cubit<WarrantyState> {
  WarrantiesCubit() : super(WarrantyInitial());

  static WarrantiesCubit get(context) => BlocProvider.of(context);

  List<WarrantyAssignment> warranties = [];

  int currentPage = 1;
  int lastPage = 1;
  bool isFetchingMore = false;

  Future<void> fetchWarranties({bool isInitial = false}) async {
    if (isFetchingMore) return;

    if (isInitial) {
      emit(WarrantyLoadingState());
    } else {
      isFetchingMore = true;
      emit(LoadingMore());
    }

    try {
      final response = await DioHelper2.getData(
        url: '/showAllUserWarranties',
        query: {'page': currentPage}, // uses value from cubit
        token: token,
      );

      final data = response?.data['data'];
      final List<dynamic> items = data['data'];
      lastPage = data['last_page'];
      print(response?.data); // should now reflect actual currentPage

      print(currentPage); // should now reflect actual currentPage
      final newProducts = List<WarrantyAssignment>.from(
        items.map((item) => WarrantyAssignment.fromJson(item)),
      );

      if (isInitial) {
        warranties = newProducts;
      } else {
        warranties.addAll(newProducts);
      }

      emit(WarrantySuccess());
    } catch (e) {
      emit(WarrantyError(e.toString()));
    } finally {
      isFetchingMore = false;
    }
  }

  void loadNextPage(String type) {
    if (currentPage < lastPage && !isFetchingMore) {
      currentPage++;
      fetchWarranties(isInitial: false);
    }
  }

  void goToPage(int page) {
    if (page > 0 && page <= lastPage && page != currentPage) {
      currentPage = page;
      emit(PageChangedState());
      fetchWarranties(isInitial: true);
    }
  }
}

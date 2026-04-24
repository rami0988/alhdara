import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../utils/constants.dart';
import '../../../utils/helpers/dio_helper2.dart';
import 'bills_model.dart';
import 'bills_states.dart';

class BillsCubit extends Cubit<BillsState> {
  BillsCubit() : super(BillsInitial());

  static BillsCubit get(context) => BlocProvider.of(context);

  int currentPage = 1;
  int lastPage = 1;
  bool isFetchingMore = false;
  List<BillsModel> bills = [];

  Future<void> fetchPaginatedBills({
    bool isInitial = false,
    String? status,
    String? userId,
  }) async {
    if (isFetchingMore && !isInitial) return;

    if (isInitial) {
      emit(BillsLoadingState());
    } else {
      isFetchingMore = true;
      emit(LoadingMore());
    }

    try {
      final queryParams = <String, dynamic>{
        'page': currentPage,
        if (status != null) 'status': status,
        if (userId != null) 'user_id': userId,
      };

      final response = await DioHelper2.getData(
        url:
            '/showAllBills', // Fixed URL - should be /showAllBills not /showAllOrder
        query: queryParams,
        token: token,
      );

      final data = response?.data['data'];
      final List<dynamic> items = data['data'];
      lastPage = data['last_page'];

      final newBills = List<BillsModel>.from(
        items.map((item) => BillsModel.fromJson(item)),
      );

      if (isInitial) {
        bills = newBills;
      } else {
        bills.addAll(newBills);
      }

      print('Bills fetched: ${bills.length}');
      print(response?.data);
      emit(BillsSuccess());
    } catch (e) {
      emit(BillsError(e.toString()));
      print('Error fetching bills: $e');
    } finally {
      isFetchingMore = false;
    }
  }

  void loadNextPage() {
    if (currentPage < lastPage && !isFetchingMore) {
      currentPage++;
      fetchPaginatedBills(isInitial: false);
    }
  }

  void goToPage(int page, String? type) {
    if (page > 0 && page <= lastPage && page != currentPage) {
      currentPage = page;
      fetchPaginatedBills(isInitial: true);
    }
  }
}

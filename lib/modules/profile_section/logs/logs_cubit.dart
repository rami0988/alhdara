import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../utils/constants.dart';
import '../../../utils/helpers/dio_helper2.dart';
import 'logs_model.dart';
import 'logs_states.dart';

class LogsCubit extends Cubit<LogsState> {
  LogsCubit() : super(LogsInitial());

  static LogsCubit get(context) => BlocProvider.of(context);

  // get logs
  List<LogsModel> logs = [];
  //
  int currentPage = 1;
  int lastPage = 1;
  bool isFetchingMore = false;
  //
  Future<void> fetchLogs({bool isInitial = false}) async {
    if (isFetchingMore) return;

    if (isInitial) {
      emit(LogsLoading());
    } else {
      isFetchingMore = true;
      emit(LoadingMore());
    }

    try {
      final response = await DioHelper2.getData(
        url: '/show_all_logs?per_page=1',
        query: {'page': currentPage}, // uses value from cubit
        token: token,
      );

      final data = response?.data['data'];
      final List<dynamic> items = data['data'];
      lastPage = data['last_page'];
      print(currentPage); // should now reflect actual currentPage
      final newProducts = List<LogsModel>.from(
        items.map((item) => LogsModel.fromJson(item)),
      );

      if (isInitial) {
        logs = newProducts;
      } else {
        logs.addAll(newProducts);
      }

      emit(LogsSuccess());
    } catch (e) {
      emit(LogsError(e.toString()));
    } finally {
      isFetchingMore = false;
    }
  }

  void goToPage(int page) {
    if (page > 0 && page <= lastPage && page != currentPage) {
      currentPage = page;
      emit(PageChangedState());
      fetchLogs(isInitial: true);
    }
  }
}

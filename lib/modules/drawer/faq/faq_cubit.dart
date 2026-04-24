import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../utils/constants.dart';
import '../../../utils/helpers/dio_helper2.dart';
import 'faq_model.dart';
import 'faq_states.dart';

class FaqCubit extends Cubit<FaqStates> {
  FaqCubit() : super(FaqInitial());

  static FaqCubit get(context) => BlocProvider.of(context);

  List<FaqItem> faqItems = [];

  int? expandedId;

  int currentPage = 1;
  int lastPage = 1;
  bool isFetchingMore = false;

  Future<void> fetchQuestions({bool isInitial = false}) async {
    if (isFetchingMore) return;

    if (isInitial) {
      emit(FaqLoading());
    } else {
      isFetchingMore = true;
      emit(FaqLoadingMore());
    }

    try {
      final response = await DioHelper2.getData(
        url: '/get_all_faq',
        query: {'page': currentPage},
        token: token,
      );

      final questionData = response?.data['data']['data'];
      lastPage = response?.data['data']['last_page'];
      final newQuestions = List<FaqItem>.from(
        questionData.map((item) => FaqItem.fromJson(item)),
      );

      if (isInitial) {
        faqItems = newQuestions;
      } else {
        faqItems.addAll(newQuestions);
      }

      if (!isClosed) emit(FaqSuccess());
    } catch (e) {
      if (!isClosed) emit(FaqError(e.toString()));
      print(e);
    } finally {
      isFetchingMore = false;
    }
  }

  void loadNextPage() {
    if (currentPage < lastPage && !isFetchingMore) {
      currentPage++;
      fetchQuestions(isInitial: false);
    }
  }

  void goToPage(int page, [String? type]) {
    if (page > 0 && page <= lastPage && page != currentPage) {
      currentPage = page;
      emit(PageChangedState());
      fetchQuestions(isInitial: true);
    }
  }

  void toggleItemById(int id) {
    if (expandedId == id) {
      expandedId = null; // collapse if already expanded
    } else {
      expandedId = id;
    }
    emit(FaqUpdated());
  }
}

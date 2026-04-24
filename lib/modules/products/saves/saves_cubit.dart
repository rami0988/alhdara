import 'dart:convert';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../utils/constants.dart';
import '../../../utils/helpers/dio_helper2.dart';
import 'saves_model.dart';
import 'saves_states.dart';

class SavesCubit extends Cubit<SavesState> {
  SavesCubit() : super(SavesInitial());

  static SavesCubit get(context) => BlocProvider.of(context);


  List<SavedProductModel> products = [];

  List<SavedSetModel> sets = [];

  bool showtext1 = true; // default view is Products

  void toggleView(bool istext1) async {
    showtext1 = istext1;

    if (istext1 && products.isEmpty) {
      await fetchProducts();
    } else if (!istext1 && sets.isEmpty) {
      await fetchSets();
    }

    emit(ViewToggledState());
  }

Future<void> fetchProducts() async {
  emit(SavesLoading());

  try {
    final response = await DioHelper2.getData(
      url: '/get_all_saves',
      query: {'type': 'product'},
      token: token,
    );

    final outerData = response?.data['data'];

    products = outerData
        .map<SavedProductModel>((item) => SavedProductModel.fromJson(item))
        .toList();

    if (!isClosed) emit(SavesSuccess());
  } catch (e) {
    if (!isClosed) emit(SavesError(e.toString()));
    print(e);
  }
}

Future<void> fetchSets() async {
  emit(SavedSetsLoading());
  try {
    final response = await DioHelper2.getData(
      url: '/get_all_saves',
      query: {'type': 'preBuilt_set'},
      token: token,
    );
    final outerData = response?.data['data'];
    print('outerDatasets: $outerData');

    sets = outerData
        .map<SavedSetModel>((item) => SavedSetModel.fromJson(item))
        .toList();

    if (!isClosed) emit(SavedSetsSuccess());
  } catch (e) {
    if (!isClosed) emit(SavedSetsError(e.toString()));
    print(e);
  }
}
//this function was just a void function
  Future <void> deleteFromWishlist({int? id}) async {
    emit(DeleteLoading());

    try {
      print('Deleting item with id: $id');

      final response = await DioHelper2.deleteData(
        url: "/delete_save/$id",
        token: token,
      );

      if (response == null) {
        emit(DeleteError('No response received from server'));
        return;
      }

      dynamic responseData = response.data;

      if (responseData is String) {
        try {
          responseData = jsonDecode(responseData);
        } catch (e) {
          emit(DeleteError('Invalid response format'));
          return;
        }
      }

      if (responseData['status'] == true) {
        // ✅ No removal here!
        emit(DeleteSuccess());
      } else {
        String errorMessage =
            responseData['message'] ?? 'Unknown error occurred';
        emit(DeleteError(errorMessage));
      }
    } catch (e) {
      emit(DeleteError('Network or server error: ${e.toString()}'));
    }
  }
}
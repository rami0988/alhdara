import 'dart:convert';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../utils/constants.dart';
import '../../../utils/helpers/dio_helper2.dart';
import 'requested_workshops_model.dart';
import 'requested_workshops_states.dart';

class RequestedWorkshopsCubit extends Cubit<RequestedWorkshopsState> {
  RequestedWorkshopsCubit() : super(InitialState());

  static RequestedWorkshopsCubit get(context) => BlocProvider.of(context);

  List<WorkshopModel> workshops = [];
  List<bool> expanded = []; // Add this for tracking expanded state

  Future<void> fetchWorkshops() async {
    emit(LoadingState());
    try {
      final response = await DioHelper2.getData(
        url: '/show_all_workshop_requests',
        token: token,
      );
      final cartData = response?.data['data'];

      workshops = List<WorkshopModel>.from(
        cartData.map((item) => WorkshopModel.fromJson(item)),
      );

      // Initialize expanded state for all workshops
      expanded = List<bool>.filled(workshops.length, false);

      emit(SuccessState());
    } catch (e) {
      emit(ErrorState(e.toString()));
      print(e);
    }
  }

  // Add method to toggle workshop item expansion
  void toggleWorkshopItem(int index) {
    if (index >= 0 && index < expanded.length) {
      expanded[index] = !expanded[index];
      emit(WorkshopItemToggled()); // You'll need to define this state
    }
  }

  // Fix: Improved delete method with better state management
  Future<void> deleteWorkshopRequest({int? id}) async {
    if (id == null) {
      emit(DeleteError('Invalid workshop ID'));
      return;
    }

    emit(DeleteLoading());

    try {
      print('Removing item with id: $id');

      final response = await DioHelper2.deleteData(
        url: "/delete_workshop_request/$id",
        token: token,
      );

      dynamic responseData = response?.data;

      if (responseData is String) {
        responseData = jsonDecode(responseData);
      }

      if (responseData != null && responseData['status'] == true) {
        // Remove from local list and update expanded list
        int removedIndex = workshops.indexWhere((item) => item.id == id);
        if (removedIndex != -1) {
          workshops.removeAt(removedIndex);
          expanded.removeAt(removedIndex);
        }
        emit(DeleteSuccess());
      } else {
        String errorMessage =
            responseData?['message'] ?? 'Unknown error occurred';
        emit(DeleteError(errorMessage));
      }
    } catch (e) {
      emit(DeleteError('Network or server error: ${e.toString()}'));
      print('Delete error: $e');
    }
  }
}

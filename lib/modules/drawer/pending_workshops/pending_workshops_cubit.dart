import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../utils/helpers/dio_helper.dart';
import 'pending_workshops_model.dart';
import 'pending_workshops_states.dart';

class PendingWorkshopsCubit extends Cubit<PendingWorkshopsState> {
  PendingWorkshopsCubit() : super(PendingWorkshopsInitialState());
  static PendingWorkshopsCubit get(context) => BlocProvider.of(context);

  List<TaskModel> tasks = [];

  void getTasks(BuildContext context) async {
    emit(PendingWorkshopsLoadingState());
    try {
      final response = await DioHelper.getData(url: '/tasks');
      final data = response!.data;

      tasks = [TaskModel.fromJson(data)];
      emit(PendingWorkshopsSuccessState());

      if (tasks.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('New Task Assigned. Tap to view your task.'),
            duration: Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      emit(PendingWorkshopsErrorState(e.toString()));
    }
  }
}

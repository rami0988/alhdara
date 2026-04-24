import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../resources/color_manager.dart';
import '../../../resources/font_manager.dart';
import '../../../resources/style_manager.dart';
import '../../../resources/values_manager.dart';
import '../../../widgets/widgets.dart';
import '../qr_scan/view.dart';
import '../task_details/task_details_view.dart';
import 'pending_workshops_cubit.dart';
import 'pending_workshops_model.dart';
import 'pending_workshops_states.dart';

class PendingWorkshopsView extends StatelessWidget {
  const PendingWorkshopsView({super.key});
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => PendingWorkshopsCubit()..getTasks(context),
      child: BlocConsumer<PendingWorkshopsCubit, PendingWorkshopsState>(
        listener: (context, state) {
          if (state is PendingWorkshopsErrorState) {
            showToast(text: state.error, state: ToastStates.ERROR);
          }
        },
        builder: (context, state) {
          final cubit = PendingWorkshopsCubit.get(context);
          return Scaffold(
            floatingActionButton: FloatingActionButton(
              onPressed: () {
                navigateTo(context, QrScannerView());
              },
              child: Icon(Icons.qr_code),
            ),
            body:
                state is PendingWorkshopsLoadingState
                    ? const Center(child: CircularProgressIndicator())
                    : SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Column(
                          children:
                              cubit.tasks
                                  .map(
                                    // (task) => _ExpandableTaskItem(task: task),
                                    (task) => taskItem(context, task),
                                  )
                                  .toList(),
                        ),
                      ),
                    ),
          );
        },
      ),
    );
  }
}

Future<void> showInputDialog(BuildContext context) async {
  TextEditingController textController = TextEditingController();

  return showDialog(
    context: context,
    builder: (BuildContext dialogContext) {
      return AlertDialog(
        title: const Text("Enter Maintenance Details"),
        content: TextField(
          controller: textController,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: "Write the maintenance note to be stored in NFC...",
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text(
              "Cancel",
              style: TextStyle(color: ColorManager.blue),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
            },
            child: const Text(
              "Write to NFC",
              style: TextStyle(color: ColorManager.blue),
            ),
          ),
        ],
      );
    },
  );
}

Widget taskItem(context, TaskModel task) {
  return InkWell(
    onTap: () {
      navigateTo(context, TaskDetailsView(task: task));
    },
    child: Card(
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.symmetric(
          horizontal: AppMargin.m16,
          vertical: AppMargin.m8,
        ),
        padding: const EdgeInsets.all(AppPadding.p10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppSize.s20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Task ID: ${task.taskId}",
              style: getSemiBoldStyle(
                color: ColorManager.black,
                fontSize: FontSize.s16,
              ),
            ),
            Text(
              "Type: ${task.taskType}",
              style: getMediumStyle(color: ColorManager.grey),
            ),
            Text(
              "Status: ${task.taskStatus}",
              style: getMediumStyle(color: statusColor(task.taskStatus)),
            ),
          ],
        ),
      ),
    ),
  );
}

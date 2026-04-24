import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:final_project_user/widgets/filler_widgets.dart';
import '../../../resources/color_manager.dart';
import '../../../widgets/widgets.dart';
import '../edit_workshop/edit_workshop_view.dart';
import 'requested_workshops_cubit.dart';
import 'requested_workshops_states.dart';

class RequestedWorkshopsView extends StatelessWidget {
  const RequestedWorkshopsView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => RequestedWorkshopsCubit()..fetchWorkshops(),
      child: BlocConsumer<RequestedWorkshopsCubit, RequestedWorkshopsState>(
        listener: (context, state) {
          if (state is SuccessState) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('تم تأكيد الطلب بنجاح'),
                duration: Duration(seconds: 2),
              ),
            );
          } else if (state is ErrorState) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('فشل تأكيد الطلب'),
                duration: Duration(seconds: 2),
              ),
            );
          }
        },
        builder: (context, state) {
          final cubit = RequestedWorkshopsCubit.get(context);
          return Scaffold(
            appBar: AppBar(title: const Text(""), centerTitle: true),
            body: Expanded(
              child: workshopBuilder(
                cubit.workshops,
                cubit,
                context,
                state,
                // Pass a callback to handle navigation to edit page
                onEditWorkshop: (workshop) async {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder:
                          (context) => EditWorkshopView(
                            id: workshop.id,
                            type: workshop.type,
                            request_date: workshop.requestDate.toString(),
                            reason: workshop.reason,
                            selectedLocation: workshop.location,
                          ),
                    ),
                  );

                  // If edit was successful, refresh the list
                  if (result == true) {
                    cubit.fetchWorkshops();
                  }
                },
              ),
            ),
          );
        },
      ),
    );
  }
}

Widget workshopItem(
  workshop,
  context,
  cubit,
  int index, {
  Function(dynamic)? onEditWorkshop,
}) {
  final isExpanded = cubit.expanded[index];

  return InkWell(
    onTap: () {
      if (workshop.status == "pending") {
        if (onEditWorkshop != null) {
          onEditWorkshop(workshop);
        } else {
          navigateTo(
            context,
            EditWorkshopView(
              id: workshop.id,
              type: workshop.type,
              reason: workshop.reason,
              request_date: workshop.requestDate.toString(),
              selectedLocation: workshop.location,
            ),
          );
        }
      }
    },
    borderRadius: BorderRadius.circular(20),
    child: Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  IconButton(
                    icon: Icon(
                      isExpanded
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_down,
                    ),
                    onPressed: () => cubit.toggleWorkshopItem(index),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Row(
                      children: [
                        Text(
                          workshop.type == "maintenance"
                              ? "صيانة"
                              : workshop.type == "installation"
                              ? "تركيب"
                              : workshop.type == "cleaning"
                              ? "تنظيف"
                              : workshop.type == "inspection"
                              ? "كشف"
                              : "unknown",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const Spacer(),
                        // Status badge
                        workshop.status == "pending"
                            ? highlightedText(
                              '${workshop.status}',
                              ColorManager.yellow,
                              Colors.white,
                            )
                            : workshop.status == "approved"
                            ? highlightedText(
                              '${workshop.status}',
                              ColorManager.blue,
                              Colors.white,
                            )
                            : workshop.status == "rejected"
                            ? highlightedText(
                              '${workshop.status}',
                              Colors.red,
                              Colors.white,
                            )
                            : workshop.status == "done"
                            ? highlightedText(
                              '${workshop.status}',
                              Colors.green,
                              Colors.white,
                            )
                            : highlightedText(
                              '${workshop.status}',
                              ColorManager.greyTransparent,
                              Colors.white,
                            ),
                      ],
                    ),
                  ),
                ],
              ),

              if (isExpanded) ...[
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('المعرف: ${workshop.id}'),
                      const SizedBox(height: 4),
                      Text('الموقع: ${workshop.location}'),
                      const SizedBox(height: 4),
                      Text('الوصف: ${workshop.reason}'),
                      const SizedBox(height: 4),
                      Text(
                        'تاريخ الطلب: ${workshop.requestDate.toString().split(' ')[0]}',
                      ),
                      const SizedBox(height: 4),
                      Text('الطلبات المتبقية: ${workshop.requestsAhead}'),
                      const SizedBox(height: 4),
                      Text('ترتيب الطلب: ${workshop.queueOrder}'),
                      const SizedBox(height: 4),
                      Text('إجمالي الطلبات: ${workshop.totalRequests}'),

                      if (workshop.rejectionReason != null &&
                          workshop.rejectionReason!.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          'سبب الرفض: ${workshop.rejectionReason}',
                          style: const TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],

                      const SizedBox(height: 8),

                      // Only the delete button remains
                      if (workshop.status == "pending")
                        Center(
                          child: ElevatedButton.icon(
                            onPressed:
                                () => showConfirmationDialog(
                                  context: context,
                                  title: 'تأكيد الحذف',
                                  message:
                                      'هل أنت متأكد أنك تريد إزالة هذا العنصر؟',
                                  onConfirm:
                                      () => cubit.deleteWorkshopRequest(
                                        id: workshop.id,
                                      ),
                                ),
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              size: 16,
                            ),
                            label: const Text('حذف'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color.fromARGB(
                                255,
                                234,
                                102,
                                93,
                              ),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],

              const Divider(
                color: ColorManager.greyTransparent,
                indent: 10,
                endIndent: 10,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

Widget workshopBuilder(
  workshops,
  cubit,
  context,
  state, {
  Function(dynamic)? onEditWorkshop,
}) {
  return state is LoadingState
      ? productsLoadingShimmer(context)
      : ListView.builder(
        itemCount: workshops.length,
        itemBuilder: (context, index) {
          return workshopItem(
            workshops[index],
            context,
            cubit,
            index, // Pass the index
            onEditWorkshop: onEditWorkshop,
          );
        },
      );
}

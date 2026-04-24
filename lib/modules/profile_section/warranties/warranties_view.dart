import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../widgets/widgets.dart';
import '../../products/product_discover/products_view.dart';
import '../warranty_details/warranty_details_view.dart';
import 'warranties_cubit.dart';
import 'warranties_states.dart';

class WarrantiesView extends StatelessWidget {
  const WarrantiesView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => WarrantiesCubit()..fetchWarranties(),
      child: BlocBuilder<WarrantiesCubit, WarrantyState>(
        builder: (context, state) {
          final cubit = WarrantiesCubit.get(context);
          return Scaffold(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            appBar: myAppBar(context, 'title', false),
            body: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 12,
              ),
              child: Column(
                children: [
                  Expanded(
                    child: paginatedListBuilder(
                      context,
                      cubit,
                      state,
                      cubit.warranties,
                      (context, item) =>
                          warrantyAssignmentCard(context, cubit, state, item),
                      cubit.currentPage,
                      cubit.lastPage,
                      cubit.goToPage,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

Widget warrantyAssignmentCard(BuildContext context, cubit, state, warranty) {
  return InkWell(
    onTap: () {
      navigateTo(context, WarrantyDetailsPage(warranty: warranty));
    },
    child: Card(
      margin: const EdgeInsets.all(12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            sectionTitle("المنتج"),
            infoRow("الاسم", warranty.orderItem.product.name),
            infoRow("الرقم التسلسلي", warranty.orderItem.product.serialNumber),
            infoRow("السعر", '${warranty.orderItem.product.salePrice}\$'),
            infoRow("السعة", '${warranty.orderItem.product.capacity}w'),
            const SizedBox(height: 16),
            sectionTitle("الضمان"),
            infoRow(
              "المدة (بالسنوات)",
              warranty.warranty.durationYears.toString(),
            ),
            infoRow("الشروط", warranty.warranty.terms),
            infoRow("تاريخ البدء", warranty.startDate),
            infoRow("تاريخ الانتهاء", warranty.endDate),
          ],
        ),
      ),
    ),
  );
}

Widget sectionTitle(String text) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(
      text,
      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
    ),
  );
}

Widget infoRow(String label, String value) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(
      children: [
        Expanded(
          flex: 3,
          child: Text(
            "$label:",
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
        ),
        Expanded(flex: 5, child: Text(value)),
      ],
    ),
  );
}

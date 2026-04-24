import 'package:flutter/material.dart';
import '../warranties/warranties_model.dart';

class WarrantyDetailsPage extends StatelessWidget {
  final WarrantyAssignment warranty;

  const WarrantyDetailsPage({Key? key, required this.warranty})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('تفاصيل الضمان')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 4,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                sectionTitle("المنتج"),
                infoRow("الاسم", warranty.orderItem.product.name),
                infoRow(
                  "الرقم التسلسلي",
                  warranty.orderItem.product.serialNumber,
                ),
                infoRow("السعر", warranty.orderItem.product.salePrice),
                infoRow("السعة", warranty.orderItem.product.capacity),

                if (warranty
                    .orderItem
                    .product
                    .dynamicAttributes
                    .isNotEmpty) ...[
                  const SizedBox(height: 12),
                  sectionTitle("الخصائص الديناميكية"),
                  ...warranty.orderItem.product.dynamicAttributes.entries.map((
                    entry,
                  ) {
                    return infoRow(entry.key, entry.value.toString());
                  }),
                ],

                const SizedBox(height: 16),
                sectionTitle("الضمان"),
                infoRow(
                  "المدة (بالسنوات)",
                  warranty.warranty.durationYears.toString(),
                ),
                infoRow("الشروط", warranty.warranty.terms),
                infoRow("تاريخ البدء", warranty.startDate),
                infoRow("تاريخ الانتهاء", warranty.endDate),

                const SizedBox(height: 16),
                sectionTitle("معلومات الطلب"),
                infoRow("الكمية", warranty.orderItem.quantity.toString()),

                const SizedBox(height: 16),
                infoRow("الحالة", warranty.status),
              ],
            ),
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
}

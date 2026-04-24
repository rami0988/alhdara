import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'logs_model.dart';

class LogDetailsView extends StatelessWidget {
  final LogsModel log;

  const LogDetailsView({super.key, required this.log});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('تفاصيل السجل')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionTitle('🛠 معلومات الورشة'),
            _infoRow('الاسم', log.workshopSchedule.workshop.name),
            _infoRow('الحالة', log.workshopSchedule.status),
            _infoRow(
              'تاريخ الورشة',
              DateFormat(
                'yyyy-MM-dd',
              ).format(log.workshopSchedule.scheduledDate),
            ),

            _sectionTitle('📋 الطلب'),
            _infoRow('الموقع', log.workshopSchedule.request.location),
            _infoRow('السبب', log.workshopSchedule.request.reason),
            _infoRow('المستخدم', log.workshopSchedule.request.user.name),

            _sectionTitle('👥 الأعضاء'),
            ...log.members.map((m) => _infoRow(m.type, m.name)),

            _sectionTitle('💵 الفاتورة'),
            _infoRow('طريقة الدفع', log.bill.paymentMethod),
            _infoRow('المبلغ الإجمالي', log.bill.totalPrice),

            _sectionTitle('🕒 معلومات إضافية'),
            _infoRow('الموافقة', log.userApproval ? 'نعم' : 'لا'),
            _infoRow('مدة الورشة', log.durationFormatted),
            _infoRow('الحالة المالية', log.paymentStatus),
            _infoRow(
              'تاريخ الدفع',
              DateFormat('yyyy-MM-dd HH:mm').format(log.paidAt),
            ),
            _infoRow(
              'أنشئت في',
              DateFormat('yyyy-MM-dd HH:mm').format(log.createdAt),
            ),
            _infoRow(
              'تم التحديث في',
              DateFormat('yyyy-MM-dd HH:mm').format(log.updatedAt),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) => Padding(
    padding: const EdgeInsets.only(top: 20, bottom: 8),
    child: Text(
      title,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
    ),
  );

  Widget _infoRow(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Text(
            '$label:',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        Expanded(flex: 3, child: Text(value)),
      ],
    ),
  );
}

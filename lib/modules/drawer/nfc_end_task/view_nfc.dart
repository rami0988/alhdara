



import 'dart:convert';
import 'package:final_project_user/modules/drawer/nfc_end_task/cubit_nfc.dart';
import 'package:final_project_user/modules/drawer/nfc_end_task/states_nfc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:nfc_manager/nfc_manager.dart';

import '../../../resources/color_manager.dart';

class NfcReaderView extends StatelessWidget {
  const NfcReaderView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => NfcReadCubit(),
      child: const NfcReaderBody(),
    );
  }
}

class NfcReaderBody extends StatefulWidget {
  const NfcReaderBody({super.key});

  @override
  State<NfcReaderBody> createState() => _NfcReaderBodyState();
}

class _NfcReaderBodyState extends State<NfcReaderBody> {
  bool _isRead = false;
  bool _workshopFinished = false;
  int? _currentWorkshopId;
  final bool _testingMode = false;

  @override
  void initState() {
    super.initState();
    if (_testingMode) {
      print("DEBUG: Testing mode enabled - loading sample JSON data");
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _loadTestData();
      });
    } else {
      _startNfcSession();
    }
  }

  @override
  void dispose() {
    if (!_testingMode) {
      NfcManager.instance.stopSession();
    }
    super.dispose();
  }

  void _loadTestData() {
    print("DEBUG: Loading test data...");
    setState(() {
      _isRead = true;
    });

    final String testJsonString = json.encode({
      "task_id": 1,
      "workshop_id": 2,
      "completion_timestamp": "2025-08-13T22:45:41.617994",
      "completed_by_members": [
        {
          "id": 16,
          "name": "Employee 16",
          "email": "employee16@example.com",
          "number": "0933000016",
          "type": "maintenance",
          "status": "absent",
          "in_workshop": true,
          "created_at": "2025-07-17T19:45:19.000Z",
          "updated_at": "2025-08-01T14:13:17.000Z",
          "pivot": {"workshop_id": 2, "employee_id": 16}
        }
      ],
      "repaired_items": [],
      "total_repair_cost": 0.0,
      "additional_notes": "تم تصليح اللوح",
      "summary": {
        "total_members_involved": 1,
        "total_items_repaired": 0,
        "total_cost": 0.0,
        "workshop_details": {
          "id": 2,
          "name": "Workshop jennifer",
          "type": "maintenance",
          "status": "completed"
        }
      }
    });
    print("DEBUG: Test JSON string: $testJsonString");
    context.read<NfcReadCubit>().parseReadData(testJsonString);
  }

  Future<void> _startNfcSession() async {
    bool isAvailable = await NfcManager.instance.isAvailable();
    if (!isAvailable) {
      context.read<NfcReadCubit>().error("NFC غير متوفر على هذا الجهاز");
      return;
    }

    NfcManager.instance.startSession(
      onDiscovered: (NfcTag tag) async {
        if (_isRead) return;

        try {
          final ndef = Ndef.from(tag);
          if (ndef == null) {
            throw Exception("البطاقة غير متوافقة مع NDEF");
          }

          NdefMessage? message = ndef.cachedMessage;
          if (message == null) {
            message = await ndef.read();
          }

          if (message.records.isEmpty) {
            throw Exception("لا توجد بيانات NDEF");
          }

          final record = message.records.first;
          String raw;
          try {
            final langLen = record.payload[0] & 0x3F;
            raw = utf8.decode(record.payload.sublist(1 + langLen));
          } catch (e) {
            raw = utf8.decode(record.payload);
          }

          _isRead = true;
          context.read<NfcReadCubit>().parseReadData(raw);
        } catch (e) {
          _isRead = true;
          context.read<NfcReadCubit>().error("خطأ في قراءة NFC: $e");
        }
      },
    );
  }

  void _showRatingDialog() {
    if (_currentWorkshopId == null) return;

    double tempRating = 3.0;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: const Text('قيم الورشة'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('كيف كانت تجربتك مع هذه الورشة؟'),
              const SizedBox(height: 16),
              RatingBar.builder(
                initialRating: tempRating,
                minRating: 1,
                direction: Axis.horizontal,
                allowHalfRating: false,
                itemSize: 40,
                itemPadding: const EdgeInsets.symmetric(horizontal: 4.0),
                itemBuilder: (context, _) => const Icon(Icons.star, color: Colors.amber),
                onRatingUpdate: (rating) {
                  tempRating = rating;
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              child: const Text('تخطي'),
              onPressed: () {
                Navigator.of(context).pop();
                _showGoHomeButton();
              },
            ),
            ElevatedButton(
              child: const Text('إرسال التقييم'),
              onPressed: () {
                Navigator.of(context).pop();
                context.read<NfcReadCubit>().rate(
                      id: _currentWorkshopId!,
                      rating: tempRating.toInt(),
                    );
              },
            ),
          ],
        );
      },
    );
  }

  void _showGoHomeButton() {
    setState(() {
      _workshopFinished = true;
    });
  }

  void _navigateToHome() {
    Navigator.of(context).pushNamedAndRemoveUntil(
      '/home',
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_forward, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "ماسح NFC",
          style: TextStyle(color: Colors.black, fontSize: 18),
        ),
        centerTitle: true,
      ),
      body: BlocConsumer<NfcReadCubit, NfcReadState>(
        listener: (context, state) {
          if (state is EndWorkshopSuccess) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _showRatingDialog();
            });
          } else if (state is RateWorkshopSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('شكراً لك على التقييم!'),
                backgroundColor: Colors.green,
              ),
            );
            _showGoHomeButton();
          } else if (state is RateWorkshopError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('خطأ في إرسال التقييم: ${state.message}'),
                backgroundColor: Colors.red,
              ),
            );
            _showGoHomeButton();
          }
        },
        builder: (context, state) {
          print("DEBUG: Current state: ${state.runtimeType}");
          return Column(
            children: [
              if (_testingMode || _isRead)
                Container(
                  height: 8,
                  margin: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade200,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: _isRead ? 1.0 : 0.5,
                    child: Container(
                      decoration: BoxDecoration(
                        color: ColorManager.success,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ),
              Expanded(
                child: _buildReadResult(state),
              ),
              if (_isRead || _testingMode)
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      if (_workshopFinished)
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _navigateToHome,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            child: const Text(
                              "العودة للرئيسية",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        )
                      else if (state is NfcReadSuccess && !_workshopFinished)
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () => _finishWorkshop(context, state.data),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            child: const Text(
                              "إنهاء الورشة",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      if (!_workshopFinished) ...[
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () {
                              print("DEBUG: Resetting NFC reader...");
                              setState(() {
                                _isRead = false;
                                _workshopFinished = false;
                                _currentWorkshopId = null;
                              });
                              context.read<NfcReadCubit>().reset();
                              if (!_testingMode) {
                                _startNfcSession();
                              } else {
                                _loadTestData();
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.teal,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            child: Text(
                              _testingMode
                                  ? "إعادة تحميل البيانات التجريبية"
                                  : "قراءة مرة أخرى",
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  void _finishWorkshop(BuildContext context, Map<String, dynamic> data) {
    print("DEBUG: Finish workshop button pressed");
    print("DEBUG: Workshop data: $data");

    try {
      final int workshopId = data['task_id'] ?? 0;
      final List members =
          (data['completed_by_members'] as List?)
              ?.map((member) => member['id'])
              .toList() ??
          [];
      final List orderItems =
          (data['repaired_items'] as List?)
              ?.map((item) => item['order_item']?['id'])
              .toList() ??
          [];
      final List costPerItem =
          (data['repaired_items'] as List?)
              ?.map((item) => item['repair_cost'])
              .toList() ??
          [];
      final String note = data['additional_notes']?.toString() ?? '';

      print("DEBUG: Extracted parameters:");
      print("  Workshop ID: $workshopId");
      print("  Members: $members");
      print("  Order Items: $orderItems");
      print("  Cost Per Item: $costPerItem");
      print("  Note: $note");

      _currentWorkshopId = data['workshop_id'] ?? workshopId;
      print("DEBUG: Workshop ID for rating: $_currentWorkshopId");

      if (workshopId == 0) {
        print("ERROR: Invalid workshop ID");
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("خطأ: معرف الورشة غير صالح"),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      if (members.isEmpty) {
        print("ERROR: No members found");
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("خطأ: لا يوجد أعضاء في الورشة"),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      print("DEBUG: Calling finishWorkshop function...");
      context.read<NfcReadCubit>().finishWorkshop(
            workshopId,
            members,
            orderItems,
            costPerItem,
            note,
          );
    } catch (e) {
      print("ERROR: Exception while processing workshop data: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("خطأ في معالجة البيانات: ${e.toString()}"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _buildReadResult(NfcReadState state) {
    print("DEBUG: Building read result for state: ${state.runtimeType}");

    if (state is NfcInitial) {
      if (_testingMode) {
        return const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text("جاري تحميل البيانات التجريبية..."),
            ],
          ),
        );
      }
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(40),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.blue.shade50,
                border: Border.all(color: Colors.blue.shade200, width: 2),
              ),
              child: Icon(
                Icons.nfc,
                size: 80,
                color: Colors.blue.shade600,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              "اقرب بطاقة NFC للقراءة",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w500,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      );
    } else if (state is NfcReadSuccess) {
      print("DEBUG: Displaying NFC read success data");
      return SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            if (_testingMode)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(8.0),
                margin: const EdgeInsets.all(8.0),
                decoration: BoxDecoration(
                  color: Colors.orange.shade100,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange),
                ),
                child: const Text(
                  "🧪 وضع الاختبار - يتم استخدام بيانات تجريبية",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.orange,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            _buildInfoCard(
              children: [
                _buildInfoRow("معرف المهمة:", state.data['task_id']?.toString() ?? 'غير متوفر'),
                _buildInfoRow("معرف الورشة:", state.data['workshop_id']?.toString() ?? 'غير متوفر'),
                _buildInfoRow("وقت الإنجاز:", _formatTimestamp(state.data['completion_timestamp'])),
                const Divider(),
                _buildInfoRow("الورشة:", state.data['summary']?['workshop_details']?['name'] ?? 'غير محدد'),
                _buildInfoRow("النوع:", state.data['summary']?['workshop_details']?['type'] ?? 'غير محدد'),
                _buildInfoRow("الحالة:", state.data['summary']?['workshop_details']?['status'] ?? 'غير محدد'),
              ],
            ),
            const SizedBox(height: 16),
            _buildInfoCard(
              title: "العمال المشاركون:",
              children: (state.data['completed_by_members'] as List<dynamic>?)?.map<Widget>((member) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          const Icon(Icons.person, size: 16, color: Colors.grey),
                          const SizedBox(width: 8),
                          Text(
                            "${member['name']} (${member['type']})",
                            style: const TextStyle(fontSize: 14),
                          ),
                        ],
                      ),
                    );
                  }).toList() ??
                  [const Text("لا يوجد عمال")],
            ),
            const SizedBox(height: 16),
            _buildInfoCard(
              title: "ملخص الإصلاح:",
              children: [
                _buildInfoRow("عدد المشاركين:", state.data['summary']?['total_members_involved']?.toString() ?? '0'),
                _buildInfoRow("عدد العناصر التي تم إصلاحها:", state.data['summary']?['total_items_repaired']?.toString() ?? '0'),
                _buildInfoRow("إجمالي التكلفة:", "${state.data['total_repair_cost']?.toString() ?? '0'}\$"),
              ],
            ),
            const SizedBox(height: 16),
            if (state.data['additional_notes']?.toString().isNotEmpty ?? false)
              _buildInfoCard(
                title: "ملاحظات إضافية:",
                children: [
                  Text(
                    state.data['additional_notes'].toString(),
                    style: const TextStyle(fontSize: 14),
                  ),
                ],
              ),
          ],
        ),
      );
    } else if (state is NfcReadError) {
      print("DEBUG: Displaying NFC read error: ${state.message}");
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text(
                state.message,
                style: const TextStyle(color: Colors.red, fontSize: 16),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    } else if (state is EndWorkshopLoading) {
      print("DEBUG: Workshop finishing in progress...");
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text("جاري إنهاء الورشة..."),
          ],
        ),
      );
    } else if (state is EndWorkshopSuccess) {
      print("DEBUG: Workshop finished successfully");
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle, color: Colors.green, size: 64),
            SizedBox(height: 16),
            Text(
              "تم إنهاء الورشة بنجاح!",
              style: TextStyle(
                color: Colors.green,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              "سيتم عرض نافذة التقييم...",
              style: TextStyle(color: Colors.grey, fontSize: 14),
            ),
          ],
        ),
      );
    } else if (state is EndWorkshopError) {
      print("DEBUG: Workshop finish error: ${state.message}");
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error, color: Colors.red, size: 64),
            const SizedBox(height: 16),
            Text(
              "خطأ في إنهاء الورشة:",
              style: const TextStyle(
                color: Colors.red,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              state.message,
              style: const TextStyle(color: Colors.red),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    } else if (state is RateWorkshopLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text("جاري إرسال التقييم..."),
          ],
        ),
      );
    } else {
      return const SizedBox.shrink();
    }
  }

  Widget _buildInfoCard({String? title, required List<Widget> children}) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (title != null) ...[
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 12),
          ],
          ...children,
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            value,
            style: const TextStyle(fontSize: 14, color: Colors.black87),
          ),
          Text(
            label,
            style: const TextStyle(fontSize: 14, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  String _formatTimestamp(dynamic timestamp) {
    if (timestamp == null) return 'غير متوفر';

    try {
      final dateTime = DateTime.parse(timestamp.toString());
      return "${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}";
    } catch (e) {
      return timestamp.toString();
    }
  }
}
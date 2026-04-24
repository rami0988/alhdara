import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'qr_cubit.dart';
import 'qr_states.dart';

class QrScannerScreen extends StatelessWidget {
  const QrScannerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<QrScanCubit>(
      create: (context) => QrScanCubit(),
      child: const QrScannerBody(),
    );
  }
}

class QrScannerBody extends StatefulWidget {
  const QrScannerBody({super.key});

  @override
  State<QrScannerBody> createState() => _QrScannerBodyState();
}

class _QrScannerBodyState extends State<QrScannerBody> {
  bool _isScanned = false;
  bool _workshopFinished = false;
  int? _currentWorkshopId;
  final MobileScannerController _controller = MobileScannerController();
  late QrScanCubit _qrScanCubit;

  // Testing mode flag - set to true to use sample data
  final bool _testingMode = true;

  @override
  void initState() {
    super.initState();
    _qrScanCubit = context.read<QrScanCubit>();

    // If in testing mode, automatically load sample data
    if (_testingMode) {
      print("DEBUG: Testing mode enabled - loading sample JSON data");
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _loadTestData();
      });
    }
  }

  void _loadTestData() {
    print("DEBUG: Loading test data...");
    setState(() {
      _isScanned = true;
    });

    // Convert the sample JSON to string and parse it
    final String testJsonString = json.encode(jsonDetails);
    print("DEBUG: Test JSON string: $testJsonString");
    _qrScanCubit.parseScannedData(testJsonString);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _showRatingDialog() {
    if (_currentWorkshopId == null) return;

    double tempRating = 3.0;

    showDialog(
      context: context,
      barrierDismissible: false, // Prevent dismissing by tapping outside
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
                itemBuilder:
                    (context, _) => const Icon(Icons.star, color: Colors.amber),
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
                _qrScanCubit.rate(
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
      '/home', // Replace with your home route
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("ماسح QR")),
      body: BlocConsumer<QrScanCubit, EndWorkshopState>(
        listener: (context, state) {
          if (state is EndWorkshopSuccess) {
            // Show rating dialog after successful workshop completion
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _showRatingDialog();
            });
          } else if (state is RateWorkshopSuccess) {
            // Show success message and enable home button
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('شكراً لك على التقييم!'),
                backgroundColor: Colors.green,
              ),
            );
            _showGoHomeButton();
          } else if (state is RateWorkshopError) {
            // Show error message but still enable home button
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
              // Only show camera if not in testing mode and not scanned
              if (!_testingMode && !_isScanned)
                Expanded(
                  flex: 3,
                  child: MobileScanner(
                    controller: _controller,
                    onDetect: (capture) {
                      if (_isScanned) return;
                      final barcode = capture.barcodes.first;
                      final String? raw = barcode.rawValue;
                      if (raw != null) {
                        print("DEBUG: QR Code scanned: $raw");
                        setState(() {
                          _isScanned = true;
                        });
                        _controller.stop();
                        _qrScanCubit.parseScannedData(raw);
                      }
                    },
                  ),
                ),

              // Show scan result
              Expanded(
                flex: _testingMode || _isScanned ? 4 : 2,
                child: _buildScanResult(state),
              ),

              // Action buttons
              if (_isScanned || _testingMode)
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      // Show different buttons based on state
                      if (_workshopFinished)
                        // Go to Home button (after workshop finished and rating completed/skipped)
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
                      else if (state is QrScanSuccess && !_workshopFinished)
                        // Finish Workshop button (only show when data is successfully scanned)
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed:
                                () => _finishWorkshop(context, state.data),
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

                      // Only show scan again button if workshop hasn't been finished
                      if (!_workshopFinished) ...[
                        const SizedBox(height: 8),

                        // Scan again button
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () {
                              print("DEBUG: Resetting scanner...");
                              setState(() {
                                _isScanned = false;
                                _workshopFinished = false;
                                _currentWorkshopId = null;
                              });
                              if (!_testingMode) {
                                _controller.start();
                              }
                              _qrScanCubit.reset();
                            },
                            child: Text(
                              _testingMode
                                  ? "إعادة تحميل البيانات التجريبية"
                                  : "مسح مرة أخرى",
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
      // Extract required parameters from the JSON data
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

      // Store workshop ID for rating - NOW GET IT DIRECTLY FROM THE DATA
      _currentWorkshopId = data['workshop_id'] ?? workshopId;
      print("DEBUG: Workshop ID for rating: $_currentWorkshopId");

      // Validate required data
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

      // Call the finish workshop function
      print("DEBUG: Calling finishWorkshop function...");
      _qrScanCubit.finishWorkshop(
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

  Widget _buildScanResult(EndWorkshopState state) {
    print("DEBUG: Building scan result for state: ${state.runtimeType}");

    if (state is QrInitial) {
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
      return const Center(child: Text("امسح رمز QR"));
    } else if (state is QrScanSuccess) {
      print("DEBUG: Displaying scan success data");
      return SingleChildScrollView(
        child: Center(
          child: Column(
            children: [
              // Testing mode indicator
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

              // Task Information
              Card(
                child: SizedBox(
                  width: MediaQuery.of(context).size.width,
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "معرّف المهمة: ${state.data['task_id'] ?? 'غير متوفر'}",
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "معرّف الورشة: ${state.data['workshop_id'] ?? 'غير متوفر'}",
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "وقت الإتمام: ${_formatTimestamp(state.data['completion_timestamp'])}",
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "الورشة: ${state.data['summary']?['workshop_details']?['name'] ?? 'غير متوفر'}",
                        ),
                        Text(
                          "النوع: ${state.data['summary']?['workshop_details']?['type'] ?? 'غير متوفر'}",
                        ),
                        Text(
                          "الحالة: ${state.data['summary']?['workshop_details']?['status'] ?? 'غير متوفر'}",
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 8),

              // Personnel Information
              SizedBox(
                width: MediaQuery.of(context).size.width,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "العمال المشاركون:",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        ...(_getPersonnelList(
                          state.data['completed_by_members'],
                        )).map(
                          (member) => Padding(
                            padding: const EdgeInsets.only(bottom: 2.0),
                            child: Text("• $member"),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),

              // Repair Summary
              SizedBox(
                width: MediaQuery.of(context).size.width,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "ملخص الإصلاح:",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "عدد المشاركين: ${state.data['summary']?['total_members_involved'] ?? 0}",
                        ),
                        Text(
                          "عدد العناصر التي تم إصلاحها: ${state.data['summary']?['total_items_repaired'] ?? 0}",
                        ),
                        Text(
                          "إجمالي التكلفة: \$${state.data['total_repair_cost'] ?? 0}",
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Additional Notes
              if (state.data['additional_notes'] != null &&
                  state.data['additional_notes'].toString().isNotEmpty)
                SizedBox(
                  width: MediaQuery.of(context).size.width,
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "ملاحظات إضافية:",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Text(state.data['additional_notes'].toString()),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    } else if (state is QrScanError) {
      print("DEBUG: Displaying scan error: ${state.message}");
      return Center(
        child: Text(state.message, style: const TextStyle(color: Colors.red)),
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

  List<String> _getPersonnelList(dynamic members) {
    if (members == null || members is! List) return [];

    return members
        .map((member) {
          if (member is Map<String, dynamic>) {
            final name = member['name'] ?? 'غير معروف';
            final type = member['type'] ?? '';
            return type.isNotEmpty ? "$name ($type)" : name;
          }
          return member.toString();
        })
        .cast<String>()
        .toList();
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

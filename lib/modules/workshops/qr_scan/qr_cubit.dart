import 'package:flutter_bloc/flutter_bloc.dart';
import 'dart:convert';
import '../../../utils/constants.dart';
import '../../../utils/helpers/dio_helper2.dart';
import 'qr_states.dart';

class QrScanCubit extends Cubit<EndWorkshopState> {
  QrScanCubit() : super(QrInitial());

  void parseScannedData(String scannedJson) {
    print("DEBUG: Parsing scanned data: $scannedJson");
    try {
      final decoded = json.decode(scannedJson);
      print("DEBUG: Decoded JSON: $decoded");

      if (decoded is Map<String, dynamic> &&
          (decoded.containsKey('task_id') ||
              decoded.containsKey('completed_by_members') ||
              decoded.containsKey('summary'))) {
        print("DEBUG: Valid workshop data found, emitting QrScanSuccess");
        emit(QrScanSuccess(decoded));
      } else {
        print("DEBUG: Invalid workshop data structure");
        emit(QrScanError("QR Code does not contain valid workshop data"));
      }
    } catch (e) {
      print("DEBUG: Error parsing JSON: $e");
      emit(QrScanError("Invalid QR Code or JSON format"));
    }
  }

  void reset() {
    print("DEBUG: Resetting cubit to initial state");
    emit(QrInitial());
  }

  void finishWorkshop(
    int id,
    List members,
    List? orderItems,
    List? costPerItem,
    String note,
  ) async {
    emit(EndWorkshopLoading());

    try {
      Map<String, dynamic> formDataMap = {
        "workshop_schedule_id": id,
        "note": note,
        "members_id": members,
      };

      if (orderItems != null) {
        formDataMap["order_item_ids"] = orderItems;
      }

      if (costPerItem != null) {
        formDataMap["cost_per_item"] = costPerItem;
      }

      // 🔍 DEBUG: Print keys and values
      print("📦 Form Data:");
      formDataMap.forEach((key, value) {
        print('$key: $value');
      });

      final response = await DioHelper2.postData(
        url: "/confirm_workshop_log",
        token: token,
        data: formDataMap,
      );

      print(response?.data);
      emit(EndWorkshopSuccess());
    } catch (e) {
      emit(EndWorkshopError("Request Failed: ${e.toString()}"));
      print(e);
    }
  }

  void rate({required int id, required int rating}) async {
    emit(RateWorkshopLoading());

    try {
      final response = await DioHelper2.postData(
        url: "/rate",
        token: token,
        data: {"workshop_id": id, "rating": rating},
      );

      dynamic responseData = response!.data;
      if (responseData is String) {
        responseData = jsonDecode(responseData);
      }

      if (responseData['status'] == true) {
        emit(RateWorkshopSuccess());
      } else {
        emit(RateWorkshopError(responseData['message'] ?? 'Unexpected error'));
      }
    } catch (e) {
      emit(RateWorkshopError('Failed to rate: ${e.toString()}'));
      print(e);
    }
  }
}

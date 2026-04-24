import 'package:flutter_bloc/flutter_bloc.dart';
import 'dart:convert';

import 'states.dart';


class QrScanCubit extends Cubit<QrScanState> {
  QrScanCubit() : super(QrInitial());

  void parseScannedData(String scannedJson) {
    try {
      final decoded = json.decode(scannedJson);
      emit(QrScanSuccess(decoded));
    } catch (e) {
      emit(QrScanError("Invalid QR Code or JSON"));
    }
  }

  void reset() {
    emit(QrInitial());
  }
}

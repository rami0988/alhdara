
abstract class QrScanState {}

class QrInitial extends QrScanState {}

class QrScanSuccess extends QrScanState {
  final Map<String, dynamic> data;
  QrScanSuccess(this.data);
}

class QrScanError extends QrScanState {
  final String message;
  QrScanError(this.message);
}

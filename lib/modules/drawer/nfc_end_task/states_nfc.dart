// abstract class NfcReadState {}

// class NfcInitial extends NfcReadState {}

// class NfcReadSuccess extends NfcReadState {
//   final Map<String, dynamic> data;
//   NfcReadSuccess(this.data);
// }

// class NfcReadError extends NfcReadState {
//   final String message;
//   NfcReadError(this.message);
// }
abstract class NfcReadState {}

class NfcInitial extends NfcReadState {}

class NfcReadSuccess extends NfcReadState {
  final Map<String, dynamic> data;
  NfcReadSuccess(this.data);
}

class NfcReadError extends NfcReadState {
  final String message;
  NfcReadError(this.message);
}

class EndWorkshopLoading extends NfcReadState {}

class EndWorkshopSuccess extends NfcReadState {}

class EndWorkshopError extends NfcReadState {
  final String message;
  EndWorkshopError(this.message);
}

class RateWorkshopLoading extends NfcReadState {}

class RateWorkshopSuccess extends NfcReadState {}

class RateWorkshopError extends NfcReadState {
  final String message;
  RateWorkshopError(this.message);
}
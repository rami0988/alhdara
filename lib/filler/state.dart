// filler_state.dart
import 'package:latlong2/latlong.dart';

abstract class FillerState {}

class FillerInitial extends FillerState {}

class FillerLoading extends FillerState {}

class FillerLoaded extends FillerState {
  final String address;
  final LatLng location;

  FillerLoaded({required this.address, required this.location});
}

class FillerError extends FillerState {
  final String message;

  FillerError({required this.message});
}

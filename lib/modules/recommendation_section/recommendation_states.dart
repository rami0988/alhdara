import 'package:latlong2/latlong.dart';

abstract class RecommendationState {}

class RecommendationInitial extends RecommendationState {}

class RecommendationLoading extends RecommendationState {}

class RecommendationSuccess extends RecommendationState {
  final List<dynamic> items;
  RecommendationSuccess({required this.items});
}

class RecommendationError extends RecommendationState {
  final String message;
  RecommendationError(this.message);
}

class ItemsLoading extends RecommendationState {}

class ItemsSuccess extends RecommendationState {}

class ItemsError extends RecommendationState {
  final String error;
  ItemsError(this.error);
}

class MapLoading extends RecommendationState {}

// map states
class AddressLoaded extends RecommendationState {
  final String address;
  final LatLng location;

  AddressLoaded({required this.address, required this.location});
}

class AddressError extends RecommendationState {
  final String message;

  AddressError({required this.message});
}

class LocationLoading extends RecommendationState {}

class LocationSelected extends RecommendationState {
  final LatLng location;
  LocationSelected(this.location);
}

class LocationError extends RecommendationState {
  final String message;
  LocationError(this.message);
}

class LocationReset extends RecommendationState {}

import 'package:latlong2/latlong.dart';


abstract class WorkshopState {}

class ViewToggledState extends WorkshopState {}

class WorkshopInitial extends WorkshopState {}

class MapLoading extends WorkshopState {}

class DaysLoading extends WorkshopState {}

class DaysSuccess extends WorkshopState {}

class DaysError extends WorkshopState {
   final String message;
  DaysError(this.message);
}

class RequestLoading extends WorkshopState {}

class RequestSuccess extends WorkshopState {}

class RequestError extends WorkshopState {
   final String message;
  RequestError(this.message);
}


// map states
class AddressLoaded extends WorkshopState {
  final String address;
  final LatLng location;

  AddressLoaded({required this.address, required this.location});
}


class AddressError extends WorkshopState {
  final String message;

  AddressError({required this.message});
}


class LocationLoading extends WorkshopState {}

class LocationSelected extends WorkshopState {
  final LatLng location;
  LocationSelected(this.location);
}

class LocationError extends WorkshopState {
  final String message;
  LocationError(this.message);
}


//date states
class CalendarDateSelected extends WorkshopState {
  final DateTime selectedDate;
  CalendarDateSelected(this.selectedDate);
}

class CalendarFocusChanged extends WorkshopState {
  final DateTime focusedDay;
  CalendarFocusChanged(this.focusedDay);
}

class CalendarUnavailableDatesUpdated extends WorkshopState {
  final List<DateTime> unavailableDates;
  CalendarUnavailableDatesUpdated(this.unavailableDates);
}


class CalendarState extends WorkshopState {
  final DateTime? selectedDate;
  final DateTime focusedDay;
  final List<DateTime> unavailableDates;

   CalendarState({
    this.selectedDate,
    required this.focusedDay,
    required this.unavailableDates,
  });

  factory CalendarState.initial() {
    return CalendarState(
      focusedDay: DateTime.now(),
      unavailableDates: [],
    );
  }

  CalendarState copyWith({
    DateTime? selectedDate,
    DateTime? focusedDay,
    List<DateTime>? unavailableDates,
  }) {
    return CalendarState(
      selectedDate: selectedDate ?? this.selectedDate,
      focusedDay: focusedDay ?? this.focusedDay,
      unavailableDates: unavailableDates ?? this.unavailableDates,
    );
  }
}


// New validation state
class ValidationError extends WorkshopState {
  final String message;
  ValidationError(this.message);
}
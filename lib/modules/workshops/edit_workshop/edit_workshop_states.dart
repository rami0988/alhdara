import 'package:latlong2/latlong.dart';


abstract class EditWorkshopState {}

class ViewToggledState extends EditWorkshopState {}

class WorkshopInitial extends EditWorkshopState {}

class MapLoading extends EditWorkshopState {}

class DaysLoading extends EditWorkshopState {}

class DaysSuccess extends EditWorkshopState {}

class DaysError extends EditWorkshopState {
   final String message;
  DaysError(this.message);
}

class RequestLoading extends EditWorkshopState {}

class RequestSuccess extends EditWorkshopState {}

class RequestError extends EditWorkshopState {
   final String message;
  RequestError(this.message);
}


// map states
class AddressLoaded extends EditWorkshopState {
  final String address;
  final LatLng location;

  AddressLoaded({required this.address, required this.location});
}


class AddressError extends EditWorkshopState {
  final String message;

  AddressError({required this.message});
}


class LocationLoading extends EditWorkshopState {}

class LocationSelected extends EditWorkshopState {
  final LatLng location;
  LocationSelected(this.location);
}

class LocationError extends EditWorkshopState {
  final String message;
  LocationError(this.message);
}


//date states
class CalendarDateSelected extends EditWorkshopState {
  final DateTime selectedDate;
  CalendarDateSelected(this.selectedDate);
}

class CalendarFocusChanged extends EditWorkshopState {
  final DateTime focusedDay;
  CalendarFocusChanged(this.focusedDay);
}

class CalendarUnavailableDatesUpdated extends EditWorkshopState {
  final List<DateTime> unavailableDates;
  CalendarUnavailableDatesUpdated(this.unavailableDates);
}


class CalendarState extends EditWorkshopState {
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


class InitialState extends EditWorkshopState {}

class LoadingState extends EditWorkshopState {}

class SuccessState extends EditWorkshopState {}

class ErrorState extends EditWorkshopState {
  final String error;
  ErrorState(this.error);
}






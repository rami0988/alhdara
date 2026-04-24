import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:latlong2/latlong.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../utils/constants.dart';
import '../../../utils/helpers/dio_helper2.dart';
import 'workshop_states.dart';
import 'package:geolocator/geolocator.dart';

class WorkshopCubit extends Cubit<WorkshopState> {
  // WorkshopCubit() : super(WorkshopInitial());
  // static WorkshopCubit get(context) => BlocProvider.of(context);
  WorkshopCubit() : super(WorkshopInitial()) {
    // Initialize with the first Arabic key to ensure consistency
    selectedWorkshopType = dropdownValuesArabicToEnglish.keys.first;
  }
  final List<String> dropdownValuesEnglish = [
    'maintenance',
    'installation',
    'cleaning',
    'inspection',
  ];
  
  final Map<String, String> dropdownValuesArabicToEnglish = {
    'صيانة': 'maintenance',
    'تركيب': 'installation',
    'تنظيف': 'cleaning',
    'كشف': 'inspection',
  };

  String selectedWorkshopType = 'صيانة';
  bool showValidationErrors = false;

  void changeWorkshopType(String type) {
    selectedWorkshopType = type;

    String? apiType;

    apiType = dropdownValuesArabicToEnglish[type];
print(apiType);
    fetchAvailableDays( apiType);
    // Hide validation errors when user selects a type
    if (showValidationErrors) {
      showValidationErrors = false;
    }
    emit(ViewToggledState());
  }

  //form submittion
  String description = '';
  final TextEditingController descriptionController = TextEditingController();

  void setDescription(String value) {
    description = value;
    emit(ViewToggledState());
  }

  LatLng? selectedLocation;
  String? lastKnownAddress;

  void selectLocation(LatLng point) async {
    selectedLocation = point;
    // Hide validation errors when user selects a location
    if (showValidationErrors) {
      showValidationErrors = false;
      emit(ViewToggledState());
    }
    emit(MapLoading());
    try {
      final address = await getAddressFromLatLng(point);
      if (address != null) {
        lastKnownAddress = address;
        emit(AddressLoaded(address: address, location: point));
      } else {
        emit(AddressError(message: 'Address not found'));
      }
    } catch (e) {
      emit(AddressError(message: 'Failed to fetch address'));
    }
  }

  Future<String?> getAddressFromLatLng(LatLng point) async {
    final response = await http.get(
      Uri.parse(
        'https://nominatim.openstreetmap.org/reverse?lat=${point.latitude}&lon=${point.longitude}&format=json&accept-language=ar',
      ),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['display_name'] != null) {
        return data['display_name'];
      } else {
        throw Exception('Address not found');
      }
    } else {
      throw Exception('Failed to get address');
    }
  }

  Future<void> selectLocationByGps(LatLng point) async {
    selectedLocation = point;
    emit(LocationSelected(point));
  }

  Future<void> getCurrentLocationByGps() async {
    emit(LocationLoading());
    try {
      bool serviceEnabled;
      LocationPermission permission;

      serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        emit(LocationError("Location services are disabled."));
        return;
      }

      permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          emit(LocationError("Location permissions are denied"));
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        emit(LocationError("Location permissions are permanently denied"));
        return;
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      selectedLocation = LatLng(position.latitude, position.longitude);

      print(
        '📍 Current Location: ${selectedLocation!.latitude}, ${selectedLocation!.longitude}',
      );

      emit(MapLoading());
      final address = await getAddressFromLatLng(selectedLocation!);
      if (address != null) {
        lastKnownAddress = address;
        emit(AddressLoaded(address: address, location: selectedLocation!));
      } else {
        emit(AddressError(message: 'Address not found'));
      }
    } catch (e) {
      emit(LocationError(e.toString()));
    }
  }

  //dates
  DateTime? selectedDate;
  DateTime focusedDay = DateTime.now();
  DateTime get now => DateTime.now();
  DateTime get startOfToday => DateTime(now.year, now.month, now.day);
  DateTime get startOfNextMonth => DateTime(now.year, now.month + 1, 1);
  DateTime get endOfNextMonth => DateTime(now.year, now.month + 2, 0);
  List<DateTime> days = [];
  List<DateTime> unavailableDays = [];

  bool isCalendarEnabled = false;

  bool isInAllowedRange(DateTime day) {
    return day.isAfter(startOfToday) &&
        day.isBefore(endOfNextMonth.add(Duration(days: 1)));
  }

  Future<void> fetchAvailableDays(  type) async {
    emit(DaysLoading());
    try {
      final response = await DioHelper2.getData(
        url: '/workshops/available-dates/$type',
        token: token,
      );
      final List<dynamic> data =
          response?.data['data']['available_dates'] ?? [];

      days = data.map((item) => DateTime.parse(item['date'])).toList();

      DateTime current = startOfToday;
      while (current.isBefore(endOfNextMonth.add(Duration(days: 1)))) {
        if (current.weekday == DateTime.saturday) {
          if (!days.any(
            (d) =>
                d.year == current.year &&
                d.month == current.month &&
                d.day == current.day,
          )) {
            days.add(current);
          }
        }
        current = current.add(Duration(days: 1));
      }
      days.sort();

      isCalendarEnabled = true;

      if (!isClosed) emit(DaysSuccess());
    } catch (e) {
      if (!isClosed) emit(DaysError(e.toString()));
      print(e);
    }
  }

  bool isDateUnavailable(DateTime date) {
    if (date.weekday == DateTime.friday || date.weekday == DateTime.saturday) {
      return true;
    }

    return !days.any(
      (d) => d.year == date.year && d.month == date.month && d.day == date.day,
    );
  }

  void selectDate(DateTime date) {
    selectedDate = date;
    // Hide validation errors when user selects a date
    if (showValidationErrors) {
      showValidationErrors = false;
    }
    emit(CalendarDateSelected(date));
  }

  void updateFocusedDay(DateTime day) {
    focusedDay = day;
    emit(CalendarFocusChanged(day));
  }
  
  void resetForm() {
    // Reset to the first Arabic value to match dropdown items
    selectedWorkshopType = dropdownValuesArabicToEnglish.keys.first;
    description = '';
    descriptionController.clear();
    selectedLocation = null;
    lastKnownAddress = null;
    selectedDate = null;
    focusedDay = DateTime.now();
    isCalendarEnabled = false;
    days.clear();
    unavailableDays.clear();
    showValidationErrors = false;
    emit(WorkshopInitial());
  }

  // void resetForm() {
  //   selectedWorkshopType = dropdownValuesEnglish.first;
  //   description = '';
  //   descriptionController.clear();
  //   selectedLocation = null;
  //   lastKnownAddress = null;
  //   selectedDate = null;
  //   focusedDay = DateTime.now();
  //   isCalendarEnabled = false;
  //   days.clear();
  //   unavailableDays.clear();
  //   showValidationErrors = false;
  //   emit(WorkshopInitial());
  // }

  // Validation method
  bool _validateForm() {
    List<String> errors = [];

    // Check workshop type
    if (selectedWorkshopType.isEmpty) {
      errors.add('Workshop type is required');
    }

    // Check date selection
    if (selectedDate == null) {
      errors.add('Date selection is required');
    }

    // Check description
    if (descriptionController.text.trim().isEmpty) {
      errors.add('Description is required');
    }

    // Check location
    if (selectedLocation == null) {
      errors.add('Location selection is required');
    }

    if (errors.isNotEmpty) {
      showValidationErrors = true;
      emit(ValidationError(errors.join(', ')));
      return false;
    }

    showValidationErrors = false;
    return true;
  }
  
  void requestWorkshop() async {
    // Validate form before submitting
    if (!_validateForm()) {
      return;
    }

    emit(RequestLoading());

    String requestDate = DateFormat('yyyy-MM-dd').format(selectedDate!);
    String reason = descriptionController.text.trim();
    String location = lastKnownAddress ?? 'Location not available';

    // Convert Arabic workshop type to English for API
    String englishWorkshopType = dropdownValuesArabicToEnglish[selectedWorkshopType] ?? selectedWorkshopType;

    print('Workshop Type (Arabic): $selectedWorkshopType');
    print('Workshop Type (English): $englishWorkshopType');
    print('Request Date: $requestDate');
    print('Reason: $reason');
    print('Location: $location');

    try {
      final response = await DioHelper2.postData(
        url: "/workshop-requests",
        token: token,
        data: {
          "type": englishWorkshopType, // Use English value for API
          "request_date": requestDate,
          "reason": reason,
          "location": location,
        },
      );

      final data = response?.data;
      print(data);

      emit(RequestSuccess());

      // Add a longer delay before resetting to avoid state conflicts
      await Future.delayed(Duration(milliseconds: 3500)); // Match snackbar duration
      resetForm();
    } catch (e) {
      emit(RequestError("Request Failed: ${e.toString()}"));
      print(e);
    }
  }

}

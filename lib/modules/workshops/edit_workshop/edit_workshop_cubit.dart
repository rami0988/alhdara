import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../utils/constants.dart';
import '../../../utils/helpers/dio_helper2.dart';
import 'package:geolocator/geolocator.dart';
import 'edit_workshop_states.dart';

class EditWorkshopCubit extends Cubit<EditWorkshopState> {
  EditWorkshopCubit() : super(WorkshopInitial());
  static EditWorkshopCubit get(context) => BlocProvider.of(context);

  final List<String> dropdownValuesEnglish = [
    'maintenance',
    'installation',
    'cleaning',
    'inspection',
  ];

  final Map<String, String> dropdownValuesEnglishToArabic = {
    'maintenance': 'صيانة',
    'installation': 'تركيب',
    'cleaning': 'تنظيف',
    'inspection': 'كشف',
  };

  final Map<String, String> dropdownValuesArabicToEnglish = {
    'صيانة': 'maintenance',
    'تركيب': 'installation',
    'تنظيف': 'cleaning',
    'كشف': 'inspection',
  };

  // Store the English value internally
  String? selectedWorkshopTypeEnglish;

  // Get the Arabic display value
  String? get selectedWorkshopTypeArabic =>
      selectedWorkshopTypeEnglish != null
          ? dropdownValuesEnglishToArabic[selectedWorkshopTypeEnglish!]
          : null;

  void changeWorkshopType(String arabicValue) {
    print("changeWorkshopType called with: $arabicValue");

    // Convert Arabic to English for internal storage
    selectedWorkshopTypeEnglish = dropdownValuesArabicToEnglish[arabicValue];

    print("Converted to English: $selectedWorkshopTypeEnglish");

    // Fetch available days using English value
    if (selectedWorkshopTypeEnglish != null) {
      print("Calling fetchAvailableDays with: $selectedWorkshopTypeEnglish");
      fetchAvailableDays(selectedWorkshopTypeEnglish!);
    } else {
      print("ERROR: selectedWorkshopTypeEnglish is null after conversion!");
    }

    emit(ViewToggledState());
  }

  //form submittion
  String description = '';
  TextEditingController descriptionController = TextEditingController();

  void setDescription(String value) {
    description = value;
    emit(ViewToggledState());
  }

  LatLng? selectedLocation;
  String? lastKnownAddress;

  void selectLocation(LatLng point) async {
    selectedLocation = point;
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

  Future<void> fetchAvailableDays(type) async {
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
    emit(CalendarDateSelected(date));
  }

  void updateFocusedDay(DateTime day) {
    focusedDay = day;
    emit(CalendarFocusChanged(day));
  }

  // Initialization flag
  bool _isInitialized = false;

  void initializeValues({
    required String type,
    required String requestDate,
    required String reason,
  }) {
    if (_isInitialized) return;

    // Store English value internally
    selectedWorkshopTypeEnglish = type;
    descriptionController.text = reason;
    selectedDate = DateTime.tryParse(requestDate);

    _isInitialized = true;
    emit(ViewToggledState());
  }

  void editWorkshop({
    int? id,
    String? type,
    String? request_date,
    String? reason,
    String? selectedLocation,
  }) async {
    emit(RequestLoading());

    print("Preparing to send workshop request...");
    print("Original type: $type");
    print("Current selectedWorkshopTypeEnglish: $selectedWorkshopTypeEnglish");
    print("request_date: $request_date");
    print("reason: $reason");
    print("selectedLocation: $selectedLocation");

    try {
      final Map<String, dynamic> data = {};

      // Use the English value for API calls - always use selectedWorkshopTypeEnglish
      if (selectedWorkshopTypeEnglish != null) {
        data['type'] = selectedWorkshopTypeEnglish;
      }
      if (request_date != null) data['request_date'] = request_date;
      if (reason != null) data['reason'] = reason;
      if (selectedLocation != null) data['location'] = selectedLocation;

      print("Data being sent: $data");

      if (data.isEmpty) {
        emit(RequestError("No data to update"));
        return;
      }

      final response = await DioHelper2.postData(
        url: "/update_workshop_request/$id",
        token: token,
        data: data,
      );

      final responseData = response?.data;
      print("Response: $responseData");

      emit(RequestSuccess());
    } catch (e) {
      emit(RequestError("Request Failed: ${e.toString()}"));
      print("Request failed: $e");
    }
  }
}

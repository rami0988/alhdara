import 'dart:convert';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import '../../../utils/constants.dart';
import '../../../utils/helpers/dio_helper2.dart';
import '../products/product_discover/products_model.dart';
import 'recommendation_model.dart';
import 'recommendation_states.dart';

class RecommendationCubit extends Cubit<RecommendationState> {
  RecommendationCubit() : super(RecommendationInitial());

  static RecommendationCubit get(context) => BlocProvider.of(context);

  List<ApplianceModel> items = [];
  List<SolarKitModel> combinedSets = [];
  List<SetModel> prebuiltSets = [];

  Future<void> fetchItems() async {
    emit(ItemsLoading());

    try {
      final response = await DioHelper2.getData(
        url: '/showAllAppliances',
        token: token,
      );

      final outerData = response?.data['data'];

      items =
          (outerData as List<dynamic>)
              .map<ApplianceModel>((item) => ApplianceModel.fromJson(item))
              .toList();
      // print(outerData);
      if (!isClosed) emit(ItemsSuccess());
    } catch (e) {
      if (!isClosed) emit(ItemsError(e.toString()));
      print(e);
    }
  }


  void getRecommendations({
    String? systemType,
    double? minPrice,
    double? maxPrice,
    int? minCapacity,
    int? maxCapacity,
    String? category,
    String? budgetRange,
    String? capacityRequirement,
    String? installationType,
    String? sortBy,
    List<int>? appliances,
    double? lat,
    double? lon,
    int? limit,
  }) async {
    emit(RecommendationLoading());

    try {
      Map<String, dynamic> formDataMap = {};

      if (systemType != null) {
        formDataMap["system_type"] = systemType;
      }
      if (minPrice != null) {
        formDataMap["min_price"] = minPrice;
      }
      if (maxPrice != null) {
        formDataMap["max_price"] = maxPrice;
      }
      if (minCapacity != null) {
        formDataMap["min_capacity"] = minCapacity;
      }
      if (maxCapacity != null) {
        formDataMap["max_capacity"] = maxCapacity;
      }
      if (category != null) {
        formDataMap["category"] = category;
      }
      if (budgetRange != null) {
        formDataMap["budget_range"] = budgetRange;
      }
      if (capacityRequirement != null) {
        formDataMap["capacity_requirement"] = capacityRequirement;
      }
      if (installationType != null) {
        formDataMap["installation_type"] = installationType;
      }
      if (sortBy != null) {
        formDataMap["sort_by"] = sortBy;
      }
      if (appliances != null) {
        formDataMap["appliances"] = appliances;
      }
      if (lat != null && lon != null) {
        formDataMap["lat"] = lat;
        formDataMap["lon"] = lon;
      }
      if (limit != null) {
        formDataMap["limit"] = limit;
      }

      // 🔍 DEBUG: Print structured form data
      print("📦 Sending Form Data:");
      print(jsonEncode(formDataMap, toEncodable: (obj) => obj.toString()));
      print("📋 Form Data Details:");
      formDataMap.forEach((key, value) {
        print('  $key: $value (${value.runtimeType})');
      });

      final response = await DioHelper2.postData(
        url: "/getRecommendations",
        token: token,
        data: formDataMap,
      );

      // 🔍 DEBUG: Print full response
      print("📥 Response Data:");
      // print(jsonEncode(response?.data, toEncodable: (obj) => obj.toString()));
      print("📋 Response Status: ${response?.statusCode}");

      final recommendations = response?.data['data']['recommendations'];

      if (recommendations == null) {
        print("❌ Recommendations is null");
        emit(RecommendationError("Recommendations data is missing in response"));
        return;
      }

      // 🔍 DEBUG: Print products and combined_sets lists
      print("📋 Recommendations Products Data:");
      print(jsonEncode(recommendations['products']?['items'] ?? [], toEncodable: (obj) => obj.toString()));
      print("📋 Recommendations Combined Sets Data:");
      print(jsonEncode(recommendations['combined_sets']?['items'] ?? [], toEncodable: (obj) => obj.toString()));

      if (systemType == 'combined_set' || (systemType == 'both' && recommendations['combined_sets']?['items']?.isNotEmpty == true)) {
        combinedSets = (recommendations['combined_sets']['items'] as List<dynamic>)
            .map((item) => SolarKitModel.fromJson(item as Map<String, dynamic>))
            .toList();
        print("📋 Parsed ${combinedSets.length} Combined Sets");
        emit(RecommendationSuccess(items: combinedSets));
      } else if (systemType == 'prebuilt_set' || (systemType == 'both' && recommendations['products']?['items']?.isNotEmpty == true)) {
        prebuiltSets = (recommendations['products']['items'] as List<dynamic>)
            .map((item) => SetModel.fromJson(item as Map<String, dynamic>))
            .toList();
        print("📋 Parsed ${prebuiltSets.length} Prebuilt Sets");
        emit(RecommendationSuccess(items: prebuiltSets));
      } else {
        print("❌ Invalid system_type or empty items");
        emit(RecommendationError("Invalid or missing system_type or empty response"));
      }
    } catch (e) {
      print("❌ Request Error: $e");
      emit(RecommendationError("Request Failed: ${e.toString()}"));
    }
  }


//location 
  LatLng? selectedLocation;
  String? lastKnownAddress;

  void selectLocation(LatLng point) async {
    selectedLocation = point;
    // Hide validation errors when user selects a location
    // if (showValidationErrors) {
    //   showValidationErrors = false;
      emit(MapLoading());
    // }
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

void resetLocation() {
    selectedLocation = null;
    lastKnownAddress = null;
    emit(LocationReset());
  }
}

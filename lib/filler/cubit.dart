import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../filler/state.dart';

class FillerCubit extends Cubit<FillerState> {
  FillerCubit() : super(FillerInitial());

  void selectLocation(LatLng point) async {
    emit(FillerLoading());
    try {
      final address = await getAddressFromLatLng(point);
      if (address != null) {
        emit(FillerLoaded(address: address, location: point));
      } else {
        emit(FillerError(message: 'Address not found'));
      }
    } catch (e) {
      emit(FillerError(message: 'Failed to fetch address'));
    }
  }

  Future<String?> getAddressFromLatLng(LatLng point) async {
    final response = await http.get(
      Uri.parse(
        'https://nominatim.openstreetmap.org/reverse?lat=${point.latitude}&lon=${point.longitude}&format=json&accept-language=en',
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
}

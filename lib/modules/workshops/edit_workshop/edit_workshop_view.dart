import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:intl/intl.dart';
import '../../../resources/color_manager.dart';
import '../../../widgets/view_widgets.dart';
import '../workshop_request/workshop_view.dart';
import 'edit_workshop_cubit.dart';
import 'edit_workshop_states.dart';
import 'package:latlong2/latlong.dart';

class EditWorkshopView extends StatelessWidget {
  final int id;
  final String type;
  final String request_date;
  final String reason;
  final String selectedLocation;

  EditWorkshopView({
    super.key,
    required this.id,
    required this.type,
    required this.request_date,
    required this.reason,
    required this.selectedLocation,
  });

  final mapController = MapController();

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => EditWorkshopCubit()..fetchAvailableDays(type),
      child: BlocConsumer<EditWorkshopCubit, EditWorkshopState>(
        listener: (context, state) {
          if (state is AddressError) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.message)));
          } else if (state is RequestError) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text('خطأ')));
          } else if (state is RequestSuccess) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text('تم تعديل الطلب بنجاح')));
            // Navigate back with result to trigger rebuild
            Navigator.pop(context, true); // Pass true to indicate success
          }
        },
        builder: (context, state) {
          final cubit = context.read<EditWorkshopCubit>();

          // Initialize values once
          cubit.initializeValues(
            type: type,
            requestDate: request_date,
            reason: reason,
          );

          // Initialize location once, similar to calendar
          if (cubit.selectedLocation == null && selectedLocation.isNotEmpty) {
            getLatLngFromAddress(selectedLocation)
                .then((latLng) {
                  if (latLng != null) {
                    cubit.selectLocation(latLng);
                    mapController.move(latLng, 16);
                  }
                })
                .catchError((e) {
                  print('Error parsing address: $e');
                });
          }

          return Scaffold(
            // drawer: myDrawer(context),
            appBar: AppBar(title: const Text(""), centerTitle: true),
            body: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Dropdown
                    SizedBox(
                      width: MediaQuery.of(context).size.width,
                      child: Row(
                        children: [
                          SizedBox(
                            width: MediaQuery.of(context).size.width * 0.55,
                            child: Text(
                              'اختر نوع الورشة التي ترغب بطلبها',
                              style: TextStyle(
                                color: ColorManager.greyTransparent,
                              ),
                            ),
                          ),
                          SizedBox(
                            width: MediaQuery.of(context).size.width * 0.4,
                            child: customDropDown(
                              context: context,
                              selectedValue:
                                  cubit
                                      .selectedWorkshopTypeArabic!, // Show Arabic value
                              items:
                                  cubit.dropdownValuesArabicToEnglish.keys
                                      .toList(), // Arabic options
                              onChanged: (String? value) {
                                if (value != null) {
                                  cubit.changeWorkshopType(
                                    value,
                                  ); // Pass Arabic value
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    //date picker
                    IgnorePointer(
                      ignoring: !cubit.isCalendarEnabled,
                      child: Opacity(
                        opacity: cubit.isCalendarEnabled ? 1.0 : 0.5,
                        child: calendar(
                          startOfToday: cubit.startOfToday,
                          endOfNextMonth: cubit.endOfNextMonth,
                          isInAllowedRange: cubit.isInAllowedRange,
                          now: cubit.now,
                          cubit: cubit,
                          selectedDay:
                              cubit.selectedDate, // Pass the selected date
                        ),
                      ),
                    ),
                    //
                    if (!cubit.isCalendarEnabled)
                      const Text(
                        "اختر نوع الورشة لتحديد الأيام التي تكون الورشة متاحة فيها",
                        style: TextStyle(color: Colors.red),
                      ),
                    //date display
                    BlocBuilder<EditWorkshopCubit, EditWorkshopState>(
                      builder: (context, state) {
                        return Text(
                          cubit.selectedDate != null
                              ? 'التاريخ المحدد: ${DateFormat('EEEE، d MMMM y', 'ar').format(cubit.selectedDate!)}'
                              : 'لم يتم تحديد تاريخ بعد',
                          style: TextStyle(fontSize: 16),
                        );
                      },
                    ),
                    // Description Field
                    TextFormField(
                      controller: cubit.descriptionController,
                      showCursor: true,
                      maxLines: 5,
                      decoration: InputDecoration(
                        hintText: 'اكتب لنا وصف المشكلة التي تواجهها',
                        hintStyle: TextStyle(color: Colors.grey),
                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(
                            color: ColorManager.greyTransparent,
                            width: 2,
                          ),
                          borderRadius: BorderRadius.all(Radius.circular(20)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(
                            color: ColorManager.blue,
                            width: 5,
                          ),
                          borderRadius: BorderRadius.all(Radius.circular(20)),
                        ),
                        labelText: 'وصف المشكلة',
                        labelStyle: TextStyle(color: ColorManager.blue),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(20)),
                        ),
                        alignLabelWithHint: true,
                      ),
                    ),
                    Divider(color: Colors.transparent),

                    // Map Widget
                    MapWidget(
                      mapController: mapController,
                      initialLocation:
                          cubit.selectedLocation ?? LatLng(33.5138, 36.2765),
                      selectedLocation: cubit.selectedLocation,
                      onTap: (LatLng point) {
                        cubit.selectLocation(point);
                      },
                    ),

                    //location text
                    LocationDisplay(
                      isLoading: state is MapLoading,
                      errorMessage:
                          state is AddressError
                              ? (state).message
                              : state is LocationError
                              ? (state).message
                              : null,
                      address:
                          state is AddressLoaded
                              ? (state).address
                              : cubit.lastKnownAddress,
                    ),

                    //gps button
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: ElevatedButton(
                        onPressed: () async {
                          await cubit.getCurrentLocationByGps();
                          if (cubit.selectedLocation != null) {
                            mapController.move(cubit.selectedLocation!, 16);
                          }
                          final currentState = cubit.state;
                          if (currentState is AddressLoaded) {
                            print('Address: ${currentState.address}');
                          } else {
                            print('Address not loaded yet');
                          }
                        },
                        child: const Text('استعمال الGPS'),
                      ),
                    ),
                    Divider(color: Colors.transparent),

                    ElevatedButton(
                      child: Text('print'),
                      onPressed: () async {
                        print('Original type (English): $type');
                        print(
                          'Selected type (English): ${cubit.selectedWorkshopTypeEnglish}',
                        );
                        print(
                          'Selected type (Arabic): ${cubit.selectedWorkshopTypeArabic}',
                        );
                        print('Original reason: $reason');
                        print(
                          'Current reason: ${cubit.descriptionController.text}',
                        );
                        print('Original location: $selectedLocation');
                        print('Current location: ${cubit.lastKnownAddress}');
                        print('Original date: $request_date');
                        print('Current date: ${cubit.selectedDate.toString()}');

                        final latLng = await getLatLngFromAddress(
                          selectedLocation,
                        );
                        print('LatLng: $latLng');
                      },
                    ),

                    ElevatedButton(
                      child: Text('تعديل الورشة'),
                      onPressed: () async {
                        final currentType = cubit.selectedWorkshopTypeEnglish;
                        final currentReason =
                            cubit.descriptionController.text.trim();
                        final currentDate =
                            cubit.selectedDate
                                ?.toIso8601String()
                                .split('T')
                                .first;
                        final currentAddress =
                            cubit.state is AddressLoaded
                                ? (cubit.state as AddressLoaded).address.trim()
                                : null;

                        final originalType = type;
                        final originalReason = reason.trim();
                        final originalDate = request_date;
                        final originalAddress = selectedLocation.trim();

                        final hasChanged =
                            originalType != currentType ||
                            originalReason != currentReason ||
                            originalDate != currentDate ||
                            originalAddress != currentAddress;

                        if (!hasChanged) {
                          print('No changes made. Skipping request.');
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('No changes were made')),
                          );
                          return;
                        }

                        cubit.editWorkshop(
                          id: id,
                          reason:
                              currentReason == originalReason
                                  ? null
                                  : currentReason,
                          request_date:
                              currentDate == originalDate ? null : currentDate,
                          selectedLocation: cubit.lastKnownAddress,
                          type:
                              currentType == originalType ? null : currentType,
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

Future<LatLng?> getLatLngFromAddress(String address) async {
  final response = await http.get(
    Uri.parse(
      'https://nominatim.openstreetmap.org/search?q=${Uri.encodeComponent(address)}&format=json&limit=1&accept-language=ar',
    ),
  );

  if (response.statusCode == 200) {
    final data = json.decode(response.body);
    if (data is List && data.isNotEmpty) {
      final lat = double.tryParse(data[0]['lat']);
      final lon = double.tryParse(data[0]['lon']);
      if (lat != null && lon != null) {
        return LatLng(lat, lon);
      }
    }
    throw Exception('Coordinates not found for address');
  } else {
    throw Exception('Failed to fetch coordinates');
  }
}

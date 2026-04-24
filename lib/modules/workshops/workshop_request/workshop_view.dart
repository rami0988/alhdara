import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../../resources/color_manager.dart';
import '../../../widgets/view_widgets.dart';
import '../../../widgets/widgets.dart';
import 'workshop_cubit.dart';
import 'workshop_states.dart';
import 'package:latlong2/latlong.dart';

class WorkshopView extends StatelessWidget {
  WorkshopView({super.key});
  final mapController = MapController();

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => WorkshopCubit(),
      child: BlocConsumer<WorkshopCubit, WorkshopState>(
        listener: (context, state) {
          // Handle side effects (e.g., show a Snackbar or perform other actions)
          if (state is AddressError) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.message)));
          } else if (state is RequestError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
                duration: Duration(seconds: 3),
              ),
            );
          } else if (state is RequestSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('تم طلب الورشة بنجاح'),
                backgroundColor: Colors.green,
                duration: Duration(seconds: 3),
              ),
            );
          } else if (state is ValidationError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: ColorManager.yellow,
                duration: Duration(seconds: 4),
              ),
            );
          }
        },
        builder: (context, state) {
          final cubit = context.read<WorkshopCubit>();
          return Scaffold(
            endDrawer: myDrawer(context),
            appBar: myAppBar(context, 'Title', true),
            body: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    //image
                    Container(
                      height: MediaQuery.of(context).size.height * 0.3,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.transparent,
                        image: DecorationImage(
                          image: AssetImage('assets/images/16.jpg'),
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                    //
                    Divider(color: Colors.transparent),
                    // Dropdown
                    BlocBuilder<WorkshopCubit, WorkshopState>(
                      builder: (context, state) {
                        final cubit = context.read<WorkshopCubit>();
                        return SizedBox(
                          width: MediaQuery.of(context).size.width * 0.4,
                          child: Container(
                            decoration: BoxDecoration(
                              border:
                                  cubit.showValidationErrors &&
                                          cubit.selectedWorkshopType.isEmpty
                                      ? Border.all(color: Colors.red, width: 2)
                                      : null,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: customDropDown(
                              context: context,
                              selectedValue: cubit.selectedWorkshopType,
                              items:
                                  cubit.dropdownValuesArabicToEnglish.keys
                                      .toList(),
                              onChanged: (String? value) {
                                if (value != null) {
                                  cubit.changeWorkshopType(value);
                                }
                              },
                            ),
                          ),
                        );
                      },
                    ),

                    // SizedBox(
                    //   width: MediaQuery.of(context).size.width,
                    //   child: Row(
                    //     children: [
                    //       SizedBox(
                    //         width: MediaQuery.of(context).size.width * 0.55,
                    //         child: Text(
                    //           'اختر نوع الورشة التي ترغب بطلبها',
                    //           style: TextStyle(
                    //             color: ColorManager.greyTransparent,
                    //           ),
                    //         ),
                    //       ),
                    //       SizedBox(
                    //         width: MediaQuery.of(context).size.width * 0.4,
                    //         child: Container(
                    //           decoration: BoxDecoration(
                    //             border:
                    //                 cubit.showValidationErrors &&
                    //                         cubit.selectedWorkshopType.isEmpty
                    //                     ? Border.all(
                    //                       color: Colors.red,
                    //                       width: 2,
                    //                     )
                    //                     : null,
                    //             borderRadius: BorderRadius.circular(8),
                    //           ),
                    //           child:
                    //           customDropDown(
                    //             context: context,
                    //             selectedValue: cubit.selectedWorkshopType,
                    //             items:
                    //             cubit.dropdownValuesArabicToEnglish.keys.toList(),
                    //             onChanged: (String? value) {
                    //               cubit.changeWorkshopType(value!);

                    //             },
                    //           ),
                    //         ),
                    //       ),
                    //     ],
                    //   ),
                    // ),
                    if (cubit.showValidationErrors &&
                        cubit.selectedWorkshopType.isEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 5),
                        child: Text(
                          'اختر نوع الورشة رجاء',
                          style: TextStyle(color: Colors.red, fontSize: 12),
                        ),
                      ),
                    //date picker
                    Container(
                      decoration: BoxDecoration(
                        border:
                            cubit.showValidationErrors &&
                                    cubit.selectedDate == null
                                ? Border.all(color: Colors.red, width: 2)
                                : null,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: IgnorePointer(
                        ignoring: !cubit.isCalendarEnabled,
                        child: Opacity(
                          opacity: cubit.isCalendarEnabled ? 1.0 : 0.5,
                          child: calendar(
                            startOfToday: cubit.startOfToday,
                            endOfNextMonth: cubit.endOfNextMonth,
                            isInAllowedRange: cubit.isInAllowedRange,
                            now: cubit.now,
                            cubit: cubit,
                          ),
                        ),
                      ),
                    ),
                    if (!cubit.isCalendarEnabled)
                      const Text(
                        "اختر نوع الورشة لتحديد الأيام التي تكون الورشة متاحة فيها",
                        style: TextStyle(color: Colors.red),
                      ),
                    if (cubit.showValidationErrors &&
                        cubit.selectedDate == null)
                      Padding(
                        padding: const EdgeInsets.only(top: 5),
                        child: Text(
                          'اختر تاريخ رجاء',
                          style: TextStyle(color: Colors.red, fontSize: 12),
                        ),
                      ),
                    //date display
                    BlocBuilder<WorkshopCubit, WorkshopState>(
                      builder: (context, state) {
                        return Text(
                          cubit.selectedDate != null
                              ? 'التاريخ المحدد: ${DateFormat('EEEE، d MMMM y', 'ar').format(cubit.selectedDate!)}'
                              : 'لم يتم تحديد تاريخ بعد',
                          style: TextStyle(fontSize: 16),
                        );
                      },
                    ),
                    //
                    Divider(color: Colors.transparent),
                    // Description Field
                    Container(
                      decoration: BoxDecoration(
                        border:
                            cubit.showValidationErrors &&
                                    cubit.descriptionController.text
                                        .trim()
                                        .isEmpty
                                ? Border.all(color: Colors.red, width: 2)
                                : null,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: TextFormField(
                        controller: cubit.descriptionController,
                        showCursor: true,
                        maxLines: 5,
                        decoration: InputDecoration(
                          hintText: 'اكتب لنا وصف المشكلة التي تواجهها',
                          hintStyle: TextStyle(color: Colors.grey),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              color:
                                  cubit.showValidationErrors &&
                                          cubit.descriptionController.text
                                              .trim()
                                              .isEmpty
                                      ? Colors.red
                                      : ColorManager.greyTransparent,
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
                    ),
                    if (cubit.showValidationErrors &&
                        cubit.descriptionController.text.trim().isEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 5),
                        child: Text(
                          'الرجاء إرفاق وصف للمشكلة',
                          style: TextStyle(color: Colors.red, fontSize: 12),
                        ),
                      ),
                    //
                    Divider(color: Colors.transparent),
                    // Map Widget
                    Container(
                      decoration: BoxDecoration(
                        border:
                            cubit.showValidationErrors &&
                                    cubit.selectedLocation == null
                                ? Border.all(color: Colors.red, width: 2)
                                : null,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: MapWidget(
                        mapController: mapController,
                        initialLocation: LatLng(33.5138, 36.2765),
                        selectedLocation: cubit.selectedLocation,
                        onTap: (LatLng point) {
                          cubit.selectLocation(point);
                        },
                      ),
                    ),
                    if (cubit.showValidationErrors &&
                        cubit.selectedLocation == null)
                      Padding(
                        padding: const EdgeInsets.only(top: 5),
                        child: Text(
                          'اختر موقع من الخريطة رجاء',
                          style: TextStyle(color: Colors.red, fontSize: 12),
                        ),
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
                    //submit form button
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: ElevatedButton(
                        onPressed: () async {
                          final cubit = context.read<WorkshopCubit>();
                          String locationText = 'لم يتم اختيار موقع بعد';
                          if (cubit.selectedLocation != null) {
                            if (cubit.state is AddressLoaded) {
                              locationText =
                                  (cubit.state as AddressLoaded).address;
                            }
                          }
                          print('Workshop Type: ${cubit.selectedWorkshopType}');
                          print(
                            'Description: ${cubit.descriptionController.text}',
                          );
                          print('Location: $locationText');
                        },
                        child: const Text('طباعة تفاصيل الورشة'),
                      ),
                    ),
                    //
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: ElevatedButton(
                        onPressed:
                            state is RequestLoading
                                ? null
                                : () {
                                  cubit.requestWorkshop();
                                },
                        child:
                            state is RequestLoading
                                ? SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white,
                                    ),
                                  ),
                                )
                                : const Text('طلب الورشة'),
                      ),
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

// class WorkshopView extends StatelessWidget {
//   WorkshopView({super.key});
//   final mapController = MapController();

//   @override
//   Widget build(BuildContext context) {
//     return BlocProvider(
//       create: (context) => WorkshopCubit(),
//       child: BlocConsumer<WorkshopCubit, WorkshopState>(
//         listener: (context, state) {
//           // Handle side effects (e.g., show a Snackbar or perform other actions)
//           if (state is AddressError) {
//             ScaffoldMessenger.of(
//               context,
//             ).showSnackBar(SnackBar(content: Text(state.message)));
//           } else if (state is RequestError) {
//             ScaffoldMessenger.of(
//               context,
//             ).showSnackBar(SnackBar(content: Text('error')));
//           } else if (state is RequestSuccess) {
//             ScaffoldMessenger.of(
//               context,
//             ).showSnackBar(SnackBar(content: Text('success')));
//           }
//         },
//         builder: (context, state) {
//           final cubit = context.read<WorkshopCubit>();
//           // cubit.selectedDate=DateTime(2025, 6, 10);
//           return Scaffold(
//             drawer: myDrawer(context),
//             appBar: myAppBar(context, 'Title', true),
//             body: SingleChildScrollView(
//               child: Padding(
//                 padding: const EdgeInsets.all(8.0),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.center,
//                   children: [
//                     const Text('Workshop'),
//                     //image
//                     Container(
//                       height: MediaQuery.of(context).size.height * 0.3,
//                       width: double.infinity,
//                       decoration: BoxDecoration(
//                         color: Colors.transparent,
//                         image: DecorationImage(
//                           image: AssetImage('assets/images/16.jpg'),
//                           fit: BoxFit.contain,
//                         ),
//                       ),
//                     ),
//                     //
//                     Divider(color: Colors.transparent),
//                     // Dropdown
//                     SizedBox(
//                       width: MediaQuery.of(context).size.width,
//                       child: Row(
//                         children: [
//                           SizedBox(
//                             width: MediaQuery.of(context).size.width * 0.55,

//                             child: Text(
//                               'اختر نوع الورشة التي ترغب بطلبها',
//                               style: TextStyle(
//                                 color: ColorManager.greyTransparent,
//                               ),
//                             ),
//                           ),
//                           SizedBox(
//                             width: MediaQuery.of(context).size.width * 0.4,

//                             child: customDropDown(
//                               context: context,
//                               selectedValue: cubit.selectedWorkshopType,
//                               items: cubit.dropdownValues,
//                               onChanged: (String? value) {
//                                 cubit.changeWorkshopType(value!);
//                                 cubit.fetchAvailableDays(
//                                   cubit.selectedWorkshopType,
//                                 );
//                               },
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                     //date picker
//                     IgnorePointer(
//                       ignoring: !cubit.isCalendarEnabled,
//                       child: Opacity(
//                         opacity: cubit.isCalendarEnabled ? 1.0 : 0.5,
//                         child: calendar(
//                           startOfToday: cubit.startOfToday,
//                           endOfNextMonth: cubit.endOfNextMonth,
//                           isInAllowedRange: cubit.isInAllowedRange,
//                           now: cubit.now,
//                           cubit: cubit,
//                         ),
//                       ),
//                     ),
//                     if (!cubit.isCalendarEnabled)
//                       const Text(
//                         "Please press 'Get Days' to activate the calendar",
//                         style: TextStyle(color: Colors.red),
//                       ),
//                     //date display
//                     BlocBuilder<WorkshopCubit, WorkshopState>(
//                       builder: (context, state) {
//                         return Text(
//                           cubit.selectedDate != null
//                               ? 'التاريخ المحدد: ${DateFormat('EEEE، d MMMM y', 'ar').format(cubit.selectedDate!)}'
//                               : 'لم يتم تحديد تاريخ بعد',
//                           style: TextStyle(fontSize: 16),
//                         );
//                       },
//                     ),
//                     //
//                     Divider(color: Colors.transparent),
//                     // Description Field
//                     TextFormField(
//                       controller:
//                           cubit
//                               .descriptionController, // Add the controller here
//                       showCursor: true,
//                       maxLines: 5,
//                       decoration: InputDecoration(
//                         hintText: 'Tell us more about your problem ',
//                         hintStyle: TextStyle(color: Colors.grey),
//                         enabledBorder: OutlineInputBorder(
//                           borderSide: BorderSide(
//                             color: ColorManager.greyTransparent,
//                             width: 2,
//                           ),
//                           borderRadius: BorderRadius.all(Radius.circular(20)),
//                         ),
//                         focusedBorder: OutlineInputBorder(
//                           borderSide: BorderSide(
//                             color: ColorManager.blue,
//                             width: 5,
//                           ),
//                           borderRadius: BorderRadius.all(Radius.circular(20)),
//                         ),
//                         labelText: 'Description',
//                         labelStyle: TextStyle(color: ColorManager.blue),
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.all(Radius.circular(20)),
//                         ),
//                         alignLabelWithHint: true,
//                       ),
//                     ),
//                     //
//                     Divider(color: Colors.transparent),
//                     // Map Widget
//                     MapWidget(
//                       mapController: mapController,
//                       initialLocation: LatLng(
//                         33.5138,
//                         36.2765,
//                       ), // Set your initial location
//                       selectedLocation: cubit.selectedLocation,
//                       onTap: (LatLng point) {
//                         cubit.selectLocation(point);
//                       },
//                     ),
//                     //location text
//                     LocationDisplay(
//                       isLoading: state is MapLoading,
//                       errorMessage:
//                           state is AddressError
//                               ? (state).message
//                               : state is LocationError
//                               ? (state).message
//                               : null,
//                       address:
//                           state is AddressLoaded
//                               ? (state).address
//                               : cubit
//                                   .lastKnownAddress, // Use last known address instead of 'hhhhh'
//                     ),
//                     //gps button
//                     Padding(
//                       padding: const EdgeInsets.all(8.0),
//                       child: ElevatedButton(
//                         onPressed: () async {
//                           await cubit.getCurrentLocationByGps();
//                           if (cubit.selectedLocation != null) {
//                             mapController.move(cubit.selectedLocation!, 16);
//                           }
//                           // 👇 Check if the state is AddressLoaded after getting location
//                           final currentState = cubit.state;
//                           if (currentState is AddressLoaded) {
//                             print('Address: ${currentState.address}');
//                           } else {
//                             print('Address not loaded yet');
//                           }
//                         },
//                         child: const Text('Get My Location'),
//                       ),
//                     ),
//                     //submit form button
//                     Padding(
//                       padding: const EdgeInsets.all(8.0),
//                       child: ElevatedButton(
//                         onPressed: () async {
//                           final cubit = context.read<WorkshopCubit>();
//                           // Get the current address if available
//                           String locationText = 'No location selected';
//                           if (cubit.selectedLocation != null) {
//                             if (cubit.state is AddressLoaded) {
//                               locationText =
//                                   (cubit.state as AddressLoaded).address;
//                             }
//                           }
//                           // Print the details to the console
//                           print('Workshop Type: ${cubit.selectedWorkshopType}');
//                           print(
//                             'Description: ${cubit.descriptionController.text}',
//                           );
//                           print('Location: $locationText');
//                         },
//                         child: const Text('Print workshop details'),
//                       ),
//                     ),
//                     //
//                     Padding(
//                       padding: const EdgeInsets.all(8.0),
//                       child: ElevatedButton(
//                         onPressed: () {
//                           print(cubit.selectedWorkshopType);
//                           print(
//                             DateFormat(
//                               'yyyy-MM-dd',
//                             ).format(cubit.selectedDate!),
//                           );
//                           print(cubit.descriptionController.text);
//                           // print('${(cubit.state as AddressLoaded).address}');
//                           cubit.requestWorkshop(
//                             type: cubit.selectedWorkshopType,
//                             request_date: DateFormat(
//                               'yyyy-MM-dd',
//                             ).format(cubit.selectedDate!),

//                             reason: cubit.descriptionController.text,
//                             selectedLocation: cubit.lastKnownAddress!,
//                             // (cubit.state as AddressLoaded).address,
//                           );
//                         },
//                         child: const Text('Request'),
//                       ),
//                     ),

//                     //
//                   ],
//                 ),
//               ),
//             ),
//           );
//         },
//       ),
//     );
//   }
// }

Widget calendar({
  required DateTime startOfToday,
  required DateTime endOfNextMonth,
  required bool Function(DateTime) isInAllowedRange,
  required DateTime now,
  required cubit,
  DateTime? selectedDay,
}) {
  return TableCalendar(
    locale: 'ar',
    headerStyle: HeaderStyle(formatButtonVisible: false),
    firstDay: startOfToday,
    lastDay: endOfNextMonth,
    focusedDay: cubit.focusedDay, // Use cubit's focusedDay directly
    calendarFormat: CalendarFormat.month,
    availableGestures: AvailableGestures.horizontalSwipe,

    selectedDayPredicate: (day) {
      return cubit.selectedDate != null &&
          day.year == cubit.selectedDate!.year &&
          day.month == cubit.selectedDate!.month &&
          day.day == cubit.selectedDate!.day;
    },

    calendarStyle: CalendarStyle(
      isTodayHighlighted: true,
      todayTextStyle: TextStyle(color: Colors.white),
      todayDecoration: BoxDecoration(
        color: ColorManager.blue,
        shape: BoxShape.circle,
      ),
      disabledTextStyle: TextStyle(
        color: const Color.fromARGB(179, 207, 207, 207),
      ),
      selectedDecoration: BoxDecoration(
        color: Colors.orange,
        shape: BoxShape.circle,
      ),
    ),

    enabledDayPredicate: (day) {
      if (!cubit.isCalendarEnabled) return false;
      if (isSameDay(day, DateTime.now())) return true; // ✅ Always allow today
      return cubit.isInAllowedRange(day) && !cubit.isDateUnavailable(day);
    },

    onDaySelected: (selectedDay, focusedDay) {
      if (!cubit.isCalendarEnabled) return;
      if (cubit.isInAllowedRange(selectedDay) &&
          !cubit.isDateUnavailable(selectedDay)) {
        cubit.selectDate(selectedDay);
        cubit.updateFocusedDay(focusedDay);
      }
    },

    onPageChanged: (newFocusedDay) {
      final allowedStart = DateTime(now.year, now.month);
      final allowedEnd = DateTime(now.year, now.month + 1);
      DateTime finalFocusedDay;
      if (newFocusedDay.isBefore(allowedStart)) {
        finalFocusedDay = allowedStart;
      } else if (newFocusedDay.isAfter(allowedEnd)) {
        finalFocusedDay = allowedEnd;
      } else {
        finalFocusedDay = newFocusedDay;
      }
      cubit.updateFocusedDay(finalFocusedDay);
    },
  );
}

class MapWidget extends StatelessWidget {
  final MapController mapController;
  final LatLng? initialLocation;
  final LatLng? selectedLocation;
  final Function(LatLng) onTap;

  MapWidget({
    required this.mapController,
    this.initialLocation,
    this.selectedLocation,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: ColorManager.greyTransparent, width: 5),
        borderRadius: BorderRadius.all(Radius.circular(20)),
      ),
      height: MediaQuery.of(context).size.height * 0.4,
      width: MediaQuery.of(context).size.height * 0.4,
      child: ClipRRect(
        borderRadius: BorderRadius.all(Radius.circular(20)),
        child: FlutterMap(
          mapController: mapController,
          options: MapOptions(
            initialCenter: initialLocation ?? LatLng(33.5138, 36.2765),
            initialZoom: 12,
            onTap: (tapPosition, point) {
              onTap(point);
              print('الموقع المختار: ${point.latitude}, ${point.longitude}');
            },
          ),
          children: [
            TileLayer(
              urlTemplate:
                  'https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}.png',
              subdomains: ['a', 'b', 'c', 'd'],
              userAgentPackageName: 'com.example.app',
            ),
            if (selectedLocation != null)
              MarkerLayer(
                markers: [
                  Marker(
                    point: selectedLocation!,
                    width: 80,
                    height: 80,
                    child: const Icon(
                      Icons.location_on,
                      size: 40,
                      color: Colors.red,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class LocationDisplay extends StatelessWidget {
  final String? address;
  final String? errorMessage;
  final bool isLoading;

  const LocationDisplay({
    Key? key,
    this.address,
    this.errorMessage,
    this.isLoading = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Padding(
        padding: EdgeInsets.all(16.0),
        child: CircularProgressIndicator(),
      );
    } else if (errorMessage != null) {
      return Padding(
        padding: const EdgeInsets.all(16.0),
        child: Text(
          errorMessage!,
          style: const TextStyle(fontSize: 16, color: Colors.red),
          textAlign: TextAlign.center,
        ),
      );
    } else if (address != null) {
      return Padding(
        padding: const EdgeInsets.all(16.0),
        child: Text(
          address!,
          style: const TextStyle(fontSize: 16),
          textAlign: TextAlign.center,
        ),
      );
    }
    return const Padding(
      padding: EdgeInsets.all(16.0),
      child: Text('لم يتم اختيار موقع بعد', style: TextStyle(fontSize: 16)),
    );
  }
}

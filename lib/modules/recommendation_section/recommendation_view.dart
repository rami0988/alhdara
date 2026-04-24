import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import '../../widgets/filler_widgets.dart';
import '../../widgets/widgets.dart';
import '../workshops/workshop_request/workshop_view.dart';
import 'recommendation_cubit.dart';
import 'recommendation_states.dart';
import 'recommendations_result_view.dart';
import 'package:latlong2/latlong.dart';

class RecommendationView extends StatefulWidget {
  RecommendationView({super.key});

  @override
  _RecommendationViewState createState() => _RecommendationViewState();
}

class _RecommendationViewState extends State<RecommendationView> {
  String setType = '';
  String usageType = '';
  final TextEditingController maxPriceController = TextEditingController();
  final TextEditingController minPriceController = TextEditingController();
  final TextEditingController maxCapacityController = TextEditingController();
  final TextEditingController minCapacityController = TextEditingController();
  final Set<int> selectedApplianceIds = {};
  final mapController = MapController();

  @override
  void dispose() {
    maxPriceController.dispose();
    minPriceController.dispose();
    maxCapacityController.dispose();
    minCapacityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => RecommendationCubit()..fetchItems(),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          appBar: myAppBar(context, 'Title', true),
          endDrawer: myDrawer(context),
          body: SingleChildScrollView(
            child: BlocConsumer<RecommendationCubit, RecommendationState>(
              listener: (context, state) {
                if (state is RecommendationSuccess) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder:
                          (context) => RecommendationsResultPage(
                            items: state.items,
                            systemType: setType,
                          ),
                    ),
                  );
                } else if (state is RecommendationError) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('خطأ: ${state.message}'),
                      backgroundColor: Colors.red,
                    ),
                  );
                } else if (state is LocationReset) {
                  // Optionally show a message when location is reset
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('تم إعادة تعيين الموقع'),
                      backgroundColor: Colors.blue,
                    ),
                  );
                }
              },
              builder: (context, state) {
                final cubit = context.watch<RecommendationCubit>();
                return Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // System type
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          SizedBox(
                            child: Row(
                              children: [
                                Radio<String>(
                                  value: 'combined_set',
                                  groupValue: setType,
                                  onChanged: (value) {
                                    setState(() {
                                      setType = value!;
                                    });
                                  },
                                ),
                                const Text('منظومة مجمعة هندسيا'),
                              ],
                            ),
                          ),
                          SizedBox(
                            child: Row(
                              children: [
                                Radio<String>(
                                  value: 'prebuilt_set',
                                  groupValue: setType,
                                  onChanged: (value) {
                                    setState(() {
                                      setType = value!;
                                    });
                                  },
                                ),
                                const Text('منظومة مسبقة التجميع'),
                              ],
                            ),
                          ),
                        ],
                      ),
                      // Price
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          SizedBox(
                            width: 150,
                            child: TextField(
                              controller: minPriceController,
                              decoration: const InputDecoration(
                                labelText: 'الحد الأدنى للسعر',
                              ),
                              keyboardType: TextInputType.number,
                            ),
                          ),
                          const SizedBox(width: 16),
                          SizedBox(
                            width: 150,
                            child: TextField(
                              controller: maxPriceController,
                              decoration: const InputDecoration(
                                labelText: 'الحد الأقصى للسعر',
                              ),
                              keyboardType: TextInputType.number,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      // Capacity
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          SizedBox(
                            width: 150,
                            child: TextField(
                              controller: minCapacityController,
                              decoration: const InputDecoration(
                                labelText: 'الحد الأدنى للسعة',
                              ),
                              keyboardType: TextInputType.number,
                            ),
                          ),
                          const SizedBox(width: 16),
                          SizedBox(
                            width: 150,
                            child: TextField(
                              controller: maxCapacityController,
                              decoration: const InputDecoration(
                                labelText: 'الحد الأقصى للسعة',
                              ),
                              keyboardType: TextInputType.number,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 15),
                      // Type
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Radio<String>(
                            value: 'Industrial',
                            groupValue: usageType,
                            onChanged: (value) {
                              setState(() {
                                usageType = value!;
                              });
                            },
                          ),
                          const Text('صناعي'),
                          Radio<String>(
                            value: 'Home',
                            groupValue: usageType,
                            onChanged: (value) {
                              setState(() {
                                usageType = value!;
                              });
                            },
                          ),
                          const Text('منزلي'),
                        ],
                      ),
                      const SizedBox(height: 16),
                      // // Items
                      // SizedBox(
                      //   height: 200,
                      //   child:
                      //       state is ItemsLoading
                      //           ? productsLoadingShimmer(context)
                      //           : ListView.builder(
                      //             itemCount: cubit.items.length,
                      //             itemBuilder: (context, index) {
                      //               final appliance = cubit.items[index];
                      //               final isSelected = selectedApplianceIds
                      //                   .contains(appliance.id);
                      //               return Card(
                      //                 margin: const EdgeInsets.symmetric(
                      //                   vertical: 8.0,
                      //                 ),
                      //                 child: ListTile(
                      //                   contentPadding: const EdgeInsets.all(
                      //                     16.0,
                      //                   ),
                      //                   leading: Checkbox(
                      //                     value: isSelected,
                      //                     onChanged: (value) {
                      //                       setState(() {
                      //                         if (value == true) {
                      //                           selectedApplianceIds.add(
                      //                             appliance.id,
                      //                           );
                      //                         } else {
                      //                           selectedApplianceIds.remove(
                      //                             appliance.id,
                      //                           );
                      //                         }
                      //                       });
                      //                     },
                      //                   ),
                      //                   title: Text(
                      //                     appliance.name,
                      //                     style: const TextStyle(
                      //                       fontWeight: FontWeight.bold,
                      //                       fontSize: 18,
                      //                     ),
                      //                   ),
                      //                   subtitle: Column(
                      //                     crossAxisAlignment:
                      //                         CrossAxisAlignment.start,
                      //                     children: [
                      //                       const SizedBox(height: 8),
                      //                       Text(appliance.description),
                      //                       Text(
                      //                         'الحد الأدنى للسعة: ${appliance.minCapacity}',
                      //                       ),
                      //                       Text(
                      //                         'الحد الأقصى للسعة: ${appliance.maxCapacity}',
                      //                       ),
                      //                       Text(
                      //                         'سعة التشغيل: ${appliance.startupCapacity}',
                      //                       ),
                      //                       Text(
                      //                         'تاريخ الإنشاء: ${appliance.createdAt.toString().substring(0, 16)}',
                      //                       ),
                      //                       Text(
                      //                         'تاريخ التحديث: ${appliance.updatedAt.toString().substring(0, 16)}',
                      //                       ),
                      //                     ],
                      //                   ),
                      //                 ),
                      //               );
                      //             },
                      //           ),
                      // ),
                      // const SizedBox(height: 16),
                      // Map Widget
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        height: 300,
                        child: MapWidget(
                          mapController: mapController,
                          initialLocation: LatLng(33.5138, 36.2765),
                          selectedLocation: cubit.selectedLocation,
                          onTap: (LatLng point) {
                            cubit.selectLocation(point);
                          },
                        ),
                      ),
                      if (cubit.selectedLocation == null)
                        Padding(
                          padding: const EdgeInsets.only(top: 5),
                          child: Text(
                            'اختر موقع من الخريطة رجاء',
                            style: TextStyle(color: Colors.red, fontSize: 12),
                          ),
                        ),
                      // Location text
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
                      // GPS and Reset Location buttons
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ElevatedButton(
                              onPressed: () async {
                                await cubit.getCurrentLocationByGps();
                                if (cubit.selectedLocation != null) {
                                  mapController.move(
                                    cubit.selectedLocation!,
                                    16,
                                  );
                                }
                                final currentState = cubit.state;
                                if (currentState is AddressLoaded) {
                                  print('Address: ${currentState.address}');
                                  print(cubit.selectedLocation);
                                } else {
                                  print('Address not loaded yet');
                                }
                              },
                              child: const Text('استعمال الGPS'),
                            ),
                            const SizedBox(width: 16),
                            ElevatedButton(
                              onPressed: () {
                                cubit.resetLocation();
                                mapController.move(
                                  LatLng(33.5138, 36.2765),
                                  10,
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red,
                              ),
                              child: const Text('إعادة تعيين الموقع'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Button
                      ElevatedButton(
                        onPressed: () {
                          // Validate Price
                          final minPrice =
                              minPriceController.text.isNotEmpty
                                  ? double.tryParse(minPriceController.text)
                                  : null;
                          final maxPrice =
                              maxPriceController.text.isNotEmpty
                                  ? double.tryParse(maxPriceController.text)
                                  : null;
                          if (minPrice != null &&
                              maxPrice != null &&
                              minPrice > maxPrice) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'خطأ: الحد الأدنى للسعر يجب أن يكون أقل من أو يساوي الحد الأقصى للسعر',
                                ),
                                backgroundColor: Colors.red,
                              ),
                            );
                            return;
                          }

                          // Validate Capacity
                          final minCapacity =
                              minCapacityController.text.isNotEmpty
                                  ? int.tryParse(minCapacityController.text)
                                  : null;
                          final maxCapacity =
                              maxCapacityController.text.isNotEmpty
                                  ? int.tryParse(maxCapacityController.text)
                                  : null;
                          if (minCapacity != null &&
                              maxCapacity != null &&
                              minCapacity > maxCapacity) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'خطأ: الحد الأدنى للسعة يجب أن يكون أقل من أو يساوي الحد الأقصى للسعة',
                                ),
                                backgroundColor: Colors.red,
                              ),
                            );
                            return;
                          }

                          // Extract lat and lon from selectedLocation
                          double? lat;
                          double? lon;
                          if (cubit.selectedLocation != null) {
                            lat = cubit.selectedLocation!.latitude;
                            lon = cubit.selectedLocation!.longitude;
                          }

                          // Call getRecommendations with lat and lon
                          cubit.getRecommendations(
                            systemType: setType.replaceAll(' ', '_'),
                            minPrice: minPrice,
                            maxPrice: maxPrice,
                            minCapacity: minCapacity,
                            maxCapacity: maxCapacity,
                            category: usageType.toLowerCase(),
                            appliances: selectedApplianceIds.toList(),
                            lat: lat,
                            lon: lon,
                          );
                        },
                        child: const Text('الحصول على التوصيات'),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

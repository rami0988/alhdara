import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../resources/color_manager.dart';
import '../../../widgets/view_widgets.dart';
import '../../../widgets/widgets.dart';
import '../compare_sets/compare_sets_view_1.dart';
import '../product_details/product_details_view.dart';
import 'set_details_cubit.dart';
import 'set_details_states.dart';

class SetsDetailsView extends StatelessWidget {
  final int id;

  const SetsDetailsView({super.key, required this.id});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SetsDetailsCubit()..fetchSetDetails(id),
      child: BlocConsumer<SetsDetailsCubit, SetsDetailsState>(
        listener: (context, state) {
          if (state is AddToCartSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('تمت الإضافة للعربة'),
                duration: Duration(seconds: 2),
              ),
            );
          } else if (state is AddToCartError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('فشلت الإضافة للعربة'),
                duration: Duration(seconds: 2),
              ),
            );
          }
        },
        builder: (context, state) {
          final cubit = SetsDetailsCubit.get(context);

          return Scaffold(
            appBar: myAppBar(
              context,
              'تفاصيل النظام',
              false,
              imageHeight: 40,
              backArrowColor: ColorManager.greyTransparent,
              imagePath: 'assets/images/group_5.png',
            ),
            body: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Builder(
                builder: (_) {
                  if (state is SetsDetailsLoading) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (state is SetsDetailsError) {
                    return Center(child: Text("خطأ: ${state.error}"));
                  } else if (cubit.system == null) {
                    return const Center(
                      child: Text("لم يتم العثور على بيانات"),
                    );
                  }

                  final system = cubit.system!;
                  final attrs = system.dynamicAttributes;
                  return SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          system.name,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),

                        const SizedBox(height: 16),

                        const SizedBox(height: 16),

                        buildSpecTile(
                          icon: Icons.attach_money,
                          label: "السعر",
                          value: "\$${system.salePrice}",
                        ),
                        buildSpecTile(
                          icon: Icons.battery_charging_full,
                          label: "سعة التخزين",
                          value: "${system.capacity} kWh",
                        ),

                        buildSpecTile(
                          icon: Icons.description,
                          label: "الوصف",
                          value: system.description,
                        ),

                        const SizedBox(height: 24),
                        const Text(
                          "المكونات",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                        buildSetDynamicAttributesSet(attrs),

                        const SizedBox(height: 32),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            //add to cart
                            ElevatedButton(
                              onPressed: ()
                              // async
                              {
                                showQuantityDialog(
                                  context: context,
                                  initialQuantity: 1,
                                  onConfirm:
                                      (quantity) => cubit.addToCart(
                                        id: system.id,
                                        quantity: quantity,
                                      ),
                                );
                              },
                              child: const Text("إضافة للعربة"),
                            ),
                            //compare button
                            ElevatedButton(
                              onPressed: () {
                                navigateTo(
                                  context,
                                  CompareSetsView1(set1Id: system.id),
                                );
                              },
                              child: const Text("مقارنة"),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Center(
                          child: BlocConsumer<
                            SetsDetailsCubit,
                            SetsDetailsState
                          >(
                            listener: (context, state) {
                              if (state is SetSaveSuccess) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('تمت الإضافة بنجاح')),
                                );
                              } else if (state is SetSaveError) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(state.error)),
                                );
                              }
                            },
                            builder: (context, state) {
                              return ElevatedButton(
                                onPressed:
                                    state is SetSaveLoading
                                        ? null
                                        : () {
                                          context
                                              .read<SetsDetailsCubit>()
                                              .addToWishlist(id: system.id);
                                        },
                                child:
                                    state is SetSaveLoading
                                        ? const CircularProgressIndicator()
                                        : const Text("إضافة لقائمة المحفوظات"),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}

Widget buildSetDynamicAttributesSet(Map<String, dynamic>? attrs) {
  List<Widget> specs = [];

  if (attrs != null && attrs.isNotEmpty) {
    specs.add(
      const Text(
        'مواصفات المجموعة',
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );

    attrs.forEach((sectionKey, sectionValue) {
      // Add section title
      specs.add(
        Padding(
          padding: const EdgeInsets.only(top: 8.0),
          child: Text(
            sectionKey, // e.g. panel, battery
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ),
      );

      if (sectionValue is Map<String, dynamic>) {
        specs.addAll(
          sectionValue.entries.map((entry) {
            return Padding(
              padding: const EdgeInsets.only(left: 8.0, top: 2.0),
              child: buildSpec('${entry.key}', '${entry.value}'),
            );
          }).toList(),
        );
      }
    });
  }

  return Column(crossAxisAlignment: CrossAxisAlignment.start, children: specs);
}

var r2 = {
  "status": true,
  "message": "Product retrieved successfully",
  "data": {
    "id": 4,
    "subcategory": {"id": 3, "name": "panel"},
    "brand": {"id": 3, "name": "Trina Solar"},
    "name": "Trina Solar Panel 381W Home",
    "serial_number": "PNL-H381-0004",
    "sale_price": 186.69,
    "discounted_price": 168.02,
    "capacity": 381,
    "app_count": 16,
    "type": "product",
    "dynamic_attributes": {
      "main_attributes": {
        "model": "PNL-H381-0004",
        "capacity_w": 381,
        "vmp_v": 36.4,
        "imp_a": 10.7,
        "cell_type": "Monocrystalline",
        "efficiency": 19,
        "warranty": 20,
      },
    },
    "description": "لوح شمسي PNL-H381-0004 بقدرة 381W",
    "main_image": null,
    "gallery": [],
    "related_products": [],
  },
};

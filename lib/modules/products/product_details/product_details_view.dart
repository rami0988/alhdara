import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../resources/color_manager.dart';
import '../../../widgets/widgets.dart';
import '../compare_products/compare_products_view_1.dart';
import '../product_discover/products_model.dart';
import 'product_details_cubit.dart';
import 'product_details_states.dart';

class ProductDetailsView extends StatelessWidget {
  final int id;
  const ProductDetailsView({super.key, required this.id});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProductDetailsCubit()..fetchProductDetails(id),
      child: BlocConsumer<ProductDetailsCubit, ProductDetailsState>(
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
          final cubit = ProductDetailsCubit.get(context);
          return Scaffold(
            appBar: myAppBar(context, 'title', false),
            body: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Builder(
                builder: (_) {
                  if (state is ProductDetailsLoading) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (state is ProductDetailsError) {
                    return Center(child: Text("Error: ${state.error}"));
                  } else if (cubit.productDetail == null) {
                    return const Center(child: Text("No data found"));
                  }
                  final product = cubit.productDetail!;
                  final attrs = product.dynamicAttributes;
                  return SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        //name
                        Text(
                          product.name,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        //images
                        product.gallery.isEmpty
                            ? const Center(child: Text("لا توجد صور متاحة"))
                            : BlocListener<
                              ProductDetailsCubit,
                              ProductDetailsState
                            >(
                              listener: (context, state) {},
                              child: imageSwitcher(
                                context,
                                cubit,
                                product.gallery.map((g) => g.filePath).toList(),
                              ),
                            ),

                        const SizedBox(height: 16),
                        buildSpec("العلامة التجارية", product.brand.name),
                        buildSpec("الفئة", product.subcategory.name),
                        buildSpec("الرقم التسلسلي", product.serialNumber),
                        buildSpec("السعر", "\$${product.salePrice}"),
                        buildSpec("السعر", "\$${product.discountedPrice}"),
                        buildSpec("الكمية المتوافرة", "\$${product.appCount}"),
                        buildSpec("الاستطاعة", "${product.capacity} W"),
                        buildDynamicAttributes(attrs),
                        buildSpec("الوصف", product.description),
                        const SizedBox(height: 20),
                        const Text(
                          "🔗 منتجات متوافقة",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        SizedBox(
                          height: 100, // adjust based on your item height
                          // width: 300,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: product.compatibleProducts.length,
                            itemBuilder: (context, index) {
                              return Padding(
                                padding: const EdgeInsets.only(
                                  right: 8.0,
                                ), // optional spacing
                                child: compatibleItem(
                                  context,
                                  product.compatibleProducts[index],
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 8),
                        //buttons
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
                                        id: product.id,
                                        quantity: quantity,
                                      ),
                                );
                              },
                              child: const Text("إضافة للعربة"),
                            ),
                            //compare button
                            ElevatedButton(
                              onPressed: () {
                                print(product.subcategory.name);
                                navigateTo(
                                  context,
                                  CompareProductsView1(
                                    category: product.subcategory.name,
                                    product1Id: product.id,
                                  ),
                                );
                              },
                              child: const Text("مقارنة"),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        //save button
                        Center(
                          child: BlocConsumer<
                            ProductDetailsCubit,
                            ProductDetailsState
                          >(
                            listener: (context, state) {
                              if (state is ProductSaveSuccess) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('تمت الإضافة بنجاح')),
                                );
                              } else if (state is ProductSaveError) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(state.error)),
                                );
                              }
                            },
                            builder: (context, state) {
                              return ElevatedButton(
                                onPressed:
                                    state is ProductSaveLoading
                                        ? null
                                        : () {
                                          context
                                              .read<ProductDetailsCubit>()
                                              .addToWishlist(id: product.id);
                                        },
                                child:
                                    state is ProductSaveLoading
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

Widget imageSwitcher(context, cubit, List<String> imageUrls) {
  return Column(
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_left, size: 40),
            onPressed:
                cubit.currentImageIndex > 0
                    ? () => cubit.previousImage()
                    : null,
          ),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.grey, width: 5),
            ),
            width: MediaQuery.of(context).size.width * 0.5,
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Image.network(
                imageUrls[cubit.currentImageIndex],
                fit: BoxFit.contain,
                errorBuilder:
                    (context, error, stackTrace) =>
                        const Icon(Icons.broken_image, size: 100),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.arrow_right, size: 40),
            onPressed:
                cubit.currentImageIndex < imageUrls.length - 1
                    ? () => cubit.nextImage(imageUrls.length - 1)
                    : null,
          ),
        ],
      ),
      Text(
        '${cubit.currentImageIndex + 1} / ${imageUrls.length}',
        style: const TextStyle(fontSize: 16),
      ),
    ],
  );
}

Widget buildSpec(String title, String value) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      children: [
        Icon(Icons.label, size: 20, color: ColorManager.greyTransparent),
        const SizedBox(width: 8),
        Text("$title: ", style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(width: 4),
        Expanded(child: Text(value)),
      ],
    ),
  );
}

Widget compatibleItem(BuildContext context, ProductModel product) {
  return InkWell(
    onTap: () {
      navigateTo(context, ProductDetailsView(id: product.id));
    },
    child: SizedBox(
      // ADD this to fix layout width
      width: 250, // Or any fixed width that fits your design
      child: Card(
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 6),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(10)),
          child: Row(
            children: [
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      "${product.subcategory.name} - \$${product.salePrice}",
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
            ],
          ),
        ),
      ),
    ),
  );
}

Widget buildDynamicAttributes(Map<String, dynamic>? attrs) {
  List<Widget> specs = [];

  if (attrs != null && attrs.isNotEmpty) {
    specs.add(
      const Text(
        'مميزات إضافية',
        style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
      ),
    );

    attrs.forEach((key, value) {
      if (value is List && value.isNotEmpty && value.first is! Map) {
        specs.add(
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  key,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                ...value.map<Widget>(
                  (item) => Padding(
                    padding: const EdgeInsets.only(left: 8.0, top: 2.0),
                    child: Text('- $item'),
                  ),
                ),
              ],
            ),
          ),
        );
      } else if (value is List && value.isNotEmpty && value.first is Map) {
        specs.add(
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Text(
              key,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ),
        );

        for (final item in value) {
          if (item is Map<String, dynamic>) {
            final section = item['section'];
            final specsMap = item['specs'];

            if (section != null) {
              specs.add(
                Padding(
                  padding: const EdgeInsets.only(top: 4.0, left: 8.0),
                  child: Text(
                    '- $section',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              );
            }

            if (specsMap is Map<String, dynamic>) {
              specs.add(
                Padding(
                  padding: const EdgeInsets.only(left: 16.0, top: 4.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children:
                        specsMap.entries.map<Widget>((entry) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 2.0),
                            child: buildSpec('${entry.key}', '${entry.value}'),
                          );
                        }).toList(),
                  ),
                ),
              );
            }
          }
        }
      } else if (value is! Map && value is! List) {
        specs.add(buildSpec(key, value.toString()));
      } else if (value is Map<String, dynamic>) {
        specs.add(
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Text(
              key,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ),
        );

        specs.addAll(
          value.entries.map(
            (e) => Padding(
              padding: const EdgeInsets.only(left: 8.0, top: 2.0),
              child: Text('${e.key}: ${e.value}'),
            ),
          ),
        );
      }
    });
  }

  return Column(crossAxisAlignment: CrossAxisAlignment.start, children: specs);
}

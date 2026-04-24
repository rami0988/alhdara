import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../widgets/view_widgets.dart';
import '../../../widgets/widgets.dart';
import '../product_discover/products_view.dart';
import 'industrial_cubit.dart';
import 'industrial_states.dart';

class IndustrialView extends StatelessWidget {
  IndustrialView({super.key});

  final String setsLabel = 'المنظومات';
  final String productsLabel = 'المنتجات';

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create:
          (context) =>
              IndustrialProductsCubit()
                ..fetchPaginatedProducts()
                ..fetchBrands(),
      child: BlocBuilder<IndustrialProductsCubit, IndustrialProductsState>(
        builder: (context, state) {
          final cubit = IndustrialProductsCubit.get(context);
          return Scaffold(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            appBar: myAppBar(context, 'title', true),
            endDrawer: Directionality(
              textDirection: TextDirection.ltr, // Force left-side drawer
              child: myDrawer(context),
            ),
            body: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 12,
              ),
              child: Column(
                children: [
                  colorBar(context),
                  toggleView(context, cubit, 'المنظومات', 'المنتجات'),
                  //was expanded here
                  Expanded(
                    child:
                        cubit.showtext1
                            ? Column(
                              children: [
                                //categories filter
                                SizedBox(
                                  height:
                                      MediaQuery.of(context).size.height * 0.1,

                                  width: MediaQuery.of(context).size.width,
                                  child: SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    child: Row(
                                      children: [
                                        // categories
                                        customDropDown(
                                          context: context,
                                          selectedValue:
                                              cubit.selectedSubCategory,
                                          items: cubit.categories,
                                          onChanged: (String? value) {
                                            cubit.changeSubCategory(value!);
                                          },
                                        ),
                                        // price/capacity filter
                                        customDropDown(
                                          context: context,
                                          selectedValue:
                                              cubit.selectedProductSortOption,
                                          items: cubit.productfilterOptions,
                                          onChanged: (String? value) {
                                            cubit.changeProductFilter(value!);
                                          },
                                        ),
                                        // brand filter
                                        customDropDown(
                                          context: context,
                                          selectedValue:
                                              cubit.brandNames.isNotEmpty
                                                  ? cubit.selectedBrand
                                                  : 'كل العلامات التجارية',
                                          items:
                                              cubit.brandNames.isNotEmpty
                                                  ? cubit.brandNames
                                                  : ['كل العلامات التجارية'],
                                          onChanged: (String? value) {
                                            if (value != null) {
                                              cubit.changeBrandFilter(value);
                                            }
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                ),

                                Expanded(
                                  child: paginatedListBuilder(
                                    context,
                                    cubit,
                                    state,
                                    cubit.products,
                                    (context, item) =>
                                        productItem(item, context, cubit),
                                    cubit.currentPage,
                                    cubit.lastPage,
                                    cubit.goToPageProduct,
                                  ),
                                ),
                              ],
                            )
                            : Column(
                              children: [
                                // Filters row for sets
                                SizedBox(
                                  height:
                                      MediaQuery.of(context).size.height * 0.1,
                                  width: MediaQuery.of(context).size.width,
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceAround,
                                    children: [
                                      // Set filter dropdown (existing)
                                      customDropDown(
                                        context: context,
                                        selectedValue: cubit.selectedSetFilter,
                                        items: cubit.setFilterOptions,
                                        onChanged: (String? value) {
                                          cubit.changeSetFilter(value!);
                                        },
                                      ),
                                      // Brand filter dropdown (NEW)
                                      customDropDown(
                                        context: context,
                                        selectedValue:
                                            cubit.brandNames.isNotEmpty
                                                ? cubit.selectedSetBrand
                                                : 'كل العلامات التجارية',
                                        items:
                                            cubit.brandNames.isNotEmpty
                                                ? cubit.brandNames
                                                : ['كل العلامات التجارية'],
                                        onChanged: (String? value) {
                                          if (value != null) {
                                            cubit.changeSetBrandFilter(value);
                                          }
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                                Expanded(
                                  child: paginatedGridBuilder(
                                    context,
                                    cubit,
                                    state,
                                    cubit.sets,
                                    (context, item) =>
                                        setItem(item, context, cubit),
                                    cubit.currentPageSet,
                                    cubit.lastPageSet,
                                    cubit.goToPageSet,
                                  ),
                                ),
                              ],
                            ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

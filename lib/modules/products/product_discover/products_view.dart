import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../resources/color_manager.dart';
import '../../../widgets/view_widgets.dart';
import '../../../widgets/widgets.dart';
import '../sales/sales_view.dart';
import 'products_cubit.dart';
import 'products_states.dart';

class ProductsView extends StatelessWidget {
  ProductsView({super.key});

  final String setsLabel = 'المنظومات';
  final String productsLabel = 'المنتجات';

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create:
          (context) =>
              ProductsCubit()
                ..fetchPaginatedProducts()
                ..fetchBrands(),
      child: BlocBuilder<ProductsCubit, ProductsState>(
        builder: (context, state) {
          final cubit = ProductsCubit.get(context);
          return Scaffold(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            appBar: myAppBar(context, 'title', true),
            endDrawer: Directionality(
              textDirection: TextDirection.ltr, // Force left-side drawer
              child: myDrawer(context),
            ),
            // drawer: myDrawer(context),
            floatingActionButton: FloatingActionButton(
              shape: CircleBorder(),
              child: Icon(Icons.local_offer_outlined),
              onPressed: () {
                final currentLabel =
                    cubit.showtext1 ? productsLabel : setsLabel;
                print(currentLabel);
                navigateTo(context, SalesView(type: currentLabel));
              },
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

Widget paginatedListBuilder(
  BuildContext context,
  dynamic cubit,
  dynamic state,
  List items,
  Widget Function(BuildContext, dynamic) itemWidgetBuilder,
  int currentPage,
  int lastPage,
  void Function(int page) onPageChanged,
) {
  return Column(
    children: [
      Expanded(
        child:
            items.isEmpty
                ? Center(child: Text('The list is empty.'))
                : ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return itemWidgetBuilder(context, item);
                  },
                ),
      ),
      if (state is LoadingMore || state is LoadingState)
        const Padding(
          padding: EdgeInsets.all(12),
          child: CircularProgressIndicator(),
        ),
      lastPage == 1
          ? SizedBox.shrink()
          : paginationBar(
            context: context,
            currentPage: currentPage,
            lastPage: lastPage,
            onPageChanged: onPageChanged,
          ),
    ],
  );
}

Widget paginatedGridBuilder(
  BuildContext context,
  dynamic cubit,
  dynamic state,
  List items,
  Widget Function(BuildContext, dynamic) itemWidgetBuilder,
  int currentPage,
  int lastPage,
  void Function(int page) onPageChanged,
) {
  return Column(
    children: [
      Expanded(
        child: GridView.builder(
          shrinkWrap: true,
          physics: const BouncingScrollPhysics(),
          itemCount: items.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            childAspectRatio: 0.6,
          ),
          itemBuilder: (context, index) {
            final item = items[index];
            return itemWidgetBuilder(context, item);
          },
        ),
      ),
      if (state is LoadingMore || state is LoadingState)
        const Padding(
          padding: EdgeInsets.all(12),
          child: CircularProgressIndicator(),
        ),
      lastPage == 1
          ? SizedBox.shrink()
          : paginationBar(
            context: context,
            currentPage: currentPage,
            lastPage: lastPage,
            onPageChanged: onPageChanged,
          ),
    ],
  );
}

Widget paginationBar({
  required BuildContext context,
  required int currentPage,
  required int lastPage,
  required void Function(int page) onPageChanged,
}) {
  final isDarkMode = Theme.of(context).brightness == Brightness.dark;
  List<Widget> pages = [];

  for (int i = 1; i <= lastPage; i++) {
    pages.add(
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 5),
        child: InkWell(
          onTap: () => onPageChanged(i),
          child: highlightedText(
            ' $i ',
            currentPage == i ? ColorManager.blue : ColorManager.greyTransparent,
            currentPage == i ? Colors.white : Colors.black,
          ),
        ),
      ),
    );
  }

  return Wrap(
    alignment: WrapAlignment.center,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      // Previous button
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Opacity(
          opacity: currentPage > 1 ? 1.0 : 0.0,
          child: IgnorePointer(
            ignoring: currentPage <= 1,
            child: TextButton(
              onPressed: () => onPageChanged(currentPage - 1),
              child: Text(
                'الصفحة السابقة',
                style: TextStyle(
                  color: isDarkMode ? Colors.white : Colors.black,
                ),
              ),
            ),
          ),
        ),
      ),

      // Page numbers
      ...pages,

      // Next button
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Opacity(
          opacity: currentPage < lastPage ? 1.0 : 0.0,
          child: IgnorePointer(
            ignoring: currentPage >= lastPage,
            child: TextButton(
              onPressed: () => onPageChanged(currentPage + 1),
              child: Text(
                'الصفحة التالية',
                style: TextStyle(
                  color: isDarkMode ? Colors.white : Colors.black,
                ),
              ),
            ),
          ),
        ),
      ),
    ],
  );
}































// Widget paginationBarItem1(cubit, [String? type]) {
//   List<Widget> pages = [];

//   for (int i = 1; i <= cubit.lastPage; i++) {
//     pages.add(
//       Padding(
//         padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 5),
//         child: InkWell(
//           onTap: () => cubit.goToItem1Page(i),
//           child: highlightedText(
//             ' $i ',
//             cubit.currentPage == i
//                 ? ColorManager.blue
//                 : ColorManager.greyTransparent,
//             cubit.currentPage == i ? Colors.white : Colors.black,
//           ),
//         ),
//       ),
//     );
//   }

//   return Wrap(
//     alignment: WrapAlignment.center,
//     crossAxisAlignment: WrapCrossAlignment.center,
//     children: [
//       Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 4),
//         child: Opacity(
//           opacity: cubit.currentPage > 1 ? 1.0 : 0.0,
//           child: IgnorePointer(
//             ignoring: cubit.currentPage <= 1,
//             child: TextButton(
//               onPressed: () => cubit.goToItem1Page(cubit.currentPage - 1),
//               child: const Text('السابق'),
//             ),
//           ),
//         ),
//       ),

//       ...pages,

//       Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 4),
//         child: Opacity(
//           opacity: cubit.currentPage < cubit.lastPage ? 1.0 : 0.0,
//           child: IgnorePointer(
//             ignoring: cubit.currentPage >= cubit.lastPage,
//             child: TextButton(
//               onPressed: () => cubit.goToItem1Page(cubit.currentPage + 1),
//               child: const Text('التالي'),
//             ),
//           ),
//         ),
//       ),
//     ],
//   );
// }

// Widget paginationBarItem2(cubit, [String? type]) {
//   List<Widget> pages = [];

//   for (int i = 1; i <= cubit.lastPageSet; i++) {
//     pages.add(
//       Padding(
//         padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 5),
//         child: InkWell(
//           onTap: () => cubit.goToItem2Page(i),
//           child: highlightedText(
//             ' $i ',
//             cubit.currentPageSet == i
//                 ? ColorManager.blue
//                 : ColorManager.greyTransparent,
//             cubit.currentPageSet == i ? Colors.white : Colors.black,
//           ),
//         ),
//       ),
//     );
//   }

//   return Wrap(
//     alignment: WrapAlignment.center,
//     crossAxisAlignment: WrapCrossAlignment.center,
//     children: [
//       Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 4),
//         child: Opacity(
//           opacity: cubit.currentPageSet > 1 ? 1.0 : 0.0,
//           child: IgnorePointer(
//             ignoring: cubit.currentPageSet <= 1,
//             child: TextButton(
//               onPressed: () => cubit.goToItem2Page(cubit.currentPageSet - 1),
//               child: const Text('السابق'),
//             ),
//           ),
//         ),
//       ),

//       ...pages,

//       Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 4),
//         child: Opacity(
//           opacity: cubit.currentPageSet < cubit.lastPageSet ? 1.0 : 0.0,
//           child: IgnorePointer(
//             ignoring: cubit.currentPageSet >= cubit.lastPageSet,
//             child: TextButton(
//               onPressed: () => cubit.goToItem2Page(cubit.currentPageSet + 1),
//               child: const Text('التالي'),
//             ),
//           ),
//         ),
//       ),
//     ],
//   );
// }


// Widget paginatedListBuilder(
//   BuildContext context,
//   cubit,
//   state,
//   List items,
//   Widget Function(BuildContext, dynamic) itemWidgetBuilder,
// ) {
//   return Column(
//     children: [
//       Expanded(
//         child: ListView.builder(
//           itemCount: items.length,
//           itemBuilder: (context, index) {
//             final item = items[index];
//             return itemWidgetBuilder(context, item);
//           },
//         ),
//       ),
//       if (state is LoadingMore || state is LoadingState)
//         Padding(
//           padding: EdgeInsets.all(12),
//           child: CircularProgressIndicator(),
//         ),
//       paginationBarItem1(cubit),
//     ],
//   );
// }

// Widget paginatedGridBuilder(
//   BuildContext context,
//   cubit,
//   state,
//   List items,
//   Widget Function(BuildContext, dynamic) itemWidgetBuilder,
// ) {
//   return Column(
//     children: [
//       Expanded(
//         child: GridView.builder(
//           shrinkWrap: true,
//           physics: const BouncingScrollPhysics(),
//           itemCount: items.length,
//           gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//             crossAxisCount: 2, // number of columns
//             crossAxisSpacing: 8,
//             mainAxisSpacing: 8,
//             childAspectRatio: 0.6, // adjust to fit your card layout
//           ),
//           itemBuilder: (context, index) {
//             final item = items[index];
//             return itemWidgetBuilder(context, item);
//           },
//         ),
//       ),
//       if (state is LoadingMore || state is LoadingState)
//         Padding(
//           padding: EdgeInsets.all(12),
//           child: CircularProgressIndicator(),
//           //  productsFiller(context),
//         ),
//       paginationBarItem2(cubit, 'المنظومات'),
//     ],
//   );
// }

// Widget paginatedListBuilder(
//   BuildContext context,
//   cubit,
//   state,
//   List items,
//   Widget Function(BuildContext, dynamic) itemWidgetBuilder,
//   String type,
// ) {
//   return Column(
//     children: [
//       Expanded(
//         child: ListView.builder(
//           itemCount: items.length,
//           itemBuilder: (context, index) {
//             final item = items[index];
//             return itemWidgetBuilder(context, item);
//           },
//         ),
//       ),
//       if (state is LoadingMore || state is LoadingState)
//         Padding(
//           padding: EdgeInsets.all(12),
//           child: CircularProgressIndicator(),
//         ),
//       paginationBar(cubit, "المنظومات"),
//     ],
//   );
// }

// Widget paginatedGridBuilder(
//   BuildContext context,
//   cubit,
//   state,
//   List items,
//   Widget Function(BuildContext, dynamic) itemWidgetBuilder,
//   String type,
// ) {
//   return Column(
//     children: [
//       Expanded(
//         child: GridView.builder(
//           shrinkWrap: true,
//           physics: const BouncingScrollPhysics(),
//           itemCount: items.length,
//           gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//             crossAxisCount: 2, // number of columns
//             crossAxisSpacing: 8,
//             mainAxisSpacing: 8,
//             childAspectRatio: 0.6, // adjust to fit your card layout
//           ),
//           itemBuilder: (context, index) {
//             final item = items[index];
//             return itemWidgetBuilder(context, item);
//           },
//         ),
//       ),
//       if (state is LoadingMore || state is LoadingState)
//         Padding(
//           padding: EdgeInsets.all(12),
//           child: CircularProgressIndicator(),
//           //  productsFiller(context),
//         ),
//       paginationBar(cubit, type),
//     ],
//   );
// }







// Widget paginatedProductsBuilder(products, cubit, BuildContext context, state) {
//   return Column(
//     children: [
//       Expanded(
//         child: ListView.builder(
//           itemCount: products.length,
//           itemBuilder: (context, index) {
//             final product = products[index];
//             return productItem(product, context, cubit);
//           },
//         ),
//       ),
//       if (state is LoadingMore || state is LoadingState)
//         Padding(
//           padding: EdgeInsets.all(12),
//           child: CircularProgressIndicator(),
//           //  productsFiller(context),
//         ),
//       paginationBarItem1(cubit, 'المنتجات'),
//     ],
//   );
// }

// Widget paginatedSetsBuilder(sets, cubit, BuildContext context, state) {
//   return Column(
//     children: [
//       Expanded(
//         child: GridView.builder(
//           shrinkWrap: true,
//           physics: const BouncingScrollPhysics(),
//           itemCount: sets.length,
//           gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//             crossAxisCount: 2, // number of columns
//             crossAxisSpacing: 8,
//             mainAxisSpacing: 8,
//             childAspectRatio: 0.6, // adjust to fit your card layout
//           ),
//           itemBuilder: (context, index) => setItem(sets[index], context, cubit),
//         ),
//       ),
//       if (state is LoadingMore || state is LoadingState)
//         Padding(
//           padding: EdgeInsets.all(12),
//           child: CircularProgressIndicator(),
//           //  productsFiller(context),
//         ),
//       paginationBarItem2(cubit, 'المنظومات'),
//     ],
//   );
// }


// Widget reusablePaginationBar(cubit) {
//   List<Widget> pages = [];

//   for (int i = 1; i <= cubit.lastPage; i++) {
//     pages.add(
//       Padding(
//         padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 5),
//         child: InkWell(
//           onTap: () => cubit.goToPage(i),
//           child: highlightedText(
//             ' $i ',
//             cubit.currentPage == i
//                 ? ColorManager.blue
//                 : ColorManager.greyTransparent,
//             cubit.currentPage == i ? Colors.white : Colors.black,
//           ),
//         ),
//       ),
//     );
//   }

//   return Wrap(
//     alignment: WrapAlignment.center,
//     crossAxisAlignment: WrapCrossAlignment.center,
//     children: [
//       Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 4),
//         child: Opacity(
//           opacity: cubit.currentPage > 1 ? 1.0 : 0.0,
//           child: IgnorePointer(
//             ignoring: cubit.currentPage <= 1,
//             child: TextButton(
//               onPressed: () => cubit.goToPage(cubit.currentPage - 1),
//               child: const Text('السابق'),
//             ),
//           ),
//         ),
//       ),

//       ...pages,

//       Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 4),
//         child: Opacity(
//           opacity: cubit.currentPage < cubit.lastPage ? 1.0 : 0.0,
//           child: IgnorePointer(
//             ignoring: cubit.currentPage >= cubit.lastPage,
//             child: TextButton(
//               onPressed: () => cubit.goToPage(cubit.currentPage + 1),
//               child: const Text('التالي'),
//             ),
//           ),
//         ),
//       ),
//     ],
//   );
// }

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:final_project_user/widgets/filler_widgets.dart';
import '../../../widgets/view_widgets.dart';
import '../../../widgets/widgets.dart';
import '../product_discover/products_view.dart';
import 'compare_products_cubit.dart';
import 'compare_products_states.dart';
import 'compare_products_view_2.dart';

class CompareProductsView1 extends StatelessWidget {
  final int product1Id;
  final String category;

  const CompareProductsView1({
    super.key,
    required this.category,
    required this.product1Id,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create:
          (context) =>
              CompareProductsCubit()
                ..fetchPaginatedProducts(subcategory: category),
      child: BlocBuilder<CompareProductsCubit, CompareProductsState>(
        builder: (context, state) {
          final cubit = CompareProductsCubit.get(context);
          return Scaffold(
            appBar: myAppBar(context, 'compare1', false),
            body: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 12,
              ),
              child:
                  state is CompareProductsLoading
                      ? productsLoadingShimmer(context)
                      : Expanded(
                        child: paginatedListBuilder(
                          context,
                          cubit,
                          state,
                          cubit.products,
                          (context, item) => productItem(
                            item,
                            context,
                            cubit,
                            onTap: () {
                              navigateTo(
                                context,
                                CompareProductsView2(
                                  product1Id: product1Id,
                                  product2Id: item.id,
                                ),
                              );
                            },
                          ),
                          cubit.currentPageProduct,
                          cubit.lastPageProduct,
                          cubit.goToPageProduct,
                        ),
                      ),
            ),
          );
        },
      ),
    );
  }
}

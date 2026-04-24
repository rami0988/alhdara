import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:final_project_user/widgets/filler_widgets.dart';
import '../../../widgets/view_widgets.dart';
import '../../../widgets/widgets.dart';
import '../product_discover/products_view.dart';
import 'sales_cubit.dart';
import 'sales_states.dart';

class SalesView extends StatelessWidget {
  final String type;
  const SalesView({super.key, required this.type});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SalesCubit()..fetchSales(type),
      child: BlocBuilder<SalesCubit, SalesState>(
        builder: (context, state) {
          final cubit = SalesCubit.get(context);
          return Scaffold(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            appBar: myAppBar(context, 'title', false),
            body: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 12,
              ),
              child: Column(
                children: [
                  Expanded(
                    child: Builder(
                      builder: (context) {
                        if (state is LoadingState) {
                          // Show shimmer while loading
                          return type == 'المنتجات'
                              ? productsLoadingShimmer(context)
                              : productsLoadingShimmer(
                                context,
                              ); // Optional shimmer for sets
                        } else {
                          // Show actual paginated UI
                          return type == 'المنتجات'
                              ? paginatedListBuilder(
                                context,
                                cubit,
                                state,
                                cubit.filteredList,
                                (context, item) =>
                                    productItem(item, context, cubit),
                                cubit.currentPage,
                                cubit.lastPage,
                                cubit.goToPageProduct,
                              )
                              : paginatedGridBuilder(
                                context,
                                cubit,
                                state,
                                cubit.filteredSets,
                                (context, item) =>
                                    setItem(item, context, cubit),
                                cubit.currentPageSet,
                                cubit.lastPageSet,
                                cubit.goToPageSet,
                              );
                        }
                      },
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

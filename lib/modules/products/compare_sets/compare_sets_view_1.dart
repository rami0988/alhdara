import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../widgets/filler_widgets.dart';
import '../../../widgets/view_widgets.dart';
import '../../../widgets/widgets.dart';
import '../product_discover/products_view.dart';
import 'compare_sets_cubit.dart';
import 'compare_sets_states.dart';
import 'compare_sets_view_2.dart';

class CompareSetsView1 extends StatelessWidget {
  final int set1Id;

  const CompareSetsView1({super.key, required this.set1Id});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => CompareSetsCubit()..fetchPaginatedSets(),
      child: BlocBuilder<CompareSetsCubit, CompareSetsState>(
        builder: (context, state) {
          final cubit = CompareSetsCubit.get(context);
          return Scaffold(
            appBar: myAppBar(context, 'compare1', true),
            body: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 12,
              ),
              child:
                  state is CompareSetsLoading
                      ? productsLoadingShimmer(context)
                      : Expanded(
                        child: paginatedGridBuilder(
                          context,
                          cubit,
                          state,
                          cubit.sets,
                          (context, item) => setItem(
                            item,
                            context,
                            cubit,
                            onTap: () {
                              navigateTo(
                                context,
                                CompareSetsView2(
                                  set1Id: set1Id,
                                  set2Id: item.id,
                                ),
                              );
                            },
                          ),
                          cubit.currentPageSet,
                          cubit.lastPageSet,
                          cubit.goToPageSet,
                        ),
                      ),
            ),
          );
        },
      ),
    );
  }
}

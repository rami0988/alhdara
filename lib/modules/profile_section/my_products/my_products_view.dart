import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../widgets/filler_widgets.dart';
import '../../../widgets/view_widgets.dart';
import '../../../widgets/widgets.dart';
import 'my_products_cubit.dart';
import 'my_products_states.dart';

class MyProductsView extends StatelessWidget {
  MyProductsView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => MyProductsCubit()..fetchProducts(),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Scaffold(
          appBar: myAppBar(context, 'title', false),
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Expanded(
                  child: BlocConsumer<MyProductsCubit, MyProductsState>(
                    listener: (context, state) {},
                    builder: (context, state) {
                      final cubit = context.watch<MyProductsCubit>();
                      if (state is MyProductsLoading) {
                        return productsLoadingShimmer(context);
                      }

                      return productsBuilder(
                        cubit.products,
                        cubit,
                        context,
                        state,
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

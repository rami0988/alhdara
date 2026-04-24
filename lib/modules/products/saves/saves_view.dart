import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:final_project_user/widgets/filler_widgets.dart';
import '../../../widgets/view_widgets.dart';
import '../../../widgets/widgets.dart';
import 'saves_cubit.dart';
import 'saves_model.dart';
import 'saves_states.dart';

class SavesView extends StatelessWidget {
  SavesView({super.key});

  final String setsLabel = 'المنظومات';
  final String productsLabel = 'المنتجات';

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SavesCubit()..fetchProducts(),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Scaffold(
          appBar: myAppBar(context, 'title', true),
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                BlocBuilder<SavesCubit, SavesState>(
                  builder: (context, state) {
                    final cubit = context.watch<SavesCubit>();

                    return toggleView(context, cubit, setsLabel, productsLabel);
                  },
                ),
                Expanded(
                  child: BlocConsumer<SavesCubit, SavesState>(
                    listener: (context, state) {
                      if (state is DeleteSuccess) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('تم حذف المنتج بنجاح'),
                            backgroundColor: Colors.green,
                          ),
                        );
                      } else if (state is DeleteError) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('خطأ: ${state.message}'),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    },
                    builder: (context, state) {
                      final cubit = context.watch<SavesCubit>();
                      if (state is SavesLoading) {
                        return productsLoadingShimmer(context);
                      }

                      return cubit.showtext1
                          ? savedProductBuilder(cubit.products, cubit, context)
                          : savedSetsBuilder(cubit.sets, cubit, context, state);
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

Widget savedProductBuilder(
  List<SavedProductModel> products,
  dynamic cubit,
  BuildContext context,
) {
  return ListView.builder(
    itemCount: products.length,
    itemBuilder: (context, index) {
      final savedProduct = products[index];
      final product = savedProduct.product;

      return Dismissible(
        key: ValueKey('product_${savedProduct.saveId}'),
        background: Container(
          alignment: Alignment.centerRight,
          color: Colors.red,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: const Icon(Icons.delete, color: Colors.white),
        ),
        direction: DismissDirection.endToStart,
        confirmDismiss: (direction) async {
          return (await showBaseConfirmationDialog(
                context: context,
                title: 'تأكيد الحذف',
                message: 'هل أنت متأكد أنك تريد حذف هذا المنتج من المفضلة؟',
              )) ??
              false;
        },
        onDismissed: (direction) {
          cubit.deleteFromWishlist(id: savedProduct.saveId);
          cubit.products.removeAt(index);
        },
        child: productItem(product, context, cubit),
      );
    },
  );
}

//
Widget savedSetsBuilder(
  List<SavedSetModel> sets,
  dynamic cubit,
  BuildContext context,
  dynamic state,
) {
  return state is SavesLoading
      ? productsLoadingShimmer(context)
      : GridView.builder(
        shrinkWrap: true,
        physics: const BouncingScrollPhysics(),
        itemCount: sets.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
          childAspectRatio: 0.6,
        ),
        itemBuilder: (context, index) {
          final savedSet = sets[index];
          final setModel = savedSet.product;

          return Dismissible(
            key: ValueKey('set_${savedSet.savedProductId}'),
            direction: DismissDirection.endToStart,
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              color: Colors.red,
              child: const Icon(Icons.delete, color: Colors.white),
            ),
            confirmDismiss: (direction) async {
              return await showDialog<bool>(
                    context: context,
                    builder:
                        (context) => AlertDialog(
                          title: const Text('تأكيد الحذف'),
                          content: const Text(
                            'هل أنت متأكد أنك تريد حذف هذه المنظومة من المفضلة؟',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.of(context).pop(false),
                              child: const Text('إلغاء'),
                            ),
                            TextButton(
                              onPressed: () => Navigator.of(context).pop(true),
                              child: const Text('حذف'),
                            ),
                          ],
                        ),
                  ) ??
                  false;
            },
            onDismissed: (direction) {
              sets.removeAt(index); // update UI immediately
              cubit.deleteFromWishlist(
                id: savedSet.savedProductId,
              ); // delete from backend
            },
            child: SizedBox.expand(child: setItem(setModel, context, cubit)),
          );
        },
      );
}

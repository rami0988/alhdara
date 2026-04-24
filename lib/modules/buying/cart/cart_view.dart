import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:final_project_user/widgets/filler_widgets.dart';
import '../../../resources/color_manager.dart';
import '../../../widgets/widgets.dart';
import '../../products/product_details/product_details_view.dart';
import '../../products/set_details/set_details_view.dart';
import 'cart_cubit.dart';
import 'cart_model.dart';
import 'cart_states.dart';

class CartView extends StatelessWidget {
  const CartView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => CartCubit()..fetchCartItems2(),
      child: BlocConsumer<CartCubit, CartState>(
        listener: (context, state) {
          if (state is ConfirmCartSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('تم تأكيد الطلب بنجاح'),
                duration: Duration(seconds: 2),
              ),
            );
          } else if (state is ConfirmCartError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('فشل تأكيد الطلب'),
                duration: Duration(seconds: 2),
              ),
            );
          } else if (state is DeleteSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('تم حذف العنصر من العربة'),
                duration: Duration(seconds: 2),
              ),
            );
          } else if (state is DeleteError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                duration: const Duration(seconds: 2),
              ),
            );
          } else if (state is EditSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('تم تحديث الكمية'),
                duration: Duration(seconds: 2),
              ),
            );
          } else if (state is EditError) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('فشل تعديل الكمية'),
                duration: Duration(seconds: 2),
              ),
            );
          }
        },
        builder: (context, state) {
          final cubit = CartCubit.get(context);
          return Scaffold(
            appBar: AppBar(title: const Text("العربة"), centerTitle: true),
            body: Column(
              children: [
                Expanded(
                  child: cartItemsBuilder(
                    cubit.cartItems2,
                    cubit,
                    context,
                    state,
                  ),
                ),
                Card(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "الإجمالي:",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          "\$${cubit.totalPrice.toStringAsFixed(2)}",
                          style: const TextStyle(
                            fontSize: 18,
                            color: ColorManager.blue,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: ElevatedButton(
                    onPressed:
                        cubit.cartItems2.isEmpty
                            ? null
                            : () => showConfirmationDialog(
                              context: context,
                              title: 'تأكيد الطلب',
                              message: 'هل أنت متأكد من تأكيد الطلب؟',
                              onConfirm: () => cubit.confirmCart(),
                            ),
                    child: const Text("تأكيد الطلب"),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

Widget cartItemWidget(
  BuildContext context,
  CartItemModel cartItem,
  int index,
  CartCubit cubit,
) {
  return InkWell(
    onTap: () {
      cartItem.product.type == 'product'
          ? navigateTo(context, ProductDetailsView(id: cartItem.product.id))
          : navigateTo(context, SetsDetailsView(id: cartItem.product.id));
    },
    child: Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListTile(
        leading:
            cartItem.product.mainImage != null
                ? circularImage(
                  context,
                  cartItem.product.mainImage!.filePath,
                  40,
                )
                : const Icon(Icons.image_not_supported, size: 30),
        title: Row(
          children: [
            Expanded(child: Text(cartItem.product.name)),
            BlocBuilder<CartCubit, CartState>(
              buildWhen: (previous, current) => current is EditSuccess,
              builder: (context, state) {
                return Text(
                  '  x${cubit.cartItems2[index].quantity}',
                  style: const TextStyle(color: ColorManager.blue),
                );
              },
            ),
          ],
        ),
        subtitle:
            cartItem.product.discountedPrice == 0
                ? highlightedText(
                  "${cartItem.product.salePrice} \$",
                  Colors.transparent,
                  Colors.green,
                )
                : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "${cartItem.product.salePrice} \$",
                      style: TextStyle(
                        color: Colors.red,
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                    Icon(Icons.arrow_forward_rounded),
                    Text(
                      "${cartItem.product.discountedPrice} \$",
                      style: TextStyle(color: Colors.green),
                    ),
                  ],
                ),

        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.orange),
              onPressed: () {
                showQuantityDialog(
                  context: context,
                  initialQuantity: cartItem.quantity,
                  onConfirm:
                      (quantity) =>
                          cubit.editCart(id: cartItem.id, quantity: quantity),
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed:
                  () => showConfirmationDialog(
                    context: context,
                    title: 'تأكيد الحذف',
                    message:
                        'هل أنت متأكد أنك تريد إزالة هذا العنصر من العربة؟',
                    onConfirm: () => cubit.deleteFromCart(id: cartItem.id),
                  ),
            ),
          ],
        ),
      ),
    ),
  );
}

//
Widget cartItemsBuilder(
  List<CartItemModel> items,
  CartCubit cubit,
  BuildContext context,
  CartState state,
) {
  if (state is CartLoading) return productsLoadingShimmer(context);

  if (items.isEmpty) {
    return const Center(child: Text("Your cart is empty."));
  }

  return ListView.builder(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    itemCount: items.length,
    itemBuilder: (context, index) {
      return cartItemWidget(context, items[index], index, cubit);
    },
    shrinkWrap: true,
    physics: const BouncingScrollPhysics(),
  );
}

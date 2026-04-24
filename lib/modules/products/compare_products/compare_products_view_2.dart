import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../widgets/view_widgets.dart';
import '../../../widgets/widgets.dart';
import 'compare_products_cubit.dart';
import 'compare_products_states.dart';

class CompareProductsView2 extends StatelessWidget {
  final int product1Id;
  final int product2Id;
  const CompareProductsView2({
    super.key,
    required this.product2Id,
    required this.product1Id,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create:
          (_) =>
              CompareProductsCubit()
                ..fetchBothProductDetails(product1Id, product2Id),
      child: BlocBuilder<CompareProductsCubit, CompareProductsState>(
        builder: (context, state) {
          final cubit = CompareProductsCubit.get(context);

          if (state is CompareProductsLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is CompareProductsError) {
            return Center(child: Text("Error: ${state.error}"));
          } else if (cubit.product1 == null || cubit.product2 == null) {
            return const Center(child: Text("No data found"));
          }

          final p1 = cubit.product1!;
          final p2 = cubit.product2!;

          return Scaffold(
            appBar: AppBar(),
            body: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                smallTitle("🔍 مقارنة المنتجات"),
                const SizedBox(height: 16),
                buildComparisonRow("اسم المنتج", p1.name, p2.name),
                buildComparisonRow(
                  "السعر",
                  "\$${p1.salePrice}",
                  "\$${p2.salePrice}",
                ),
                buildComparisonRow(
                  "العلامة التجارية",
                  "${p1.brand.name}",
                  "${p2.brand.name}",
                ),
                buildComparisonRow(
                  "السعر بعد التخفيض",
                  "\$${p1.discountedPrice}",
                  "\$${p2.discountedPrice}",
                ),
                buildComparisonRow(
                  "الاستطاعة",
                  "${p1.capacity} W",
                  "${p2.capacity} W",
                ),
                buildComparisonRow("نوع المنتج", "${p1.type}", "${p2.type}"),
                buildComparisonRow(
                  "الوصف",
                  "${p1.description}",
                  "${p2.description}",
                ),
                const SizedBox(height: 20),
              ],
            ),
          );
        },
      ),
    );
  }
}

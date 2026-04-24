import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../widgets/view_widgets.dart';
import '../../../widgets/widgets.dart';
import 'compare_sets_cubit.dart';
import 'compare_sets_states.dart';

class CompareSetsView2 extends StatelessWidget {
  final int set1Id;
  final int set2Id;

  const CompareSetsView2({
    super.key,
    required this.set1Id,
    required this.set2Id,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CompareSetsCubit()..fetchBothSetDetails(set1Id, set2Id),
      child: BlocBuilder<CompareSetsCubit, CompareSetsState>(
        builder: (context, state) {
          final cubit = CompareSetsCubit.get(context);

          if (state is CompareSetsLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is CompareSetsError) {
            return Center(child: Text("Error: ${state.error}"));
          } else if (cubit.set1 == null || cubit.set2 == null) {
            return const Center(child: Text("No data found"));
          }

          final s1 = cubit.set1!;
          final s2 = cubit.set2!;

          return Scaffold(
            appBar: AppBar(title: const Text("Compare Energy Systems")),
            body: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                smallTitle("⚡ Set Comparison"),
                const SizedBox(height: 16),
                buildComparisonRow("اسم المنتج", s1.name, s2.name),
                buildComparisonRow(
                  "العلامة التجارية",
                  "${s1.brand.name}",
                  "${s2.brand.name}",
                ),
                buildComparisonRow(
                  "السعر",
                  "\$${s1.salePrice}",
                  "\$${s2.salePrice}",
                ),
                buildComparisonRow(
                  "السعر بعد التخفيض",
                  "${s1.discountedPrice}",
                  "${s2.discountedPrice}",
                ),
                buildComparisonRow(
                  "الاستطاعة",
                  "${s1.capacity} W",
                  "${s2.capacity} W",
                ),
                buildComparisonRow("نوع المنتج", "${s1.type}", "${s2.type}"),
                buildComparisonRow(
                  "الوصف",
                  "${s1.description}",
                  "${s2.description}",
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

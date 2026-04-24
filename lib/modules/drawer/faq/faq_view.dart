import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../resources/color_manager.dart';
import '../../../widgets/widgets.dart';
import '../../products/product_discover/products_view.dart';
import 'faq_cubit.dart';
import 'faq_states.dart';

class FaqView extends StatelessWidget {
  const FaqView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => FaqCubit()..fetchQuestions(),
      child: BlocBuilder<FaqCubit, FaqStates>(
        builder: (context, state) {
          final cubit = FaqCubit.get(context);

          return Scaffold(
            appBar: AppBar(
              title: const Text('الأسئلة الشائعة'),
              actions: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 50.0),
                  child: Image.asset(
                    'assets/images/group_4.png',
                    height: AppBar().preferredSize.height * 0.5,
                  ),
                ),
              ],
            ),
            body: paginatedListBuilder(
              context,
              cubit,
              state,
              cubit.faqItems,
              (context, item) {
                final isExpanded = cubit.expandedId == item.id;
                return faqItem(
                  faq: item,
                  context: context,
                  isExpanded: isExpanded,
                  onToggle: () => cubit.toggleItemById(item.id),
                );
              },
              cubit.currentPage,
              cubit.lastPage,
              cubit.goToPage,
            ),
          );
        },
      ),
    );
  }
}

Widget faqItem({
  required dynamic faq,
  required BuildContext context,
  required bool isExpanded,
  required VoidCallback onToggle,
}) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      ListTile(
        title: Text(
          faq.question,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        leading: IconButton(
          icon: highlightedIcon(
            isExpanded ? ColorManager.blue : ColorManager.yellow,
            ColorManager.greyTransparent,
            isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
            20,
          ),
          onPressed: onToggle,
        ),
      ),
      if (isExpanded)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Text(faq.answer, style: const TextStyle(fontSize: 15)),
        ),
      const Divider(
        color: ColorManager.greyTransparent,
        indent: 10,
        endIndent: 10,
      ),
    ],
  );
}

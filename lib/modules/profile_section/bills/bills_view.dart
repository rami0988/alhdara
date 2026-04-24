import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'bills_cubit.dart';
import 'bills_states.dart';

class BillsView extends StatelessWidget {
  const BillsView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create:
          (context) =>
              BillsCubit()
                ..fetchPaginatedBills(isInitial: true), // Added isInitial: true
      child: BlocBuilder<BillsCubit, BillsState>(
        builder: (context, state) {
          final cubit = BillsCubit.get(context);
          return Scaffold(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            appBar: AppBar(),
            body: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 12,
              ),
              child: Column(
                children: [
                  Expanded(
                    child: paginatedBillssBuilder(
                      cubit.bills,
                      cubit,
                      context,
                      state,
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

Widget billItem(cubit, bill, BuildContext context) {
  return Card(
    margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    elevation: 3,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Bill ID: ${bill.id}",
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text("Type: ${bill.billableType}"),
          Text("Billable ID: ${bill.billableId}"),
          Text("Payment Method: ${bill.paymentMethod}"),
          Text("Total Price: \$${bill.totalPrice}"),
          const SizedBox(height: 6),
          Text("Created At: ${bill.createdAt}"),
        ],
      ),
    ),
  );
}

// Fixed paginated bills builder
Widget paginatedBillssBuilder(bills, cubit, BuildContext context, state) {
  // Show loading indicator during initial load
  if (state is BillsLoadingState) {
    return const Center(child: CircularProgressIndicator());
  }

  // Show error message if there's an error
  if (state is BillsError) {
    return Center(child: Text('Error: ${state.error}'));
  }

  // Show message if no bills are available
  if (bills.isEmpty && state is BillsSuccess) {
    return const Center(child: Text('No bills available'));
  }

  return Column(
    children: [
      Expanded(
        child: ListView.builder(
          itemCount: bills.length,
          itemBuilder: (context, index) {
            final bill = bills[index];
            return billItem(cubit, bill, context);
          },
        ),
      ),
      if (state is LoadingMore)
        const Padding(
          padding: EdgeInsets.all(12),
          child: CircularProgressIndicator(),
        ),
      if (cubit.lastPage >
          1) // Only show pagination if there are multiple pages
        paginationBarBills(cubit, 'Bills'),
    ],
  );
}

// Fixed pagination bar
Widget paginationBarBills(cubit, [String? type]) {
  List<Widget> pages = [];

  for (int i = 1; i <= cubit.lastPage; i++) {
    pages.add(
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 5),
        child: InkWell(
          onTap: () => cubit.goToPage(i, type), // Fixed method name
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color:
                  cubit.currentPage == i
                      ? Colors.blue
                      : Colors.grey.withOpacity(0.3),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '$i',
              style: TextStyle(
                color: cubit.currentPage == i ? Colors.white : Colors.black,
                fontWeight:
                    cubit.currentPage == i
                        ? FontWeight.bold
                        : FontWeight.normal,
              ),
            ),
          ),
        ),
      ),
    );
  }

  return Wrap(
    alignment: WrapAlignment.center,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Opacity(
          opacity: cubit.currentPage > 1 ? 1.0 : 0.0,
          child: IgnorePointer(
            ignoring: cubit.currentPage <= 1,
            child: TextButton(
              onPressed: () => cubit.goToPage(cubit.currentPage - 1, type),
              child: const Text('Previous'),
            ),
          ),
        ),
      ),
      ...pages,
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Opacity(
          opacity: cubit.currentPage < cubit.lastPage ? 1.0 : 0.0,
          child: IgnorePointer(
            ignoring: cubit.currentPage >= cubit.lastPage,
            child: TextButton(
              onPressed: () => cubit.goToPage(cubit.currentPage + 1, type),
              child: const Text('Next'),
            ),
          ),
        ),
      ),
    ],
  );
}

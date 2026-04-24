import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../widgets/filler_widgets.dart';
import '../../../widgets/widgets.dart';
import '../../products/product_discover/products_view.dart';
import 'package:intl/intl.dart';
import 'log_details_view.dart';
import 'logs_cubit.dart';
import 'logs_states.dart';

class LogsView extends StatelessWidget {
  LogsView({super.key});
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => LogsCubit()..fetchLogs(),
      child: BlocBuilder<LogsCubit, LogsState>(
        builder: (context, state) {
          final cubit = LogsCubit.get(context);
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
                    child: paginatedListBuilder(
                      context,
                      cubit,
                      state,
                      cubit.logs,
                      (context, item) => logItem(item, context, cubit, 12),
                      cubit.currentPage,
                      cubit.lastPage,
                      cubit.goToPage,
                    ),
                    //  logsBuilder(cubit.logs, cubit, context, state),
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

//
Widget logItem(log, BuildContext context, var cubit, double fontSize) {
  return InkWell(
    onTap: () {
      navigateTo(context, LogDetailsView(log: log));
    },
    child: Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Cost and Note
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "💰 ${log.totalCost}",
                  style: TextStyle(
                    fontSize: fontSize,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Expanded(
                  child: Text(
                    log.note,
                    textAlign: TextAlign.end,
                    style: TextStyle(fontSize: fontSize),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),

            // Created At and Updated Time
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "📅 ${DateFormat('yyyy-MM-dd').format(log.createdAt)}",
                  style: TextStyle(fontSize: fontSize * 0.9),
                ),
                Text(
                  "⏰ ${DateFormat('HH:mm').format(log.updatedAt)}",
                  style: TextStyle(fontSize: fontSize * 0.9),
                ),
              ],
            ),
            const SizedBox(height: 6),

            // Members
            Row(
              children: [
                Text("👥 الأعضاء: ", style: TextStyle(fontSize: fontSize)),
                Expanded(
                  child: Text(
                    log.members.map((m) => m.name).join(' - '),
                    style: TextStyle(fontSize: fontSize),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 6),

            // Workshop Info
            Text(
              "🛠 الورشة: ${log.workshopSchedule.workshop.name}",
              style: TextStyle(fontSize: fontSize),
            ),
          ],
        ),
      ),
    ),
  );
}

//
Widget logsBuilder(logs, cubit, context, state) {
  return state is LogsLoading
      ? productsLoadingShimmer(context)
      : SizedBox(
        child: ListView.builder(
          itemCount: cubit.logs.length,
          itemBuilder: (context, index) {
            return logItem(logs[index], context, cubit, 12);
          },
        ),
      );
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../resources/color_manager.dart';
import '../../../widgets/widgets.dart';
import '../../products/product_discover/products_view.dart';
import '../order_details/order_details_view.dart';
import 'orders_cubit.dart';
import 'orders_model.dart';
import 'orders_states.dart';

class OrdersView extends StatelessWidget {
  OrdersView({super.key});

  final String ordersLabel = 'الطلبات';
  final String reservationsLabel = 'الحجوزات';

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => OrdersCubit()..fetchPaginatedOrders(),
      child: BlocBuilder<OrdersCubit, OrdersState>(
        builder: (context, state) {
          final cubit = OrdersCubit.get(context);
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
                  colorBar(context),
                  toggleView(context, cubit, 'الحجوزات', 'الطلبات'),
                  Expanded(
                    child:
                        cubit.showtext1
                            ? Column(
                              children: [
                                Expanded(
                                  child: paginatedListBuilder(
                                    context,
                                    cubit,
                                    state,
                                    cubit.orders,
                                    (context, item) =>
                                        orderItem(item, context, cubit),
                                    cubit.currentPageOrders,
                                    cubit.lastPageOrders,
                                    cubit.goToPage,
                                  ),
                                ),
                                // Expanded(
                                //   child: paginatedOrdersBuilder(
                                //     cubit.orders,
                                //     cubit,
                                //     context,
                                //     state,
                                //   ),
                                // ),
                              ],
                            )
                            : Column(
                              children: [
                                Expanded(
                                  child: paginatedListBuilder(
                                    context,
                                    cubit,
                                    state,
                                    cubit.reservations,
                                    (context, item) =>
                                        reservationItem(item, context, cubit),
                                    cubit.currentPageReservations,
                                    cubit.lastPageReservations,
                                    cubit.goToPageReservation,
                                  ),
                                ),
                                // Expanded(
                                //   child: paginatedReservationsBuilder(
                                //     cubit.reservations,
                                //     cubit,
                                //     context,
                                //     state,
                                //   ),
                                // ),
                              ],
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

// New reservation item widget
Widget reservationItem(
  ReservationModel reservation,
  BuildContext context,
  cubit,
) {
  return InkWell(
    onTap: () {
      // Navigate to reservation details if you have such a screen
      // navigateTo(context, ReservationDetailsView(reservationId: reservation.id));
    },
    child: Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Reservation header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'الحجز #${reservation.id}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: getReservationStatusColor(reservation.status),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    (reservation.status).toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Reservation dates
            Row(
              children: [
                Icon(Icons.access_time, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text(
                  'تاريخ الإنشاء: ${reservation.formattedCreatedAt}',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
                Spacer(),
                if (reservation.status == "pending")
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: IconButton(
                      onPressed:
                          () => showConfirmationDialog(
                            context: context,
                            title: 'تأكيد الإلغاء',
                            message: 'هل أنت متأكد أنك تريد إلغاء هذا الحجز؟',
                            onConfirm:
                                () =>
                                    cubit.cancelReservation(id: reservation.id),
                          ),
                      icon: Icon(
                        Icons.delete_outline_rounded,
                        color: const Color.fromARGB(255, 234, 102, 93),
                      ),
                    ),
                  )
                else
                  const SizedBox(),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

// Color function for reservation status
Color getReservationStatusColor(String status) {
  switch (status.toLowerCase()) {
    case 'pending':
      return ColorManager.yellow;
    case 'confirmed':
      return const Color.fromARGB(255, 86, 179, 255);
    case 'completed':
      return ColorManager.blue;
    case 'cancelled':
      return Colors.red;
    default:
      return ColorManager.greyTransparent;
  }
}

//
Widget orderItem(OrderModel order, BuildContext context, cubit) {
  return InkWell(
    onTap: () {
      navigateTo(context, OrderDetailsView(orderId: order.id));
    },
    child: Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Order header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'الطلب #${order.id}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: getStatusColor(order.status),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    order.status.toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // User information
            Text(
              'الزبون: ${order.user.name}',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 4),
            Text(
              'البريد الإلكتروني: ${order.user.email}',
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            ),
            const SizedBox(height: 4),
            Text(
              'رقم الهاتف: ${order.user.number}',
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            ),
            const SizedBox(height: 8),
            // Order dates
            Row(
              children: [
                Icon(Icons.access_time, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text(
                  'تاريخ الإنشاء: ${order.formattedCreatedAt}',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
                Spacer(),
                order.status == "pending"
                    ? Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: IconButton(
                        onPressed:
                            () => showConfirmationDialog(
                              context: context,
                              title: 'تأكيد الحذف',
                              message:
                                  'هل أنت متأكد أنك تريد إزالة هذا العنصر من العربة؟',
                              onConfirm: () => cubit.cancelOrder(id: order.id),
                            ),

                        icon: Icon(
                          Icons.delete_outline_rounded,
                          color: const Color.fromARGB(255, 234, 102, 93),
                        ),
                      ),
                    )
                    : SizedBox(),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

Color getStatusColor(String status) {
  switch (status.toLowerCase()) {
    case 'pending':
      return ColorManager.yellow;
    case 'confirmed':
      return const Color.fromARGB(255, 86, 179, 255);
    case 'delivered':
      return ColorManager.blue;
    case 'cancelled':
      return Colors.red;
    case 'accepted':
      return Colors.green;
    default:
      return ColorManager.greyTransparent;
  }
}

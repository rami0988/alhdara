import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../utils/constants.dart';
import '../../../utils/helpers/dio_helper2.dart';
import 'orders_model.dart';
import 'orders_states.dart';

class OrdersCubit extends Cubit<OrdersState> {
  OrdersCubit() : super(OrdersInitial());

  static OrdersCubit get(context) => BlocProvider.of(context);

  // Toggle control for switching between orders and reservations
  bool showtext1 = true; // default view is Orders

  void toggleView(bool istext1) async {
    showtext1 = istext1;

    if (istext1 && orders.isEmpty) {
      await fetchPaginatedOrders(isInitial: true);
    } else if (!istext1 && reservations.isEmpty) {
      await fetchPaginatedReservations(isInitial: true);
    }

    emit(ViewToggledState());
  }

  // Control display and filtering for Orders
  int currentPageOrders = 1;
  int lastPageOrders = 1;

  // Control display and filtering for Reservations
  int currentPageReservations = 1;
  int lastPageReservations = 1;

  bool isFetchingMore = false;
  List<OrderModel> orders = [];
  List<ReservationModel> reservations = [];

  // Existing fetchPaginatedOrders method
  Future<void> fetchPaginatedOrders({
    bool isInitial = false,
    String? status,
    String? userId,
  }) async {
    if (isFetchingMore) return;

    if (isInitial) {
      emit(OrdersLoadingState());
    } else {
      isFetchingMore = true;
      emit(LoadingMore());
    }

    try {
      final queryParams = <String, dynamic>{
        'page': currentPageOrders,
        if (status != null) 'status': status,
        if (userId != null) 'user_id': userId,
      };

      final response = await DioHelper2.getData(
        url: '/showAllOrder?per_page=1',
        query: queryParams,
        token: token,
      );

      final data = response?.data['data'];
      final List<dynamic> items = data['data'];
      lastPageOrders = data['last_page'];

      final newOrders = List<OrderModel>.from(
        items.map((item) => OrderModel.fromJson(item)),
      );

      if (isInitial) {
        orders = newOrders;
      } else {
        orders.addAll(newOrders);
      }

      emit(OrdersSuccess());
    } catch (e) {
      emit(OrdersError(e.toString()));
      print('Error fetching orders: $e');
    } finally {
      isFetchingMore = false;
    }
  }

  // Updated fetchPaginatedReservations method
  Future<void> fetchPaginatedReservations({
    bool isInitial = false,
    String? status,
    String? userId,
  }) async {
    if (isFetchingMore) return;

    if (isInitial) {
      emit(ReservationsLoadingState());
    } else {
      isFetchingMore = true;
      emit(LoadingMore());
    }

    try {
      final queryParams = <String, dynamic>{
        'page': currentPageReservations,
        if (status != null) 'status': status,
        if (userId != null) 'user_id': userId,
      };

      final response = await DioHelper2.getData(
        url: '/showAllReservations?per_page=1',
        query: queryParams,
        token: token,
      );

      final data = response?.data['data'];
      final List<dynamic> items = data['data'];
      lastPageReservations = data['last_page'];

      final newReservations = List<ReservationModel>.from(
        items.map((item) => ReservationModel.fromJson(item)),
      );

      if (isInitial) {
        reservations = newReservations;
      } else {
        reservations.addAll(newReservations);
      }

      emit(ReservationsSuccess());
    } catch (e) {
      emit(ReservationsError(e.toString()));
      print('Error fetching reservations: $e');
    } finally {
      isFetchingMore = false;
    }
  }

  // Load next page for orders
  void loadNextPageOrders() {
    if (currentPageOrders < lastPageOrders && !isFetchingMore) {
      currentPageOrders++;
      fetchPaginatedOrders(isInitial: false);
    }
  }

  // Load next page for reservations
  void loadNextPageReservations() {
    if (currentPageReservations < lastPageReservations && !isFetchingMore) {
      currentPageReservations++;
      fetchPaginatedReservations(isInitial: false);
    }
  }

  // Go to specific page for orders
  void goToPage(int page) {
    if (page > 0 && page <= lastPageOrders && page != currentPageOrders) {
      currentPageOrders = page;
      emit(PageChangedState());
      fetchPaginatedOrders(isInitial: true);
    }
  }

  // Go to specific page for reservations
  void goToPageReservation(int page) {
    if (page > 0 &&
        page <= lastPageReservations &&
        page != currentPageReservations) {
      currentPageReservations = page;
      emit(PageChangedState());
      fetchPaginatedReservations(isInitial: true);
    }
  }

  // Existing cancelOrder method
  Future<void> cancelOrder({int? id}) async {
    emit(DeleteLoading());

    try {
      print('cancelling order with id: $id');

      final response = await DioHelper2.getData(
        url: "/cancelOrder/$id",
        token: token,
      );

      dynamic responseData = response!.data;

      if (responseData is String) {
        responseData = jsonDecode(responseData);
      }

      if (responseData != null && responseData['status'] == true) {
        final orderIndex = orders.indexWhere((order) => order.id == id);
        if (orderIndex != -1) {
          final updatedOrder = OrderModel(
            userId: orders[orderIndex].userId,
            id: orders[orderIndex].id,
            status: 'cancelled',
            user: orders[orderIndex].user,
            createdAt: orders[orderIndex].createdAt,
            updatedAt: orders[orderIndex].updatedAt,
          );

          orders[orderIndex] = updatedOrder;
        }

        emit(DeleteSuccess());
      } else {
        String errorMessage =
            responseData['message'] ?? 'Unknown error occurred';
        emit(DeleteError(errorMessage));
        print(errorMessage);
      }
    } catch (e) {
      emit(DeleteError('Network or server error: ${e.toString()}'));
      print(e);
    }
  }

  // New method to cancel reservation
  Future<void> cancelReservation({int? id}) async {
    emit(DeleteLoading());

    try {
      print('cancelling reservation with id: $id');

      final response = await DioHelper2.getData(
        url: "/cancelReservation/$id", // Adjust URL according to your API
        token: token,
      );

      dynamic responseData = response!.data;

      if (responseData is String) {
        responseData = jsonDecode(responseData);
      }

      if (responseData != null && responseData['status'] == true) {
        final reservationIndex = reservations.indexWhere(
          (reservation) => reservation.id == id,
        );
        if (reservationIndex != -1) {
          // Update the reservation status to cancelled
          reservations[reservationIndex] = ReservationModel(
            orderId: reservations[reservationIndex].orderId,
            expireAt: reservations[reservationIndex].expireAt,
            id: reservations[reservationIndex].id,
            status: 'cancelled',
            createdAt: reservations[reservationIndex].createdAt,
            updatedAt: reservations[reservationIndex].updatedAt,
            // Add other properties from your ReservationModel
          );
        }

        emit(DeleteSuccess());
      } else {
        String errorMessage =
            responseData['message'] ?? 'Unknown error occurred';
        emit(DeleteError(errorMessage));
        print(errorMessage);
      }
    } catch (e) {
      emit(DeleteError('Network or server error: ${e.toString()}'));
      print(e);
    }
  }
}

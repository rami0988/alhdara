// order_details_states.dart
import 'order_details_model.dart';

abstract class OrderDetailsStates {}

class OrderDetailsInitialState extends OrderDetailsStates {}

class OrderDetailsLoadingState extends OrderDetailsStates {}

class OrderDetailsSuccessState extends OrderDetailsStates {
  final OrderDetailsModel order;

  OrderDetailsSuccessState(this.order);
}

class OrderDetailsErrorState extends OrderDetailsStates {
  final String error;

  OrderDetailsErrorState(this.error);
}

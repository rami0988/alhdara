import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:final_project_user/utils/constants.dart';
import '../../../utils/helpers/dio_helper2.dart';
import 'order_details_model.dart';
import 'order_details_states.dart';

class OrderDetailsCubit extends Cubit<OrderDetailsStates> {
  OrderDetailsCubit() : super(OrderDetailsInitialState());

  static OrderDetailsCubit get(context) => BlocProvider.of(context);

  OrderDetailsModel? order;

  void getOrderDetails(int orderId) {
    emit(OrderDetailsLoadingState());

    DioHelper2.getData(url: '/showOrder/$orderId', token: token)
        .then((value) {
          if (value?.data['status'] == true) {
            order = OrderDetailsModel.fromJson(value?.data['data']);
            emit(OrderDetailsSuccessState(order!));
          } else {
            emit(
              OrderDetailsErrorState(value?.data['message'] ?? 'Unknown error'),
            );
          }
        })
        .catchError((error) {
          print('Order Details Error: ${error.toString()}');
          emit(OrderDetailsErrorState(error.toString()));
        });
  }

  double getTotalOrderValue() {
    if (order == null) return 0.0;

    double total = 0.0;
    for (var item in order!.orderItems) {
      total += item.product.discountedPrice * item.quantity;
    }
    return total;
  }

  double getTotalSavings() {
    if (order == null) return 0.0;

    double totalSalePrice = 0.0;
    double totalDiscountedPrice = 0.0;

    for (var item in order!.orderItems) {
      totalSalePrice += item.product.salePrice * item.quantity;
      totalDiscountedPrice += item.product.discountedPrice * item.quantity;
    }

    return totalSalePrice - totalDiscountedPrice;
  }
}

import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../utils/constants.dart';
import '../../../utils/helpers/dio_helper2.dart';
import '../../products/product_discover/products_model.dart';
import 'my_products_states.dart';

class MyProductsCubit extends Cubit<MyProductsState> {
  MyProductsCubit() : super(MyProductsInitial());

  static MyProductsCubit get(context) => BlocProvider.of(context);

  List<ProductModel> products = [];

  Future<void> fetchProducts() async {
    emit(MyProductsLoading());

    try {
      final response = await DioHelper2.getData(
        url: '/showMyOwn',
        token: token,
      );

      final outerData = response?.data['data'];
      print(response?.data);
      products =
          outerData
              .map<ProductModel>((item) => ProductModel.fromJson(item))
              .toList();

      if (!isClosed) emit(MyProductsSuccess());
    } catch (e) {
      if (!isClosed) emit(MyProductsError(e.toString()));
      print(e);
    }
  }
}

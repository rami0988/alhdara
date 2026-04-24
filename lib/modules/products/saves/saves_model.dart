import '../product_discover/products_model.dart';

class SavedProductModel {
  final int saveId;
  final ProductModel product;
  SavedProductModel({required this.saveId, required this.product});
  factory SavedProductModel.fromJson(Map<String, dynamic> json) {
    return SavedProductModel(
      saveId: json['save_id'],
      product: ProductModel.fromJson(json['product']),
    );
  }
}

class SavedSetModel {
  final int savedProductId;
  final SetModel product;
  SavedSetModel({required this.savedProductId, required this.product});
  factory SavedSetModel.fromJson(Map<String, dynamic> json) {
    return SavedSetModel(
      savedProductId: json['save_id'],
      product: SetModel.fromJson(json['product']),
    );
  }
}

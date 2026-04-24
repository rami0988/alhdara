import '../../products/product_discover/products_model.dart';

class CartItemModel {
  final int id;
  final int productId;
  final int quantity;
  final DateTime createdAt;
  final DateTime updatedAt;
  final ProductModel product;

  CartItemModel({
    required this.id,
    required this.productId,
    required this.quantity,
    required this.createdAt,
    required this.updatedAt,
    required this.product,
  });

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    return CartItemModel(
      id: json['id'],
      productId: json['product_id'],
      quantity: json['quantity'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      product: ProductModel.fromJson(json['product']),
    );
  }

  CartItemModel copyWith({
    int? id,
    int? productId,
    int? quantity,
    DateTime? createdAt,
    DateTime? updatedAt,
    ProductModel? product,
  }) {
    return CartItemModel(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      quantity: quantity ?? this.quantity,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      product: product ?? this.product,
    );
  }
}

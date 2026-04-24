class WarrantyAssignment {
  final int id;
  final int userId;
  final int warrantyId;
  final int orderItemId;
  final String startDate;
  final String endDate;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final User user;
  final Warranty warranty;
  final OrderItem orderItem;

  WarrantyAssignment({
    required this.id,
    required this.userId,
    required this.warrantyId,
    required this.orderItemId,
    required this.startDate,
    required this.endDate,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    required this.user,
    required this.warranty,
    required this.orderItem,
  });

  factory WarrantyAssignment.fromJson(Map<String, dynamic> json) {
    return WarrantyAssignment(
      id: json['id'],
      userId: json['user_id'],
      warrantyId: json['warranty_id'],
      orderItemId: json['order_item_id'],
      startDate: json['start_date'],
      endDate: json['end_date'],
      status: json['status'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      user: User.fromJson(json['user']),
      warranty: Warranty.fromJson(json['warranty']),
      orderItem: OrderItem.fromJson(json['order_item']),
    );
  }
}

class User {
  final int id;
  final String name;
  final String email;
  final String number;
  final String? photo;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.number,
    this.photo,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      number: json['number'],
      photo: json['photo'],
    );
  }
}

class Warranty {
  final int id;
  final int subcategoryId;
  final String terms;
  final int durationYears;
  final Subcategory subcategory;

  Warranty({
    required this.id,
    required this.subcategoryId,
    required this.terms,
    required this.durationYears,
    required this.subcategory,
  });

  factory Warranty.fromJson(Map<String, dynamic> json) {
    return Warranty(
      id: json['id'],
      subcategoryId: json['subcategory_id'],
      terms: json['terms'],
      durationYears: json['duration_years'],
      subcategory: Subcategory.fromJson(json['subcategory']),
    );
  }
}

class Subcategory {
  final int id;
  final int categoryId;
  final String name;

  Subcategory({
    required this.id,
    required this.categoryId,
    required this.name,
  });

  factory Subcategory.fromJson(Map<String, dynamic> json) {
    return Subcategory(
      id: json['id'],
      categoryId: json['category_id'],
      name: json['name'],
    );
  }
}

class OrderItem {
  final int id;
  final int orderId;
  final int productId;
  final int quantity;
  final Product product;

  OrderItem({
    required this.id,
    required this.orderId,
    required this.productId,
    required this.quantity,
    required this.product,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      id: json['id'],
      orderId: json['order_id'],
      productId: json['product_id'],
      quantity: json['quantity'],
      product: Product.fromJson(json['product']),
    );
  }
}

class Product {
  final int id;
  final int subcategoryId;
  final int brandId;
  final String name;
  final String serialNumber;
  final String costPrice;
  final String salePrice;
  final String discountedPrice;
  final String capacity;
  final int appCount;
  final int stockCount;
  final String type;
  final String status;
  final bool visibleInApp;
  final Map<String, dynamic> dynamicAttributes;
  final String description;
  final Brand brand;
  final Subcategory subcategory;

  Product({
    required this.id,
    required this.subcategoryId,
    required this.brandId,
    required this.name,
    required this.serialNumber,
    required this.costPrice,
    required this.salePrice,
    required this.discountedPrice,
    required this.capacity,
    required this.appCount,
    required this.stockCount,
    required this.type,
    required this.status,
    required this.visibleInApp,
    required this.dynamicAttributes,
    required this.description,
    required this.brand,
    required this.subcategory,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      subcategoryId: json['subcategory_id'],
      brandId: json['brand_id'],
      name: json['name'],
      serialNumber: json['serial_number'],
      costPrice: json['cost_price'],
      salePrice: json['sale_price'],
      discountedPrice: json['discounted_price'],
      capacity: json['capacity'],
      appCount: json['app_count'],
      stockCount: json['stock_count'],
      type: json['type'],
      status: json['status'],
      visibleInApp: json['visible_in_app'],
      dynamicAttributes: json['dynamic_attributes']?['main_attributes'] ?? {},
      description: json['description'],
      brand: Brand.fromJson(json['brand']),
      subcategory: Subcategory.fromJson(json['subcategory']),
    );
  }
}

class Brand {
  final int id;
  final String name;

  Brand({required this.id, required this.name});

  factory Brand.fromJson(Map<String, dynamic> json) {
    return Brand(
      id: json['id'],
      name: json['name'],
    );
  }
}


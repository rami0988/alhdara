class ApplianceModel {
  final int id;
  final String name;
  final int minCapacity;
  final int maxCapacity;
  final int startupCapacity;
  final String description;
  final DateTime createdAt;
  final DateTime updatedAt;

  ApplianceModel({
    required this.id,
    required this.name,
    required this.minCapacity,
    required this.maxCapacity,
    required this.startupCapacity,
    required this.description,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ApplianceModel.fromJson(Map<String, dynamic> json) {
    return ApplianceModel(
      id: json['id'] as int,
      name: json['name'] as String,
      minCapacity: json['min_capacity'] as int,
      maxCapacity: json['max_capacity'] as int,
      startupCapacity: json['startup_capacity'] as int,
      description: json['description'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }
}

class SolarKitModel {
  final int? id;
  final String name;
  final String description;
  final double totalPrice;
  final double discountedPrice;
  final int? availableCount;
  final bool visibleInApp;
  final double recommendationScore;
  final double savingsAmount;
  final double savingsPercentage;
  final List<ProductModel> products;
  final int? totalCapacity;
  final ComponentsSummaryModel componentsSummary;

  SolarKitModel({
    this.id,
    required this.name,
    required this.description,
    required this.totalPrice,
    required this.discountedPrice,
    this.availableCount,
    required this.visibleInApp,
    required this.recommendationScore,
    required this.savingsAmount,
    required this.savingsPercentage,
    required this.products,
    this.totalCapacity,
    required this.componentsSummary,
  });

  factory SolarKitModel.fromJson(Map<String, dynamic> json) {
    return SolarKitModel(
      id: json['id'] as int?,
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      totalPrice: (json['total_price'] as num?)?.toDouble() ?? 0.0,
      discountedPrice: (json['discounted_price'] as num?)?.toDouble() ?? 0.0,
      availableCount: json['available_count'] as int?,
      visibleInApp: json['visible_in_app'] as bool? ?? false,
      recommendationScore:
          (json['recommendation_score'] as num?)?.toDouble() ?? 0.0,
      savingsAmount: (json['savings_amount'] as num?)?.toDouble() ?? 0.0,
      savingsPercentage:
          (json['savings_percentage'] as num?)?.toDouble() ?? 0.0,
      products:
          (json['products'] as List<dynamic>?)
              ?.map(
                (item) => ProductModel.fromJson(item as Map<String, dynamic>),
              )
              .toList() ??
          [],
      totalCapacity: json['total_capacity'] as int?,
      componentsSummary: ComponentsSummaryModel.fromJson(
        json['components_summary'] as Map<String, dynamic>? ?? {},
      ),
    );
  }
}

class ProductModel {
  final int? id;
  final String name;
  final String subcategory;
  final String brand;
  final int? capacity;
  final int? quantity;
  final double unitPrice;
  final double totalPrice;

  ProductModel({
    this.id,
    required this.name,
    required this.subcategory,
    required this.brand,
    this.capacity,
    this.quantity,
    required this.unitPrice,
    required this.totalPrice,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] as int?,
      name: json['name'] as String? ?? '',
      subcategory: json['subcategory'] as String? ?? '',
      brand: json['brand'] as String? ?? '',
      capacity: json['capacity'] as int?,
      quantity: json['quantity'] as int?,
      unitPrice: (json['unit_price'] as num?)?.toDouble() ?? 0.0,
      totalPrice: (json['total_price'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class ComponentsSummaryModel {
  final int? panel;
  final int? inverter;
  final int? battery;

  ComponentsSummaryModel({this.panel, this.inverter, this.battery});

  factory ComponentsSummaryModel.fromJson(Map<String, dynamic> json) {
    return ComponentsSummaryModel(
      panel: json['panel'] as int?,
      inverter: json['inverter'] as int?,
      battery: json['battery'] as int?,
    );
  }
}

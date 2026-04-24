class ProductModel2 {
  final int id;
  final String name;
  final double price;
  final double? discountedPrice;
  final String category;
  final String image;
  final String brand;
  final int capacity;
  final DateTime? startDate; // Changed to DateTime
  final DateTime? endDate; // Changed to DateTime
  final int? percentage;

  ProductModel2({
    required this.id,
    required this.name,
    required this.price,
    this.discountedPrice,
    required this.category,
    required this.image,
    required this.brand,
    required this.capacity,
    this.startDate,
    this.endDate,
    this.percentage,
  });

  factory ProductModel2.fromJson(Map<String, dynamic> json) {
    return ProductModel2(
      id: json['id'],
      name: json['name'],
      price: (json['price'] as num).toDouble(),
      discountedPrice: (json['discounted_price'] as num?)?.toDouble(),
      category: json['category'],
      image: json['image'],
      brand: json['brand'],
      capacity: json['capacity'],
      startDate:
          json['start_date'] != null
              ? DateTime.parse(json['start_date'])
              : null,
      endDate:
          json['end_date'] != null ? DateTime.parse(json['end_date']) : null,
      percentage: json['percentage'] as int?,
    );
  }
}

class ProductModel {
  final int id;
  final SubCategory subcategory;
  final Brand brand;
  final String name;
  final double salePrice;
  final double discountedPrice;
  final double capacity;
  final int appCount;
  final String type;
  final MainImage? mainImage;

  ProductModel({
    required this.id,
    required this.subcategory,
    required this.brand,
    required this.name,
    required this.salePrice,
    required this.discountedPrice,
    required this.capacity,
    required this.appCount,
    required this.type,
    this.mainImage,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'],
      subcategory: SubCategory.fromJson(json['subcategory']),
      brand: Brand.fromJson(json['brand']),
      name: json['name'],
      salePrice: (json['sale_price'] as num).toDouble(),
      discountedPrice: (json['discounted_price'] as num).toDouble(),
      // capacity: json['capacity'],
      capacity: (json['capacity'] as num).toDouble(),

      appCount: json['app_count'],
      type: json['type'],
      mainImage:
          json['main_image'] != null &&
                  json['main_image'] is Map<String, dynamic>
              ? MainImage.fromJson(json['main_image'])
              : null,
      // mainImage:
      //     json['main_image'] != null
      //         ? MainImage.fromJson(json['main_image'])
      //         : null,
    );
  }
}

class SubCategory {
  final int id;
  final String name;

  SubCategory({required this.id, required this.name});

  factory SubCategory.fromJson(Map<String, dynamic> json) {
    return SubCategory(id: json['id'] ?? 0, name: json['name'] ?? '');
  }
}

class Brand {
  final int id;
  final String name;

  Brand({required this.id, required this.name});

  factory Brand.fromJson(Map<String, dynamic> json) {
    return Brand(id: json['id'] ?? 0, name: json['name'] ?? '');
  }
}

class MainImage {
  final int id;
  final String filePath;

  MainImage({required this.id, required this.filePath});

  factory MainImage.fromJson(Map<String, dynamic> json) {
    return MainImage(id: json['id'] ?? 0, filePath: json['file_path'] ?? '');
  }
}

class SetModel {
  final int id;
  final SubCategory subcategory;
  final Brand brand;
  final String name;
  final double salePrice;
  final double discountedPrice;
  final double capacity;
  final int appCount;
  final String type;
  final MainImage? mainImage;

  // Now nullable
  final int? panelNum;
  final int? batteryNum;
  final int? inverterNum;

  SetModel({
    required this.id,
    required this.subcategory,
    required this.brand,
    required this.name,
    required this.salePrice,
    required this.discountedPrice,
    required this.capacity,
    required this.appCount,
    required this.type,
    this.mainImage,
    this.panelNum,
    this.batteryNum,
    this.inverterNum,
  });

  factory SetModel.fromJson(Map<String, dynamic> json) {
    return SetModel(
      id: json['id'],
      subcategory: SubCategory.fromJson(json['subcategory']),
      brand: Brand.fromJson(json['brand']),
      name: json['name'],
      salePrice: (json['sale_price'] as num).toDouble(),
      discountedPrice: (json['discounted_price'] as num).toDouble(),
      capacity: (json['capacity'] as num).toDouble(),
      appCount: json['app_count'],
      type: json['type'],
      mainImage:
          json['main_image'] != null
              ? MainImage.fromJson(json['main_image'])
              : null,
      panelNum: json['panel_quantity'],
      batteryNum: json['battery_quantity'],
      inverterNum: json['inverter_quantity'],
    );
  }
}

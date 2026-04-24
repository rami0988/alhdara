import '../product_discover/products_model.dart';

class SaveModel {
  final int id;
  final int? productId;
  final int? setId;
  final int userId;
  final String createdAt;
  final String updatedAt;

  SaveModel({
    required this.id,
    this.productId,
    this.setId,
    required this.userId,
    required this.createdAt,
    required this.updatedAt,
  });

  factory SaveModel.fromJson(Map<String, dynamic> json) {
    return SaveModel(
      id: json['id'],
      productId: json['product_id'],
      setId: json['set_id'],
      userId: json['user_id'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
    );
  }
}

class ProductDetailsModel {
  final int id;
  final SubCategory subcategory;
  final Brand brand;
  final String name;
  final String serialNumber;
  final double salePrice;
  final double discountedPrice;
  final List<ProductModel> compatibleProducts;

  final int capacity;
  final int appCount;
  final String type;
  final Map<String, dynamic> dynamicAttributes;
  final String description;
  final MainImage? mainImage;
  final List<GalleryImage> gallery;

  ProductDetailsModel({
    required this.id,
    required this.subcategory,
    required this.brand,
    required this.name,
    required this.serialNumber,
    required this.salePrice,
    required this.discountedPrice,
    required this.compatibleProducts,
    required this.capacity,
    required this.appCount,
    required this.type,
    required this.dynamicAttributes,
    required this.description,
    this.mainImage,
    required this.gallery,
  });

  factory ProductDetailsModel.fromJson(Map<String, dynamic> json) {
    return ProductDetailsModel(
      id: json['id'] ?? 0,
      subcategory: SubCategory.fromJson(json['subcategory'] ?? {}),
      brand: Brand.fromJson(json['brand'] ?? {}),
      name: json['name'] ?? '',
      serialNumber: json['serial_number'] ?? '',
      salePrice:
          (json['sale_price'] != null)
              ? (json['sale_price'] as num).toDouble()
              : 0.0,
      discountedPrice:
          (json['discounted_price'] != null)
              ? (json['discounted_price'] as num).toDouble()
              : 0.0,
      compatibleProducts:
          (json['related_products'] as List<dynamic>?)
              ?.map((item) => ProductModel.fromJson(item))
              .toList() ??
          [],
      capacity: json['capacity'] ?? 0,
      appCount: json['app_count'] ?? 0,
      type: json['type'] ?? '',
      dynamicAttributes: Map<String, dynamic>.from(
        json['dynamic_attributes'] ?? {},
      ),
      description: json['description'] ?? '',
      mainImage:
          json['main_image'] != null
              ? MainImage.fromJson(json['main_image'])
              : null,
      gallery:
          (json['gallery'] as List<dynamic>?)
              ?.map((item) => GalleryImage.fromJson(item))
              .toList() ??
          [],
    );
  }
}

class GalleryImage {
  final int id;
  final String filePath;
  final bool isPrimary;

  GalleryImage({
    required this.id,
    required this.filePath,
    required this.isPrimary,
  });

  factory GalleryImage.fromJson(Map<String, dynamic> json) {
    return GalleryImage(
      id: json['id'] ?? 0,
      filePath: json['file_path'] ?? '',
      isPrimary: json['is_primary'] ?? false,
    );
  }
}

import '../product_discover/products_model.dart';

class OfferProductModel {
  final int id;
  final SubCategory subcategory;
  final Brand brand;
  final String name;
  final double salePrice;
  final double discountedPrice;
  final int capacity;
  final int appCount;
  final String type;
  final MainImage? mainImage;
  final Offer? offer;

  OfferProductModel({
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
    this.offer,
  });

  factory OfferProductModel.fromJson(Map<String, dynamic> json) {
    return OfferProductModel(
      id: json['id'],
      subcategory: SubCategory.fromJson(json['subcategory']),
      brand: Brand.fromJson(json['brand']),
      name: json['name'],
      salePrice: (json['sale_price'] as num).toDouble(),
      discountedPrice: (json['discounted_price'] as num).toDouble(),
      capacity: json['capacity'],
      appCount: json['app_count'],
      type: json['type'],
      mainImage: json['main_image'] != null
          ? MainImage.fromJson(json['main_image'])
          : null,
      offer: json['offer'] != null
          ? Offer.fromJson(json['offer'])
          : null,
    );
  }
}


class Offer {
  final int id;
  final int percentage;
  final DateTime startDate;
  final DateTime endDate;
  final bool isActive;

  Offer({
    required this.id,
    required this.percentage,
    required this.startDate,
    required this.endDate,
    required this.isActive,
  });

  factory Offer.fromJson(Map<String, dynamic> json) {
    return Offer(
      id: json['id'],
      percentage: json['percentage'],
      startDate: DateTime.parse(json['start_date']),
      endDate: DateTime.parse(json['end_date']),
      isActive: json['is_active'],
    );
  }
}

class OfferSetModel {
  final int id;
  final SubCategory subcategory;
  final Brand brand;
  final String name;
  final double salePrice;
  final double discountedPrice;
  final int capacity;
  final int appCount;
  final String type;
  final MainImage? mainImage;

  // New optional fields for future use
  final int? panelNum;
  final int? batteryNum;
  final int? inverterNum;
  final Offer? offer;


  OfferSetModel({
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
    this.offer,

  });

  factory OfferSetModel.fromJson(Map<String, dynamic> json) {
    return OfferSetModel(
      id: json['id'],
      subcategory: SubCategory.fromJson(json['subcategory']),
      brand: Brand.fromJson(json['brand']),
      name: json['name'],
      salePrice: (json['sale_price'] as num).toDouble(),
      discountedPrice: (json['discounted_price'] as num).toDouble(),
      capacity: json['capacity'],
      appCount: json['app_count'],
      type: json['type'],
      mainImage:
          json['main_image'] != null
              ? MainImage.fromJson(json['main_image'])
              : null,

      // Handle possibly missing keys gracefully
      panelNum: json['panel_num'],
      batteryNum: json['battery_num'],
      inverterNum: json['inverter_num'],
        offer: json['offer'] != null
          ? Offer.fromJson(json['offer'])
          : null,
    );
  }
}

class BillsModel {
  int id;
  String billableType;
  int billableId;
  String paymentMethod;
  String totalPrice;
  DateTime createdAt;
  DateTime updatedAt;

  BillsModel({
    required this.id,
    required this.billableType,
    required this.billableId,
    required this.paymentMethod,
    required this.totalPrice,
    required this.createdAt,
    required this.updatedAt,
  });

  factory BillsModel.fromJson(Map<String, dynamic> json) {
    return BillsModel(
      id: json['id'] ?? 0,
      billableType: json['billable_type'] ?? '',
      billableId: json['billable_id'] ?? 0,
      paymentMethod: json['payment_method'] ?? '',
      totalPrice: json['total_price'] ?? '',
      createdAt: DateTime.parse(
        json['created_at'] ?? DateTime.now().toIso8601String(),
      ),
      updatedAt: DateTime.parse(
        json['update_at'] ?? DateTime.now().toIso8601String(), // Added fallback
      ),
    );
  }
}

class WorkshopModel {
  int id;
  int userId;
  String type;
  String location;
  String reason;
  String status;
  String? rejectionReason;
  DateTime requestDate;
  DateTime createdAt;
  DateTime updatedAt;
  int requestsAhead;
  int queueOrder;
  int totalRequests;

  WorkshopModel({
    required this.id,
    required this.userId,
    required this.type,
    required this.location,
    required this.reason,
    required this.status,
    this.rejectionReason,
    required this.requestDate,
    required this.createdAt,
    required this.updatedAt,
    required this.requestsAhead,
    required this.queueOrder,
    required this.totalRequests,
  });

  factory WorkshopModel.fromJson(Map<String, dynamic> json) {
    return WorkshopModel(
      id: json['id'],
      userId: json['user_id'],
      type: json['type'],
      location: json['location'],
      reason: json['reason'],
      status: json['status'],
      rejectionReason: json['rejection_reason'],
      requestDate: DateTime.parse(json['request_date']),
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      requestsAhead: json['requests_ahead'],
      queueOrder: json['queue_order'],
      totalRequests: json['total_requests'],
    );
  }
}

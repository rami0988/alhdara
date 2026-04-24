class ReservationModel {
  int id;
  int orderId;
  String status;
  DateTime expireAt;
  DateTime createdAt;
  DateTime updatedAt;

  ReservationModel({
    required this.id,
    required this.orderId,
    required this.status,
    required this.expireAt,
    required this.createdAt,
    required this.updatedAt,
  });
  factory ReservationModel.fromJson(Map<String, dynamic> json) {
    return ReservationModel(
      id: json['id'] ?? 0,
      orderId: json['order_id'] ?? 0,
      status: json['status'] ?? '',
      createdAt: DateTime.parse(
        json['created_at'] ?? DateTime.now().toIso8601String(),
      ),
      updatedAt: DateTime.parse(
        json['updated_at'] ?? DateTime.now().toIso8601String(),
      ),
      expireAt: DateTime.parse(
        json['expire_at'] ?? DateTime.now().toIso8601String(),
      ),
    );
  }

  // Helper method to format dates for display
  String get formattedCreatedAt {
    return '${createdAt.day}/${createdAt.month}/${createdAt.year} ${createdAt.hour}:${createdAt.minute.toString().padLeft(2, '0')}';
  }

  String get formattedUpdatedAt {
    return '${updatedAt.day}/${updatedAt.month}/${updatedAt.year} ${updatedAt.hour}:${updatedAt.minute.toString().padLeft(2, '0')}';
  }

  String get formattedExpiredAt {
    return '${expireAt.day}/${expireAt.month}/${expireAt.year} ${expireAt.hour}:${expireAt.minute.toString().padLeft(2, '0')}';
  }
}

class OrderModel {
  final int id;
  final int userId;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final User user;

  OrderModel({
    required this.id,
    required this.userId,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    required this.user,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id'] ?? 0,
      userId: json['user_id'] ?? 0,
      status: json['status'] ?? '',
      // Fixed DateTime parsing - convert string to DateTime
      createdAt: DateTime.parse(
        json['created_at'] ?? DateTime.now().toIso8601String(),
      ),
      updatedAt: DateTime.parse(
        json['updated_at'] ?? DateTime.now().toIso8601String(),
      ),
      user: User.fromJson(json['user'] ?? {}),
    );
  }

  // Helper method to format dates for display
  String get formattedCreatedAt {
    return '${createdAt.day}/${createdAt.month}/${createdAt.year} ${createdAt.hour}:${createdAt.minute.toString().padLeft(2, '0')}';
  }

  String get formattedUpdatedAt {
    return '${updatedAt.day}/${updatedAt.month}/${updatedAt.year} ${updatedAt.hour}:${updatedAt.minute.toString().padLeft(2, '0')}';
  }
}

class User {
  final int id;
  final String name;
  final String email;
  final String number;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.number,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      number: json['number'] ?? '',
    );
  }
}

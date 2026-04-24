class LogsModel {
  int id;
  int workshopScheduleId;
  List<int> orderItemIds;
  List<int> membersId;
  String totalCost;
  String note;
  bool userApproval;
  String paymentStatus;
  DateTime paidAt;
  String durationMinutes;
  String durationFormatted;
  DateTime createdAt;
  DateTime updatedAt;
  WorkshopSchedule workshopSchedule;
  List<Member> members;
  Bill bill;

  LogsModel({
    required this.id,
    required this.workshopScheduleId,
    required this.orderItemIds,
    required this.membersId,
    required this.totalCost,
    required this.note,
    required this.userApproval,
    required this.paymentStatus,
    required this.paidAt,
    required this.durationMinutes,
    required this.durationFormatted,
    required this.createdAt,
    required this.updatedAt,
    required this.workshopSchedule,
    required this.members,
    required this.bill,
  });

  factory LogsModel.fromJson(Map<String, dynamic> json) {
    return LogsModel(
      id: json['id'],
      workshopScheduleId: json['workshop_schedule_id'],
      orderItemIds:
          (json['order_item_ids'] as List<dynamic>)
              .map((e) => e as int)
              .toList(),
      membersId:
          (json['members_id'] as List<dynamic>).map((e) => e as int).toList(),
      totalCost: json['total_cost'],
      note: json['note'],
      userApproval: json['user_approval'],
      paymentStatus: json['payment_status'],
      paidAt: DateTime.parse(json['paid_at']),
      durationMinutes: json['duration_minutes'],
      durationFormatted: json['duration_formatted'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      workshopSchedule: WorkshopSchedule.fromJson(json['workshop_schedule']),
      members:
          (json['members'] as List<dynamic>)
              .map((e) => Member.fromJson(e))
              .toList(),
      bill: Bill.fromJson(json['bill']),
    );
  }
}

class Bill {
  int id;
  String paymentMethod;
  String totalPrice;
  DateTime createdAt;

  Bill({
    required this.id,
    required this.paymentMethod,
    required this.totalPrice,
    required this.createdAt,
  });

  factory Bill.fromJson(Map<String, dynamic> json) {
    return Bill(
      id: json['id'],
      paymentMethod: json['payment_method'],
      totalPrice: json['total_price'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}

class Member {
  int id;
  String name;
  String type;
  MainEmployee? mainEmployee;

  Member({
    required this.id,
    required this.name,
    required this.type,
    this.mainEmployee,
  });

  factory Member.fromJson(Map<String, dynamic> json) {
    return Member(
      id: json['id'],
      name: json['name'],
      type: json['type'],
      mainEmployee:
          json['main_employee'] != null
              ? MainEmployee.fromJson(json['main_employee'])
              : null,
    );
  }
}

class MainEmployee {
  int id;
  String name;

  MainEmployee({required this.id, required this.name});

  factory MainEmployee.fromJson(Map<String, dynamic> json) {
    return MainEmployee(id: json['id'], name: json['name']);
  }
}

class WorkshopSchedule {
  int id;
  String status;
  DateTime scheduledDate;
  DateTime startedAt;
  DateTime completedAt;
  Member workshop;
  Request request;

  WorkshopSchedule({
    required this.id,
    required this.status,
    required this.scheduledDate,
    required this.startedAt,
    required this.completedAt,
    required this.workshop,
    required this.request,
  });

  factory WorkshopSchedule.fromJson(Map<String, dynamic> json) {
    return WorkshopSchedule(
      id: json['id'],
      status: json['status'],
      scheduledDate: DateTime.parse(json['scheduled_date']),
      startedAt: DateTime.parse(json['started_at']),
      completedAt: DateTime.parse(json['completed_at']),
      // Assuming 'workshop' is provided in the same structure as Member.
      workshop: Member.fromJson(json['workshop']),
      request: Request.fromJson(json['request']),
    );
  }
}

class Request {
  int id;
  String type;
  String location;
  String reason;
  User user;

  Request({
    required this.id,
    required this.type,
    required this.location,
    required this.reason,
    required this.user,
  });

  factory Request.fromJson(Map<String, dynamic> json) {
    return Request(
      id: json['id'],
      type: json['type'],
      location: json['location'],
      reason: json['reason'],
      user: User.fromJson(json['user']),
    );
  }
}

class User {
  int id;
  String name;
  String email;

  User({required this.id, required this.name, required this.email});

  factory User.fromJson(Map<String, dynamic> json) {
    return User(id: json['id'], name: json['name'], email: json['email']);
  }
}

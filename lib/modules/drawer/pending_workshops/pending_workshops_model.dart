class TaskModel {
  String taskId;
  String taskType;
  Customer customer;
  WorkshopDetails workshopDetails;
  String taskDescription;
  String taskStatus;
  String scheduledDate;
  String estimatedDuration;
  String additionalNotes;
  SolarSystemDetails solarSystemDetails;
  List<MaintenanceEntry> maintenanceHistory;

  TaskModel({
    required this.taskId,
    required this.taskType,
    required this.customer,
    required this.workshopDetails,
    required this.taskDescription,
    required this.taskStatus,
    required this.scheduledDate,
    required this.estimatedDuration,
    required this.additionalNotes,
    required this.solarSystemDetails,
    required this.maintenanceHistory,
  });

  factory TaskModel.fromJson(Map<String, dynamic> json) => TaskModel(
    taskId: json['task_id'],
    taskType: json['task_type'],
    customer: Customer.fromJson(json['customer']),
    workshopDetails: WorkshopDetails.fromJson(json['workshop_details']),
    taskDescription: json['task_description'],
    taskStatus: json['task_status'],
    scheduledDate: json['scheduled_date'],
    estimatedDuration: json['estimated_duration'],
    additionalNotes: json['additional_notes'],
    solarSystemDetails: SolarSystemDetails.fromJson(
      json['solar_system_details'],
    ),
    maintenanceHistory:
        (json['maintenance_history'] as List)
            .map((e) => MaintenanceEntry.fromJson(e))
            .toList(),
  );
}

class Customer {
  String name;
  Address address;
  String contactNumber;

  Customer({
    required this.name,
    required this.address,
    required this.contactNumber,
  });

  factory Customer.fromJson(Map<String, dynamic> json) => Customer(
    name: json['name'],
    address: Address.fromJson(json['address']),
    contactNumber: json['contact_number'],
  );
}

class Address {
  String street;
  String city;
  String state;
  String zipCode;

  Address({
    required this.street,
    required this.city,
    required this.state,
    required this.zipCode,
  });

  factory Address.fromJson(Map<String, dynamic> json) => Address(
    street: json['street'],
    city: json['city'],
    state: json['state'],
    zipCode: json['zip_code'],
  );
}

class WorkshopDetails {
  String workshopName;
  String technicianName;
  String technicianContact;

  WorkshopDetails({
    required this.workshopName,
    required this.technicianName,
    required this.technicianContact,
  });

  factory WorkshopDetails.fromJson(Map<String, dynamic> json) =>
      WorkshopDetails(
        workshopName: json['workshop_name'],
        technicianName: json['technician_name'],
        technicianContact: json['technician_contact'],
      );
}

class SolarSystemDetails {
  String systemType;
  String installationDate;
  int panelCapacityKw;
  String inverterModel;
  bool batteryBackup;
  String installationCompany;

  SolarSystemDetails({
    required this.systemType,
    required this.installationDate,
    required this.panelCapacityKw,
    required this.inverterModel,
    required this.batteryBackup,
    required this.installationCompany,
  });

  factory SolarSystemDetails.fromJson(Map<String, dynamic> json) =>
      SolarSystemDetails(
        systemType: json['system_type'],
        installationDate: json['installation_date'],
        panelCapacityKw: json['panel_capacity_kw'],
        inverterModel: json['inverter_model'],
        batteryBackup: json['battery_backup'],
        installationCompany: json['installation_company'],
      );
}

class MaintenanceEntry {
  String date;
  String performedBy;
  String description;
  String issuesFound;
  String actionsTaken;

  MaintenanceEntry({
    required this.date,
    required this.performedBy,
    required this.description,
    required this.issuesFound,
    required this.actionsTaken,
  });

  factory MaintenanceEntry.fromJson(Map<String, dynamic> json) =>
      MaintenanceEntry(
        date: json['date'],
        performedBy: json['performed_by'],
        description: json['description'],
        issuesFound: json['issues_found'],
        actionsTaken: json['actions_taken'],
      );
}

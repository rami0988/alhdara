abstract class EndWorkshopState {}

class QrInitial extends EndWorkshopState {}

class QrScanSuccess extends EndWorkshopState {
  final Map<String, dynamic> data;
  QrScanSuccess(this.data);
}

class QrScanError extends EndWorkshopState {
  final String message;
  QrScanError(this.message);
}

class EndWorkshopLoading extends EndWorkshopState {}

class EndWorkshopSuccess extends EndWorkshopState {}

class EndWorkshopError extends EndWorkshopState {
  final String message;
  EndWorkshopError(this.message);
}

class RateWorkshopLoading extends EndWorkshopState {}

class RateWorkshopSuccess extends EndWorkshopState {}

class RateWorkshopError extends EndWorkshopState {
  final String message;
  RateWorkshopError(this.message);
}

// Fixed JSON with proper workshop_id
// var jsonDetails = {
//   "task_id": 21,
//   "workshop_id": 7,
//   "completion_timestamp": "2025-07-06T10:56:11.240",
//   "completed_by_members": [
//     {
//       "id": 75,
//       "name": "Employee 75",
//       "email": "employee75@example.com",
//       "number": "0933000075",
//       "type": "installation",
//       "status": "present",
//       "in_workshop": true,
//       "created_at": "2025-07-03T15:22:49.000Z",
//       "updated_at": "2025-07-03T15:22:57.000Z",
//       "pivot": {"workshop_id": 7, "employee_id": 75},
//     },
//     {
//       "id": 80,
//       "name": "Employee 80",
//       "email": "employee80@example.com",
//       "number": "0933000080",
//       "type": "installation",
//       "status": "present",
//       "in_workshop": true,
//       "created_at": "2025-07-03T15:22:49.000Z",
//       "updated_at": "2025-07-03T15:22:57.000Z",
//       "pivot": {"workshop_id": 7, "employee_id": 80},
//     },
//   ],
//   "repaired_items": [],
//   "total_repair_cost": 0,
//   "additional_notes": "ىخفث 1",
//   "summary": {
//     "total_members_involved": 2,
//     "total_items_repaired": 0,
//     "total_cost": 0,
//     "workshop_details": {
//       "id": 7,
//       "name": "Installation Workshop 3",
//       "type": "installation",
//       "status": "completed",
//     },
//   },
// };
var jsonDetails = {
{
  "task_id": 1,
  "workshop_id": 2,
  "completion_timestamp": "2025-08-13T22:45:41.617994",
  "completed_by_members": [
    {
      "id": 16,
      "name": "Employee 16",
      "email": "employee16@example.com",
      "number": "0933000016",
      "type": "maintenance",
      "status": "absent",
      "in_workshop": true,
      "created_at": "2025-07-17T19:45:19.000Z",
      "updated_at": "2025-08-01T14:13:17.000Z",
      "pivot": {
        "workshop_id": 2,
        "employee_id": 16
      }
    }
  ],
  "repaired_items": [],
  "total_repair_cost": 0.0,
  "additional_notes": "تم تصليح اللوح",
  "summary": {
    "total_members_involved": 1,
    "total_items_repaired": 0,
    "total_cost": 0.0,
    "workshop_details": {
      "id": 2,
      "name": "Workshop jennifer",
      "type": "maintenance",
      "status": "completed"
    }
  }
}
};

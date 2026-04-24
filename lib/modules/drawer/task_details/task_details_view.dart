import 'package:flutter/material.dart';
import '../../../resources/color_manager.dart';
import '../../../resources/style_manager.dart';
import '../pending_workshops/pending_workshops_model.dart';

class TaskDetailsView extends StatelessWidget {
  final TaskModel task;

  const TaskDetailsView({super.key, required this.task});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Task Details")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Customer: ${task.customer.name}",
              style: getMediumStyle(color: ColorManager.grey),
            ),
            Text(
              "Address: ${task.customer.address.street}, ${task.customer.address.city}, ${task.customer.address.state}, ${task.customer.address.zipCode}",
              style: getMediumStyle(color: ColorManager.grey),
            ),
            Text(
              "Contact: ${task.customer.contactNumber}",
              style: getMediumStyle(color: ColorManager.grey),
            ),
            const SizedBox(height: 6),
            Text(
              "Workshop: ${task.workshopDetails.workshopName}",
              style: getMediumStyle(color: ColorManager.grey),
            ),
            Text(
              "Technician: ${task.workshopDetails.technicianName}",
              style: getMediumStyle(color: ColorManager.grey),
            ),
            Text(
              "Technician Contact: ${task.workshopDetails.technicianContact}",
              style: getMediumStyle(color: ColorManager.grey),
            ),
            const SizedBox(height: 6),
            Text(
              "Scheduled Date: ${task.scheduledDate}",
              style: getMediumStyle(color: ColorManager.grey),
            ),
            Text(
              "Estimated Duration: ${task.estimatedDuration}",
              style: getMediumStyle(color: ColorManager.grey),
            ),
            Text(
              "Notes: ${task.additionalNotes}",
              style: getMediumStyle(color: ColorManager.grey),
            ),
            const SizedBox(height: 10),
            Text(
              "🔋 Solar System Info",
              style: getSemiBoldStyle(color: ColorManager.black),
            ),
            Text(
              "Type: ${task.solarSystemDetails.systemType}",
              style: getMediumStyle(color: ColorManager.grey),
            ),
            Text(
              "Installation Date: ${task.solarSystemDetails.installationDate}",
              style: getMediumStyle(color: ColorManager.grey),
            ),
            Text(
              "Panel Capacity: ${task.solarSystemDetails.panelCapacityKw} kW",
              style: getMediumStyle(color: ColorManager.grey),
            ),
            Text(
              "Inverter Model: ${task.solarSystemDetails.inverterModel}",
              style: getMediumStyle(color: ColorManager.grey),
            ),
            Text(
              "Battery Backup: ${task.solarSystemDetails.batteryBackup ? 'Yes' : 'No'}",
              style: getMediumStyle(color: ColorManager.grey),
            ),
            Text(
              "Installed By: ${task.solarSystemDetails.installationCompany}",
              style: getMediumStyle(color: ColorManager.grey),
            ),
            const SizedBox(height: 10),
            Text(
              "🛠 Maintenance History",
              style: getSemiBoldStyle(color: ColorManager.black),
            ),
            ...task.maintenanceHistory.map(
              (entry) => Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Date: ${entry.date}",
                      style: getMediumStyle(color: ColorManager.grey),
                    ),
                    Text(
                      "By: ${entry.performedBy}",
                      style: getMediumStyle(color: ColorManager.grey),
                    ),
                    Text(
                      "Description: ${entry.description}",
                      style: getMediumStyle(color: ColorManager.grey),
                    ),
                    Text(
                      "Issues: ${entry.issuesFound}",
                      style: getMediumStyle(color: ColorManager.grey),
                    ),
                    Text(
                      "Actions: ${entry.actionsTaken}",
                      style: getMediumStyle(color: ColorManager.grey),
                    ),
                    const Divider(),
                  ],
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {},
              child: Text(
                'Finish workshop',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> showInputDialog(BuildContext context) async {
  TextEditingController textController = TextEditingController();
  List<String> names = [
    "Technician A",
    "Technician B",
    "Supervisor",
    "Engineer",
  ];
  List<String> selectedNames = [];

  return showDialog(
    context: context,
    builder: (BuildContext dialogContext) {
      return StatefulBuilder(
        builder: (context, setState) {
          return Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            child: Container(
              constraints: const BoxConstraints(maxHeight: 400, maxWidth: 400),
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    "Enter Maintenance Details",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 150,
                    child: ListView.builder(
                      itemCount: names.length,
                      itemBuilder: (context, index) {
                        final name = names[index];
                        return CheckboxListTile(
                          title: Text(name),
                          value: selectedNames.contains(name),
                          onChanged: (bool? checked) {
                            setState(() {
                              if (checked == true) {
                                selectedNames.add(name);
                              } else {
                                selectedNames.remove(name);
                              }
                            });
                          },
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: textController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      hintText: "Write the maintenance note...",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () {},
                        child: const Text(
                          "Write to NFC card",
                          style: TextStyle(color: Color(0xFF00B9AD)),
                        ),
                      ),

                      TextButton(
                        onPressed: () {
                          if (selectedNames.isEmpty ||
                              textController.text.trim().isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  "Please select names and write a note",
                                ),
                              ),
                            );
                            return;
                          }

                          Navigator.pop(
                            dialogContext,
                          ); // Close the input dialog
                        },
                        child: const Text(
                          "Generate Qr Code",
                          style: TextStyle(color: Color(0xFF00B9AD)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

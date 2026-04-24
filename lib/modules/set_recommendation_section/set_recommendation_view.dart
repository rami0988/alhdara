import 'package:flutter/material.dart';
import '../../widgets/widgets.dart';

class SetRecommendationView extends StatefulWidget {
  const SetRecommendationView({super.key});

  @override
  State<SetRecommendationView> createState() => _SetRecommendationViewState();
}

class _SetRecommendationViewState extends State<SetRecommendationView> {
  final List<ElectricalItem> selectedItems = [];

  void addToCart(ElectricalItem item) {
    setState(() {
      selectedItems.add(item);
    });
  }

  void updateQuantity(int index, int newQuantity) {
    setState(() {
      selectedItems[index] = selectedItems[index].copyWith(
        quantity: newQuantity,
      );
    });
  }

  void deleteItem(int index) {
    setState(() {
      selectedItems.removeAt(index);
    });
  }

  void confirmItems() {
    int totalWattage = selectedItems.fold(
      0,
      (sum, item) => sum + (item.capacity * item.quantity),
    );

    print("✅ Total Wattage: $totalWattage W");
    // You can also show a snackbar or dialog
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text("Total Wattage: $totalWattage W")));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: myDrawer(context),
      appBar: myAppBar(context, 'Title', true),
      body: SingleChildScrollView(
        child: Center(
          child: Column(
            children: [
              ElectricalItemsList(onAddToCart: addToCart),
              Divider(),
              MaterialButton(
                child: customButton(),
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (_) => AddCustomItemDialog(onAdd: addToCart),
                  );
                },
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: const Text("Selected Items:"),
              ),
              // addedItemsList(selectedItems),
              const Padding(
                padding: EdgeInsets.all(8.0),
                child: Text("Selected Items:"),
              ),
              addedItemsList(selectedItems, updateQuantity, deleteItem),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: confirmItems,
                child: const Text("Confirm"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ElectricalItem {
  final String name;
  final IconData icon;
  final int capacity; // wattage
  final int quantity;

  ElectricalItem(
    this.name,
    this.icon, {
    required this.capacity,
    this.quantity = 1,
  });

  ElectricalItem copyWith({int? quantity}) {
    return ElectricalItem(
      name,
      icon,
      capacity: capacity,
      quantity: quantity ?? this.quantity,
    );
  }
}

List<ElectricalItem> sampleItems = [
  ElectricalItem("Fan (60W)", Icons.toys, capacity: 60),
  ElectricalItem("Fan (80W)", Icons.toys, capacity: 80),
  ElectricalItem("TV (100W)", Icons.tv, capacity: 100),
  ElectricalItem("TV (150W)", Icons.tv, capacity: 150),
  ElectricalItem("Refrigerator (150W)", Icons.kitchen, capacity: 150),
  ElectricalItem("Refrigerator (250W)", Icons.kitchen, capacity: 250),
  ElectricalItem("Microwave (1000W)", Icons.microwave, capacity: 1000),
];

class ElectricalItemsList extends StatelessWidget {
  final Function(ElectricalItem) onAddToCart;

  const ElectricalItemsList({super.key, required this.onAddToCart});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey),
      ),
      height: 250,
      width: 250,
      child: ListView.builder(
        scrollDirection: Axis.vertical,
        itemCount: sampleItems.length,
        itemBuilder: (context, index) {
          final item = sampleItems[index];
          return ListTile(
            onTap:
                () => showDialog(
                  context: context,
                  builder:
                      (_) => AddToCartDialog(item: item, onAdd: onAddToCart),
                ),
            title: Text(item.name),
            trailing: Icon(item.icon),
          );
        },
      ),
    );
  }
}

class AddToCartDialog extends StatefulWidget {
  final ElectricalItem item;
  final Function(ElectricalItem) onAdd;

  const AddToCartDialog({super.key, required this.item, required this.onAdd});

  @override
  State<AddToCartDialog> createState() => _AddToCartDialogState();
}

class _AddToCartDialogState extends State<AddToCartDialog> {
  int quantity = 1;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Add ${widget.item.name}'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text("Watt: ${widget.item.capacity}W"),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Quantity:"),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.remove),
                    onPressed: () {
                      if (quantity > 1) setState(() => quantity--);
                    },
                  ),
                  Text(quantity.toString()),
                  IconButton(
                    icon: const Icon(Icons.add),
                    onPressed: () => setState(() => quantity++),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            widget.onAdd(widget.item.copyWith(quantity: quantity));
            Navigator.pop(context);
          },
          child: const Text('Add to Cart'),
        ),
      ],
    );
  }
}

class AddCustomItemDialog extends StatefulWidget {
  final Function(ElectricalItem) onAdd;

  const AddCustomItemDialog({super.key, required this.onAdd});

  @override
  State<AddCustomItemDialog> createState() => _AddCustomItemDialogState();
}

class _AddCustomItemDialogState extends State<AddCustomItemDialog> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController wattController = TextEditingController();
  int quantity = 1;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Add Custom Electrical Item"),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: "Item Name",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: wattController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Watt Capacity",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Quantity:"),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.remove),
                      onPressed: () {
                        if (quantity > 1) {
                          setState(() => quantity--);
                        }
                      },
                    ),
                    Text(quantity.toString()),
                    IconButton(
                      icon: const Icon(Icons.add),
                      onPressed: () => setState(() => quantity++),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Cancel"),
        ),
        ElevatedButton(
          onPressed: () {
            final name = nameController.text.trim();
            final watt = int.tryParse(wattController.text) ?? 0;

            if (name.isNotEmpty && watt > 0) {
              final newItem = ElectricalItem(
                name,
                Icons.device_unknown, // icon for custom items
                capacity: watt,
                quantity: quantity,
              );
              widget.onAdd(newItem);
              Navigator.pop(context);
            }
          },
          child: const Text("Add"),
        ),
      ],
    );
  }
}

Widget addedItemsList(
  List<ElectricalItem> selectedItems,
  void Function(int index, int newQuantity) onQuantityChange,
  void Function(int index) onDelete,
) {
  return Container(
    padding: const EdgeInsets.all(5),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: Colors.grey),
    ),
    height: 250,
    width: 300,
    child: ListView.builder(
      itemCount: selectedItems.length,
      itemBuilder: (context, index) {
        final item = selectedItems[index];
        return ListTile(
          leading: Icon(item.icon),
          title: Text(item.name),
          subtitle: Text("Qty: ${item.quantity}, Capacity: ${item.capacity}W"),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Decrease quantity button
              IconButton(
                icon: const Icon(Icons.remove),
                onPressed: () {
                  if (item.quantity > 1) {
                    onQuantityChange(index, item.quantity - 1);
                  }
                },
              ),
              Text(item.quantity.toString()),
              // Increase quantity button
              IconButton(
                icon: const Icon(Icons.add),
                onPressed: () {
                  onQuantityChange(index, item.quantity + 1);
                },
              ),
              // Delete button
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: () => onDelete(index),
              ),
            ],
          ),
        );
      },
    ),
  );
}

Widget customButton() {
  return Container(
    padding: EdgeInsets.all(10),
    width: 150, // Set the width of the container
    decoration: BoxDecoration(
      color: Colors.blue, // Background color of the container
      borderRadius: BorderRadius.circular(10), // Rounded corners
    ),
    child: Center(
      child: Text(
        'Add custom item', // Text to display
        style: TextStyle(
          color: Colors.white, // Text color
          fontSize: 12, // Font size
          fontWeight: FontWeight.bold, // Bold font
        ),
      ),
    ),
  );
}

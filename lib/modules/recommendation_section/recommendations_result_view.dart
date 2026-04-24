import 'package:flutter/material.dart';
import '../products/product_discover/products_model.dart';
import 'recommendation_model.dart';

class RecommendationsResultPage extends StatelessWidget {
  final List<dynamic> items;
  final String systemType;

  const RecommendationsResultPage({
    super.key,
    required this.items,
    required this.systemType,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(systemType == 'combined_set' ? 'Combined Sets' : systemType == 'prebuilt_set' ? 'Prebuilt Sets' : 'Recommendations'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView.builder(
          itemCount: items.length,
          itemBuilder: (context, index) {
            final item = items[index];
            if (item is SolarKitModel) {
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8.0),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16.0),
                  title: Text(
                    item.name,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.description),
                      Text('Total Price: ${item.totalPrice}'),
                      Text('Discounted Price: ${item.discountedPrice}'),
                      Text('Available Count: ${item.availableCount}'),
                      Text('Recommendation Score: ${item.recommendationScore}'),
                      Text('Savings: ${item.savingsAmount} (${item.savingsPercentage}%)'),
                      Text('Total Capacity: ${item.totalCapacity}'),
                      Text('Components: ${item.componentsSummary.panel} panels, '
                          '${item.componentsSummary.inverter} inverters, '
                          '${item.componentsSummary.battery} batteries'),
                    ],
                  ),
                ),
              );
            } else if (item is SetModel) {
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8.0),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16.0),
                  title: Text(
                    item.name,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.brand.name),
                      Text('Capacity: ${item.capacity}'),
                      Text('Price: ${item.salePrice}'),
                      Text('Startup Capacity: ${item.batteryNum}'),
                    ],
                  ),
                ),
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}
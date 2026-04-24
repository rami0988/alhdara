import 'package:flutter/material.dart';
import 'package:shimmer_animation/shimmer_animation.dart';

Widget profileLoadingShimmer(BuildContext context) {
  return SingleChildScrollView(
    child: Column(
      children: [
        // Simulate ProfileHeader
        Shimmer(
          duration: const Duration(seconds: 2),
          color: Colors.grey,
          colorOpacity: 0.3,
          enabled: true,
          child: Container(
            height: MediaQuery.of(context).size.height * 0.4,
            width: double.infinity,
            color: Colors.grey.shade300,
          ),
        ),

        const SizedBox(height: 16),

        // Simulate toggleView buttons
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Expanded(
                child: Shimmer(
                  child: Container(
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Shimmer(
                  child: Container(
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        // Simulate title + value pairs
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: List.generate(3, (_) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Shimmer(
                      child: Container(
                        height: 12,
                        width: 100,
                        color: Colors.grey.shade300,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Shimmer(
                      child: Container(
                        height: 20,
                        width: double.infinity,
                        color: Colors.grey.shade300,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        ),

        const SizedBox(height: 8),

        // Simulate ListTile: "عرض النظام الخاص بي"
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Shimmer(
            child: Container(
              height: 50,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),

        const SizedBox(height: 12),

        // Simulate ListTile: "عرض سجلات الصيانة"
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Shimmer(
            child: Container(
              height: 50,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

Widget productsLoadingShimmer(BuildContext context) {
  return ListView.builder(
    padding: const EdgeInsets.all(12),
    itemCount: 6, // You can adjust this number
    itemBuilder: (context, index) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Shimmer(
          duration: const Duration(seconds: 2),
          color: Colors.grey,
          colorOpacity: 0.3,
          enabled: true,
          child: Card(
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Simulated circular image
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 16),
                  // Simulated product info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          height: 16,
                          width: double.infinity,
                          color: Colors.grey.shade300,
                        ),
                        const SizedBox(height: 8),
                        Container(
                          height: 12,
                          width: 150,
                          color: Colors.grey.shade300,
                        ),
                        const SizedBox(height: 6),
                        Container(
                          height: 12,
                          width: 100,
                          color: Colors.grey.shade300,
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Container(
                              height: 12,
                              width: 50,
                              color: Colors.grey.shade300,
                            ),
                            const SizedBox(width: 8),
                            const SizedBox(width: 8),
                            Container(
                              height: 12,
                              width: 50,
                              color: Colors.grey.shade300,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

Widget faqLoadingShimmer(BuildContext context) {
  return Shimmer(
    duration: const Duration(seconds: 2),
    color: Colors.grey,
    colorOpacity: 0.3,
    enabled: true,
    child: ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: 7, // Number of shimmer items you want to display
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 18,
                width: double.infinity,
                color: Colors.grey.shade300,
              ),
              const SizedBox(height: 8),
              Container(
                height: 12,
                width: MediaQuery.of(context).size.width * 0.8,
                color: Colors.grey.shade300,
              ),
              const SizedBox(height: 6),
              Container(
                height: 12,
                width: MediaQuery.of(context).size.width * 0.6,
                color: Colors.grey.shade300,
              ),
              const SizedBox(height: 10),
              const Divider(color: Colors.grey),
            ],
          ),
        );
      },
    ),
  );
}



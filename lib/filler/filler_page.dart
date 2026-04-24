import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';

class FillerView extends StatefulWidget {
  @override
  _FillerViewState createState() => _FillerViewState();
}

class _FillerViewState extends State<FillerView> {
  double _rating = 3.0;

  void _showRatingDialog() {
    showDialog(
      context: context,
      builder: (context) {
        double tempRating = _rating;

        return AlertDialog(
          title: const Text('Rate this product'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RatingBar.builder(
                initialRating: _rating,
                minRating: 1,
                direction: Axis.horizontal,
                allowHalfRating: true,
                itemSize: 30,
                itemPadding: const EdgeInsets.symmetric(horizontal: 4.0),
                itemBuilder:
                    (context, _) => const Icon(Icons.star, color: Colors.amber),
                onRatingUpdate: (rating) {
                  tempRating = rating;
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              child: const Text('Cancel'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            ElevatedButton(
              child: const Text('Submit'),
              onPressed: () {
                setState(() {
                  _rating = tempRating;
                });
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Thanks! You rated $_rating ⭐')),
                );
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Rating Example')),
      body: Center(
        child: ElevatedButton.icon(
          icon: const Icon(Icons.star_rate),
          label: const Text("Rate Product"),
          onPressed: _showRatingDialog,
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../widgets/widgets.dart';

class FillerView extends StatelessWidget {
  const FillerView({super.key});

  @override
  Widget build(BuildContext context) {
   return  Scaffold(
      drawer: myDrawer(context),
      appBar: myAppBar(context, 'Title', true),
      body: const Center(child: Text('filler view'),)
    );}
}

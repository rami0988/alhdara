import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../resources/color_manager.dart';
import '../../../widgets/widgets.dart';
import 'house_cubit.dart';
import 'house_states.dart';

class HouseView extends StatelessWidget {
  const HouseView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => HouseCubit(),
      child: BlocConsumer<HouseCubit, HouseStates>(
        listener: (context, state) {},
        builder: (context, state) {
          //  var cubit = HouseCubit.get(context);
          return Scaffold(
            drawer: myDrawer(context),
            appBar: myAppBar(context, 'Title', true),
            body: SingleChildScrollView(child: Column(children: [])),
          );
        },
      ),
    );
  }
}

Widget buildProductItem(
  // product,
  context,
  cubit,
) {
  return InkWell(
    onTap: () {},
    child: Container(
      margin: const EdgeInsets.all(15),
      padding: const EdgeInsets.all(8),
      height: MediaQuery.of(context).size.height * 0.15,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: ColorManager.offWhite,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              circularImage(
                context,
                'https://imageio.forbes.com/i-forbesimg/media/lists/teams/real-madrid_416x416.jpg?format=jpg',
                MediaQuery.of(context).size.width * 0.05,
              ),

              Padding(
                padding: EdgeInsets.symmetric(horizontal: 10),
                child: Text(
                  "Product name",
                  style: TextStyle(color: ColorManager.blue),
                ),
              ),
            ],
          ),
          Row(
            children: [
              highlightedText(
                'capacity: 2.5 kwh',
                const Color.fromARGB(255, 196, 255, 205),
                Colors.green,
              ),
              const Spacer(),
              highlightedText(
                'Price: 10000\$',
                const Color.fromARGB(150, 255, 255, 150),
                Colors.orangeAccent,
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

Widget buildSetItem(
  // set,
  context,
  cubit,
  // type
) {
  return InkWell(
    onTap: () {
      //   navigateTo(context, ProductDetailsPage(product.Id,));
    },
    child: Container(
      margin: const EdgeInsets.all(15),
      padding: const EdgeInsets.all(8),
      height: MediaQuery.of(context).size.height * 0.15,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: ColorManager.offWhite,
        // color: const Color.fromARGB(255, 249, 249, 249),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              circularImage(
                context,
                'https://imageio.forbes.com/i-forbesimg/media/lists/teams/real-madrid_416x416.jpg?format=jpg',
                MediaQuery.of(context).size.width * 0.05,
              ),

              //  circularImage(context, '${baseUrl}images/${product.photo}', MediaQuery.of(context).size.width * 0.05,),
              //company logo
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 10),
                child: Text(
                  "Product name",
                  style: TextStyle(color: ColorManager.blue),
                ),
              ),
            ],
          ),
          Row(
            children: [
              highlightedText(
                'capacity: 2.5 kwh',
                const Color.fromARGB(255, 196, 255, 205),
                Colors.green,
              ),
              const Spacer(),
              highlightedText(
                'Price: 10000\$',
                const Color.fromARGB(150, 255, 255, 150),
                Colors.orangeAccent,
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

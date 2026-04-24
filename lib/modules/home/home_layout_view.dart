import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../resources/color_manager.dart';
import '../../widgets/widgets.dart';
import 'home_layout_cubit.dart';
import 'home_layout_states.dart';

class HomeLayoutView extends StatelessWidget {
  const HomeLayoutView({super.key});

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return BlocProvider(
      create: (context) => HomeCubit(),
      child: BlocConsumer<HomeCubit, HomeLayoutStates>(
        listener: (context, state) {},
        builder: (context, state) {
          var cubit = HomeCubit.get(context);
          return Scaffold(
            // drawer:  myDrawer(context),
            endDrawer: myDrawer(context),
            backgroundColor: ColorManager.white,
            bottomNavigationBar: myNavBar(context, isDarkMode),
            body: cubit.screens[cubit.currentIndex],
          );
        },
      ),
    );
  }
}

//
Widget myNavBar(context, bool isDarkMode) {
  return BottomNavigationBar(
    backgroundColor: isDarkMode ? Colors.black : Colors.white,
    selectedItemColor: ColorManager.blue,
    type: BottomNavigationBarType.fixed,
    currentIndex: HomeCubit.get(context).currentIndex,
    onTap: (index) {
      HomeCubit.get(context).changeIndex(index);
    },
    items: const [
      BottomNavigationBarItem(icon: Icon(Icons.home_outlined), label: 'منزلي'),
      BottomNavigationBarItem(
        icon: Icon(Icons.build_outlined),
        label: 'الورشات',
      ),
      BottomNavigationBarItem(
        icon: Icon(Icons.thumb_up_alt_outlined),
        label: 'منظومتي',
      ),
      BottomNavigationBarItem(
        icon: Icon(Icons.factory_outlined),
        label: 'صناعي',
      ),
      BottomNavigationBarItem(
        icon: Icon(Icons.account_circle_outlined),
        label: 'المستخدم',
      ),
    ],
  );
}

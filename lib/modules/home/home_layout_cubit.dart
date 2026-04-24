import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../products/industrial_section/industrial_view.dart';
import '../products/product_discover/products_view.dart';
import '../profile_section/profile/profile_view.dart';
import '../recommendation_section/recommendation_view.dart';
import '../workshops/workshop_request/workshop_view.dart';
import 'home_layout_states.dart';

class HomeCubit extends Cubit<HomeLayoutStates> {
  HomeCubit() : super(HomeLayoutInitialState());

  static HomeCubit get(context) => BlocProvider.of(context);

  List<Widget> screens = [
    ProductsView(),
    WorkshopView(),
    RecommendationView(),
    IndustrialView(),
    const ProfileView(),
  ];

  int currentIndex = 0;

  void changeIndex(int index) {
    currentIndex = index;
    emit(HomeLayoutChangeTabState());
  }
}

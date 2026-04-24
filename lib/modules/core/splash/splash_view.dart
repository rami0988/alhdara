import 'dart:async';
import 'package:flutter/material.dart';
import '../../../resources/constants_manager.dart';
import '../../../resources/routes_manager.dart';
import '../../../utils/helpers/cache_helper.dart'; // Import CacheHelper

class SplashView extends StatefulWidget {
  const SplashView({Key? key}) : super(key: key);

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> {
  Timer? _timer;

  _startDelay() {
    _timer = Timer(const Duration(seconds: AppConstants.splashDelay), _goNext);
  }

  void _goNext() {
    final skipped = CacheHelper.getBoolean(key: 'onBoardingSkipped');
    final token = CacheHelper.getData(key: 'token');

    print("onBoardingSkipped: $skipped");
    print("Token from cache: $token");

    if (skipped == true) {
      if (token != null) {
        Navigator.pushReplacementNamed(context, Routes.homeRoute);
      } else {
        Navigator.pushReplacementNamed(context, Routes.loginRoute);
      }
    } else {
      Navigator.pushReplacementNamed(context, Routes.onBoardingRoute);
    }
  }

  @override
  void initState() {
    super.initState();
    _startDelay();
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Image(
          image: AssetImage('assets/images/1.jpg'),
        ), // Fixed to AssetImage
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

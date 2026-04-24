import 'package:flutter/material.dart';

import '../filler/filler_page.dart';
import '../modules/products/compare_products/compare_products_view_2.dart';
import '../modules/products/compare_sets/compare_sets_view_2.dart';
import '../modules/core/login/login_view.dart';
import '../modules/core/onboarding/onboarding_view.dart';
import '../modules/core/signup/signup_view.dart';
import '../modules/core/splash/splash_view.dart';
import '../modules/drawer/faq/faq_view.dart';
import '../modules/drawer/gemini/gemini_view.dart';
import '../modules/home/home_layout_view.dart';
import '../modules/profile_section/logs/logs_view.dart';
import '../modules/products/product_discover/products_view.dart';
import '../modules/profile_section/profile/profile_view.dart';
import '../modules/recommendation_section/recommendation_view.dart';
import '../modules/workshops/workshop_request/workshop_view.dart';
import 'strings_manager.dart';

class Routes {
  static const String splashRoute = "/";
  static const String onBoardingRoute = "/onBoarding";
  static const String loginRoute = "/login";
  static const String registerRoute = "/register";
  static const String forgotPasswordRoute = "/forgotPassword";
  static const String mainRoute = "/main";
  static const String communityRoute = "/community";
  static const String questionRoute = "/question";
  static const String announcementsRoute = "/announcements";
  static const String applicationsRoute = "/applications";
  static const String homeRoute = "/home";
  static const String products = "/Products";
  static const String sets = "/Sets";
  static const String profile = "/Profile";
  static const String filler = "/Filler";
  static const String gemini = "/gemini";
  static const String recommendation = "/recommend";
  static const String workshop = "/workshop";
  static const String faq = "/faq";
  static const String compare = "/compare-s";
  static const String comparep = "/compare-p";
  static const String logs = "/logs";
  static const String filler2 = "/Filler2";
}

class RouteGenerator {
  static Route<dynamic> getRoute(RouteSettings routeSettings) {
    switch (routeSettings.name) {
      case Routes.products:
        return MaterialPageRoute(builder: (_) => ProductsView());
      case Routes.loginRoute:
        return MaterialPageRoute(builder: (_) => LoginView());
      case Routes.registerRoute:
        return MaterialPageRoute(builder: (_) => SignUpView());

      case Routes.profile:
        return MaterialPageRoute(builder: (_) => ProfileView());
      case Routes.filler:
        return MaterialPageRoute(builder: (_) => FillerView());
      case Routes.gemini:
        return MaterialPageRoute(builder: (_) => GeminiView());
      case Routes.recommendation:
        return MaterialPageRoute(builder: (_) => RecommendationView());
      case Routes.workshop:
        return MaterialPageRoute(builder: (_) => WorkshopView());
      case Routes.faq:
        return MaterialPageRoute(builder: (_) => FaqView());
      case Routes.comparep:
        return MaterialPageRoute(
          builder: (_) => CompareProductsView2(product1Id: 1, product2Id: 2),
        );
      case Routes.compare:
        return MaterialPageRoute(
          builder: (_) => CompareSetsView2(set1Id: 1, set2Id: 2),
        );
      case Routes.logs:
        return MaterialPageRoute(builder: (_) => LogsView());
      case Routes.splashRoute:
        return MaterialPageRoute(builder: (_) => const SplashView());
      case Routes.onBoardingRoute:
        return MaterialPageRoute(builder: (_) => const OnboardingView());
      case Routes.homeRoute:
        return MaterialPageRoute(builder: (_) => const HomeLayoutView());
      default:
        return unDefinedRoute();
    }
  }

  static Route<dynamic> unDefinedRoute() {
    return MaterialPageRoute(
      builder:
          (_) => Scaffold(
            appBar: AppBar(title: const Text(AppStrings.noRouteFound)),
            body: const Center(child: Text(AppStrings.noRouteFound)),
          ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../../../resources/color_manager.dart';
import '../../../resources/font_manager.dart';
import '../../../resources/style_manager.dart';
import '../../../utils/helpers/cache_helper.dart';
import '../../../widgets/widgets.dart';
import '../login/login_view.dart';

class OnboardingView extends StatefulWidget {
  const OnboardingView({super.key});

  @override
  State<OnboardingView> createState() => _OnBoardingScreenState();
}

class _OnBoardingScreenState extends State<OnboardingView> {
  var boardcontroller = PageController();

  List<BoardingModle> boarding = [
    BoardingModle(body: "عنوان", title: "نص", image: "assets/images/4.jpg"),
    BoardingModle(body: "عنوان", title: "نص", image: "assets/images/9.jpg"),
    BoardingModle(body: "عنوان", title: "نص", image: "assets/images/20.jpg"),
  ];

  bool islast = false;

  void submit() {
    CacheHelper.saveData(key: 'onBoarding', value: true).then((value) {
      navigateTo(context, LoginView());
    });
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          actions: [
            TextButton(
              onPressed: () {
                submit();
              },
              child: Text(
                'تخطي',
                style: getBoldStyle(
                  color: ColorManager.blue,
                  fontSize: FontSize.s20,
                ),
              ),
            ),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(30.0),
          child: Column(
            children: [
              Directionality(
                textDirection: TextDirection.ltr,
                child: Expanded(
                  child: PageView.builder(
                    physics: const BouncingScrollPhysics(),
                    controller: boardcontroller,
                    onPageChanged: (int index) {
                      if (index == boarding.length - 1) {
                        setState(() {
                          islast = true;
                        });
                      } else {
                        setState(() {
                          islast = false;
                        });
                      }
                    },
                    itemBuilder:
                        (context, index) => bulidBoardingItem(boarding[index]),
                    itemCount: boarding.length,
                  ),
                ),
              ),
              const SizedBox(height: 40),
              Row(
                children: [
                  SmoothPageIndicator(
                    controller: boardcontroller,
                    effect: const ExpandingDotsEffect(
                      activeDotColor: ColorManager.yellow,
                      dotColor: Colors.grey,
                      dotHeight: 10,
                      expansionFactor: 4,
                      dotWidth: 10,
                      spacing: 5.0,
                    ),
                    count: boarding.length,
                  ),
                  const Spacer(),
                  FloatingActionButton(
                    backgroundColor: ColorManager.blue,
                    onPressed: () {
                      if (islast) {
                        submit();
                      }
                      boardcontroller.nextPage(
                        duration: const Duration(milliseconds: 1000),
                        curve: Curves.fastLinearToSlowEaseIn,
                      );
                    },
                    child: const Icon(Icons.arrow_forward_ios),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

//onboarding
class BoardingModle {
  final String image;
  final String title;
  final String body;
  BoardingModle({required this.body, required this.title, required this.image});
}

Widget bulidBoardingItem(BoardingModle modle) => Column(
  crossAxisAlignment: CrossAxisAlignment.end,
  children: [
    Expanded(child: Image(image: AssetImage(modle.image))),
    const SizedBox(height: 30),
    Text(
      modle.title,
      style: getBoldStyle(color: Colors.black, fontSize: FontSize.s22),
    ),
    const SizedBox(height: 15),
    Text(
      modle.body,
      style: getRegularStyle(color: Colors.black, fontSize: FontSize.s14),
    ),
    const SizedBox(height: 15),
  ],
);

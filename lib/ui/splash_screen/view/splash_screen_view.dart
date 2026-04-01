import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jadeedi/ui/splash_screen/controller/splash_screen_controller.dart';
import 'package:jadeedi/utils/app_color.dart';
import 'package:jadeedi/utils/font_style.dart';

class SplashScreenView extends StatelessWidget {
  const SplashScreenView({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<SplashScreenController>(builder: (controller) {
      return Scaffold(
        body: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Center(
              child: Text(
                "ListiFy",
                style: AppFontStyle.fontStyleW900(fontSize: 40, fontColor: AppColors.appRedColor),
              ),
            )
          ],
        ),
      );
    });
  }
}

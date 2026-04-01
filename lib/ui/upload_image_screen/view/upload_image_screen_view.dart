import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/export.dart';
import 'package:jadeedi/ui/upload_image_screen/widget/upload_image_screen_widget.dart';
import 'package:jadeedi/utils/app_color.dart';
import 'package:jadeedi/utils/enums.dart';

class UploadImageScreenView extends StatelessWidget {
  const UploadImageScreenView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: UploadImageBottomView(),
      backgroundColor: AppColors.adScreenBgColor,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        flexibleSpace: UploadImageScreenAppBar(
          title: EnumLocale.txtUploadImage.name.tr,
        ),
      ),
      body: Column(
        children: [
          UploadImageScreenTopView(),
          MainCoverImageView(),
        ],
      ),
    );
  }
}

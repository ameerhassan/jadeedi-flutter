import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jadeedi/routes/app_routes.dart';
import 'package:jadeedi/ui/my_ads_screen/model/all_ads_response_model.dart';
import 'package:jadeedi/ui/product_detail_screen/model/product_detail_response_model.dart';
import 'package:jadeedi/ui/profile_screen_view/api/setting_api.dart';
import 'package:jadeedi/ui/profile_screen_view/model/setting_api_response_model.dart';
import 'package:jadeedi/utils/database.dart';
import 'package:jadeedi/utils/enums.dart';
import 'package:jadeedi/utils/utils.dart';

class EditProductDetailController extends GetxController {
  TextEditingController productTitle = TextEditingController();
  TextEditingController productSubTitle = TextEditingController();
  TextEditingController productPrice = TextEditingController();
  TextEditingController productDescription = TextEditingController();
  String? categoryId;
  String? categoryTitle;
  SettingApiResponseModel? settingApiResponseModel;
  Product? adsData;
  Map<String, dynamic> arguments = Get.arguments ?? {};
  bool isEdit = false;

  @override
  onInit() {
    super.onInit();

    init();
    productTitle.addListener(updateButtonState);
    productSubTitle.addListener(updateButtonState);
    productPrice.addListener(updateButtonState);
    productDescription.addListener(updateButtonState);


    Utils.showLog("Database.settingApiResponseModel?.data?.currency?.symbol${Database.settingApiResponseModel?.data?.currency?.symbol}");
    Utils.showLog("Database.settingApiResponseModel?.data?.currency?.symbol${Database.currencySymbol}");
  }
  void updateButtonState() {
    update(); // ✅ rebuilds GetBuilder<EditProductDetailController>
  }


  init() async {
    // Accessing the passed argument

    log("arguments api:::::::::::::::::::::$arguments");
    adsData = arguments['ad'];
    log("arguments api:::::::::::::::::::::${adsData?.isAuctionEnabled}");

    categoryId = arguments['categoryId'] ?? adsData?.category?.id;
    categoryTitle = arguments['categoryTitle'] ?? adsData?.category?.name;

    productTitle.text = adsData?.title ?? "";
    productSubTitle.text = adsData?.subTitle ?? "";

    productPrice.text = "${adsData?.price ?? ""}";
    productDescription.text = adsData?.description ?? "";
    isEdit = arguments['editApi'] ?? false;

    Utils.showLog("editApi  :::::::::::::::: $isEdit");

    categoryId = "${adsData?.category ?? ""}";

    settingApiResponseModel = await SettingApi.callApi();
    Database.settingApiResponseModel = settingApiResponseModel;

    Utils.showLog("categoryId value: $categoryId");
    Utils.showLog("categoryTitle value: $categoryTitle");
  }

  editProductDetailValidation() {
    if (productTitle.text.trim().isEmpty) {
      Utils.showToast(Get.context!, EnumLocale.txtPleaseEnterProductTitle.name.tr);
      return;
    }

    if (productSubTitle.text.trim().isEmpty) {
      Utils.showToast(Get.context!, EnumLocale.txtPleaseEnterProductSubtitle.name.tr);
      return;
    }

    if (productPrice.text.trim().isEmpty) {
      Utils.showToast(Get.context!, EnumLocale.txtPleaseEnterProductPrice.name.tr);
      return;
    }

    final price = double.tryParse(productPrice.text.trim());
    if (price == null || price < 0) {
      Utils.showToast(Get.context!, EnumLocale.txtPleaseEnterAValidPrice.name.tr);
      return;
    }

    if (productDescription.text.trim().isEmpty) {
      Utils.showToast(Get.context!, EnumLocale.txtPleaseEnterProductDescription.name.tr);
      return;
    }

    // Get.toNamed(AppRoutes.uploadImageScreenView, arguments: {
    //   arguments.addAll({
    //     'title': productTitle.text.trim(),
    //     'subtitle': productSubTitle.text.trim(),
    //     'price': productPrice.text.trim(),
    //     'description': productDescription.text.trim(),
    //   }),
    // });

    final mergedArguments = {
      ...arguments,
      'title': productTitle.text.trim(),
      'subtitle': productSubTitle.text.trim(),
      'price': productPrice.text.trim(),
      'description': productDescription.text.trim(),
      'ad': adsData,
      'editApi': isEdit,
      'adId': adsData?.id,
    };

    Get.toNamed(
      AppRoutes.uploadImageScreenView,
      arguments: mergedArguments,
    );
  }


  @override
  void onClose() {
    productTitle.removeListener(updateButtonState);
    productSubTitle.removeListener(updateButtonState);
    productPrice.removeListener(updateButtonState);
    productDescription.removeListener(updateButtonState);
    super.onClose();
  }
}

import 'dart:developer';

import 'package:carousel_slider/carousel_options.dart';
import 'package:get/get.dart';
import 'package:incodes_payment/incodes_payment_services.dart';
import 'package:jadeedi/custom/progress_indicator/progress_dialog.dart';
import 'package:jadeedi/payment/flutter_wave/flutter_wave_services.dart';
import 'package:jadeedi/payment/razor_pay/razor_pay_service.dart';
import 'package:jadeedi/payment/stripe/stripe_service.dart';
import 'package:jadeedi/ui/featured_ads_screen/api/purchase_plan_history_api.dart';
import 'package:jadeedi/ui/featured_ads_screen/model/purchase_plan_history_model.dart';
import 'package:jadeedi/ui/login_screen/api/get_user_profile_api.dart';
import 'package:jadeedi/ui/login_screen/model/user_profile_response_model.dart';
import 'package:jadeedi/ui/subscription%20_plan_screen/api/subscription_plan_api.dart';
import 'package:jadeedi/ui/subscription%20_plan_screen/model/subscription_plan_response_model.dart';
import 'package:jadeedi/utils/app_asset.dart';
import 'package:jadeedi/utils/app_color.dart';
import 'package:jadeedi/utils/constant.dart';
import 'package:jadeedi/utils/database.dart';
import 'package:jadeedi/utils/enums.dart';
import 'package:jadeedi/utils/firebse_access_token.dart';
import 'package:jadeedi/utils/utils.dart';

class SubscriptionPlanScreenController extends GetxController {
  int currentIndex = 0;
  bool isLoading = false;
  int selectedIndex = -1;
  List<SubscriptionPlan> subscription = [];
  SubscriptionPlanResponseModel? subscriptionPlanResponseModel;
  List<SubscriptionPlan> subscriptionPlan = [];
  int selectedPaymentMethod = -1;
  PurchasePlanHistoryResponseModel? purchasePlanHistoryResponseModel;
  GetUserProfileResponseModel? getUserProfileResponseModel;

  // List image = [
  //   AppAsset.premiumPlanRed,
  //   AppAsset.premiumPlanGrey,
  //   AppAsset.premiumPlanYellow,
  //   AppAsset.premiumPlanBlue,
  // ];

  List<Map<String, dynamic>> imageList = [
    {
      'image': AppAsset.premiumPlanRed,
      'color': AppColors.redColor,
    },
    {
      'image': AppAsset.premiumPlanGrey,
      'color': AppColors.silverColor,
    },
    {
      'image': AppAsset.premiumPlanYellow,
      'color': AppColors.yellow,
    },
    {
      'image': AppAsset.premiumPlanBlue,
      'color': AppColors.blueSubPlan,
    },
  ];

  @override
  void onInit() {
    getSubscriptionPlan();
    super.onInit();
  }

  List<Map<String, dynamic>> dataList = [
    {
      'type': EnumLocale.txtBasicPremiumPlan.name.tr,
      'color': AppColors.redColor,
      'price': '250.0',
      'image': AppAsset.premiumPlanRed,
    },
    {
      'type': EnumLocale.txtSilverPremiumPlan.name.tr,
      'color': AppColors.silverColor,
      'price': '350.0',
      'image': AppAsset.premiumPlanGrey,
    },
    {
      'type': EnumLocale.txtGoldPremiumPlan.name.tr,
      'color': AppColors.yellow,
      'price': '450.0',
      'image': AppAsset.premiumPlanYellow,
    },
    {
      'type': EnumLocale.txtVVIPPremiumPlan.name.tr,
      'color': AppColors.blueSubPlan,
      'price': '550.0',
      'image': AppAsset.premiumPlanBlue,
    },
    {
      'type': EnumLocale.txtBasicPremiumPlan.name.tr,
      'color': AppColors.redColor,
      'price': '250.0',
      'image': AppAsset.premiumPlanRed,
    },
  ];

  ///select plan
  void selectPlan(int index) {
    selectedIndex = index;
    update([Constant.idFeatureAdsPlan]);
  }

  /// change payment method
  void onChangePaymentMethod(int index) async {
    selectedPaymentMethod = index;
    update();

    if (selectedIndex == -1) {
      Utils.showToast(Get.context!, 'Please select a plan first');
      return;
    }

    if (selectedPaymentMethod == -1) {
      Utils.showToast(Get.context!, 'Please select a payment method');
      return;
    }

    final selectedPlan = subscriptionPlan[selectedIndex];
    final num selectedAmount =
        selectedPlan.finalPrice ?? selectedPlan.price ?? 0;
    Utils.showLog(selectedIndex.toString());
    Utils.showLog('selectedPlan.id  ${selectedPlan.id}');
    Utils.showLog('selectedPlan.price  ${selectedPlan.price}');

    if (selectedAmount <= 0) {
      await onSubscribeFreePlan(
        id: selectedPlan.id ?? '',
        packageType: 'SubscriptionPlan',
      );
      return;
    }

    onClickPayNow(
      packageType: 'SubscriptionPlan',
      id: selectedPlan.id ?? '',
      amount: selectedAmount,
    );

    getUserProfileResponseModel = await GetUserProfileApi.callApi(
        loginUserId: Database.loginUserFirebaseId);
    Database.getUserProfileResponseModel = getUserProfileResponseModel;
    update([Constant.idProfile]);
  }

  Future<void> onSubscribeFreePlan({
    required String id,
    required String packageType,
  }) async {
    if (id.isEmpty) {
      Utils.showToast(Get.context!, EnumLocale.txtSomeThingWentWrong.name.tr);
      return;
    }

    try {
      Get.dialog(const LoadingWidget(), barrierDismissible: false);

      final token = await FirebaseAccessToken.onGet() ?? "";
      final uid = Database.getUserProfileResponseModel?.user?.firebaseUid ?? "";

      purchasePlanHistoryResponseModel = await PurchasePlanHistoryApi.callApi(
        packageId: id,
        paymentGateway: "Free",
        token: token,
        uid: uid,
        packageType: packageType,
      );

      if (Get.isDialogOpen == true) Get.back();

      if (purchasePlanHistoryResponseModel?.status == true) {
        await getSubscriptionPlan();
        getUserProfileResponseModel = await GetUserProfileApi.callApi(
            loginUserId: Database.loginUserFirebaseId);
        Database.getUserProfileResponseModel = getUserProfileResponseModel;

        update([Constant.idProfile]);
        Utils.showToast(
            Get.context!, purchasePlanHistoryResponseModel?.message ?? "");
        update([Constant.idSubscription]);

        if (Get.isOverlaysOpen) Get.back();
      } else {
        Utils.showToast(Get.context!, EnumLocale.txtSomeThingWentWrong.name.tr);
      }
    } catch (e) {
      if (Get.isDialogOpen == true) Get.back();
      Utils.showLog("Free plan subscribe failed => $e");
      Utils.showToast(Get.context!, EnumLocale.txtSomeThingWentWrong.name.tr);
    }
  }

  /// get subscription Plan api
  getSubscriptionPlan() async {
    isLoading = true;
    update([Constant.idSubscription]); // notify UI
    subscriptionPlanResponseModel = await SubscriptionPlanApi.callApi();
    subscriptionPlan.clear();
    subscriptionPlan.addAll(subscriptionPlanResponseModel?.data ?? []);

    log("subscriptionPlan list data $subscriptionPlan");

    isLoading = false;
    update([Constant.idSubscription]); // notify UI
  }

  /// slider change
  void onPageChanged(int index, CarouselPageChangedReason reason) {
    currentIndex = index;
    update([Constant.idPlanChange]);
  }

  /// payment method condition
  Future<void> onClickPayNow(
      {required String id,
      required num amount,
      required String packageType}) async {
    if (selectedPaymentMethod == -1) {
      Utils.showToast(
          Get.context!, 'EnumLocale.txtSelectPaymentMethod.name.tr');
    }
    // if (Database.settingApiResponseModel?.data?.enableRazorpay == true) {
    if (selectedPaymentMethod == 0) {
      await onClickRazorPay(amount, id, packageType);
    }
    // }
    // if (Database.settingApiResponseModel?.data?.enableStripe == true) {
    if (selectedPaymentMethod == 1) {
      await onClickStripe(amount, id, packageType);
    }
    // }
    // if (Database.settingApiResponseModel?.data?.enableFlutterwave == true) {
    if (selectedPaymentMethod == 2) {
      onClickFlutterWave(amount, id, packageType);
    }
    // }
    // if (Database.settingApiResponseModel?.data?.enableGooglePlay == true) {
    if (selectedPaymentMethod == 3) {
      onClickPayStack(amount, id, packageType);
    }
    // }
    // if (Database.settingApiResponseModel?.data?.enableGooglePlay == true) {
    if (selectedPaymentMethod == 5) {
      onClickPayPal(amount, id, packageType);
    }
    // }

    // if (Database.settingApiResponseModel?.data?.enableGooglePlay == true) {
    if (selectedPaymentMethod == 6) {
      onClickInAppPurchase(amount, id, packageType);
    }
    // }
    //
    // if (Database.settingApiResponseModel?.data?.enableGooglePlay == true) {
    if (selectedPaymentMethod == 7) {
      onClickCashFree(amount, id, packageType);
    }
    // }
  }

  /// razor pay
  Future<void> onClickRazorPayOld(
      num amount, String id, String packageType) async {
    Utils.showLog("Razorpay Payment Working....");

    try {
      Get.dialog(const LoadingWidget(),
          barrierDismissible: false); // Start Loading...
      RazorPayService().init(
        razorKey:
            Database.settingApiResponseModel?.data?.razorpaySecretKey ?? '',
        // razorKey: "rzp_test_SjZz9HC7RGCfCb",
        callback: () async {
          final token = await FirebaseAccessToken.onGet() ?? "";
          final uid =
              Database.getUserProfileResponseModel?.user?.firebaseUid ?? "";

          Utils.showLog("RazorPay Payment Successfully");

          Get.dialog(const LoadingWidget(),
              barrierDismissible: false); // Start Loading...

          // purchaseCoinPlan = await PurchaseCoinPlanApi.callApi(coinPlanId: id, paymentGateway: "RazorPay", token: token, uid: uid);
          purchasePlanHistoryResponseModel =
              await PurchasePlanHistoryApi.callApi(
                  packageId: id,
                  paymentGateway: "razorpay",
                  token: token,
                  uid: uid,
                  packageType: packageType);

          Get.back(); // Stop Loading...

          if (purchasePlanHistoryResponseModel?.status == true) {
            getSubscriptionPlan();
            getUserProfileResponseModel = await GetUserProfileApi.callApi(
                loginUserId: Database.loginUserFirebaseId);
            Database.getUserProfileResponseModel = getUserProfileResponseModel;
            update([Constant.idProfile]);
            Utils.showToast(
                Get.context!, purchasePlanHistoryResponseModel?.message ?? "");
            update([Constant.idSubscription]);

            Get.back(); // Close Bottom Sheet...
          } else {
            Utils.showToast(
                Get.context!, EnumLocale.txtSomeThingWentWrong.name.tr);
          }
        },
      );
      await 1.seconds.delay();
      RazorPayService().razorPayCheckout((amount * 100).toInt());
      Get.back(); // Stop Loading...
    } catch (e) {
      Get.back(); // Stop Loading...
      Utils.showLog("RazorPay Payment Failed => $e");
    }
  }

  Future<void> onClickRazorPay(
      num amount, String id, String packageType) async {
    Utils.showLog("Razorpay Payment (Incodes) starting...");

    try {
      // Razorpay key from settings (fallback test key if empty)
      final razorKey = "rzp_test_SjZz9HC7RGCfCb" ?? '';
      // final razorKey = Database.settingApiResponseModel?.data?.razorpaySecretKey ?? '';
      final email =
          Database.getUserProfileResponseModel?.user?.email ?? "test@gmail.com";
      final contact =
          (Database.getUserProfileResponseModel?.user?.phoneNumber ??
              Database.getUserProfileResponseModel?.user?.phoneNumber ??
              "+91-1234567890");

      final appName = EnumLocale.txtAppName.name.tr;

      // Convert ARGB int color -> "#RRGGBB" hex
      String _toHex6(int argb) {
        final hex8 = argb.toRadixString(16).padLeft(8, '0'); // AARRGGBB
        return '#${hex8.substring(2)}'; // RRGGBB
      }

      final colorHex = _toHex6(AppColors.appRedColor.value);
      final currency =
          Database.settingApiResponseModel?.data?.currency?.currencyCode ??
              "INR";

      await IncodesPaymentServices.razorPayPayment(
        razorpayKey: razorKey.isNotEmpty ? razorKey : "rzp_test_SjZz9HC7RGCfCb",
        contactNumber: contact,
        emailId: email,
        amount: amount.toDouble(), // RUPEES (Incodes અંદર paisa convert કરે છે)
        appName: appName,
        colorCode: colorHex, // e.g. "#ff5a5f"
        currency: currency,
        description: 'Purchase $packageType plan',

        // OPTIONAL: custom toast બતાવવો હોય તો onShowToast આપો

        onPaymentSuccess: () async {
          // ✅ Payment success પછી તમારો existing flow જ
          try {
            Get.dialog(const LoadingWidget(), barrierDismissible: false);

            final token = await FirebaseAccessToken.onGet() ?? "";
            final uid =
                Database.getUserProfileResponseModel?.user?.firebaseUid ?? "";

            purchasePlanHistoryResponseModel =
                await PurchasePlanHistoryApi.callApi(
              packageId: id,
              paymentGateway: "razorpay",
              token: token,
              uid: uid,
              packageType: packageType,
            );

            Get.back(); // Stop Loading

            if (purchasePlanHistoryResponseModel?.status == true) {
              // તમારા જ calls
              getSubscriptionPlan();
              getUserProfileResponseModel = await GetUserProfileApi.callApi(
                  loginUserId: Database.loginUserFirebaseId);
              Database.getUserProfileResponseModel =
                  getUserProfileResponseModel;

              update([Constant.idProfile]);
              Utils.showToast(Get.context!,
                  purchasePlanHistoryResponseModel?.message ?? "");
              update([Constant.idSubscription]);

              // bottom sheet બંધ હોય તો skip
              if (Get.isOverlaysOpen) Get.back();
            } else {
              Utils.showToast(
                  Get.context!, EnumLocale.txtSomeThingWentWrong.name.tr);
            }
          } catch (e) {
            if (Get.isDialogOpen == true) Get.back();
            Utils.showLog("Post-payment API error => $e");
            Utils.showToast(
                Get.context!, EnumLocale.txtSomeThingWentWrong.name.tr);
          }
        },

        onPaymentFailure: () {
          Utils.showToast(Get.context!, "Payment failed. Please try again.");
        },

        onExternalWallet: () {
          Utils.showLog("RazorPay External Wallet selected");
        },
      );
    } catch (e) {
      if (Get.isDialogOpen == true) Get.back();
      Utils.showLog("RazorPay Payment Failed => $e");
      Utils.showToast(Get.context!, "Unable to start payment.");
    }
  }

  /// stripe payment
  Future<void> onClickStripeOld(
      num amount, String id, String packageType) async {
    try {
      Utils.showLog("Stripe Payment Working...");

      Get.dialog(const LoadingWidget(),
          barrierDismissible: false); // Start Loading...
      await StripeService().init(isTest: true);
      await 1.seconds.delay();

      StripeService()
          .stripePay(
        amount: (amount * 100).toInt(),
        callback: () async {
          final token = await FirebaseAccessToken.onGet() ?? "";
          final uid =
              Database.getUserProfileResponseModel?.user?.firebaseUid ?? "";

          Utils.showLog("Stripe Payment Success Method Called....");

          Get.dialog(const LoadingWidget(),
              barrierDismissible: false); // Start Loading...

          // purchaseCoinPlan = await PurchaseCoinPlanApi.callApi(coinPlanId: id, paymentGateway: "Stripe", token: token, uid: uid);
          purchasePlanHistoryResponseModel =
              await PurchasePlanHistoryApi.callApi(
                  packageId: id,
                  paymentGateway: "Stripe",
                  token: token,
                  uid: uid,
                  packageType: packageType);

          Get.back(); // Stop Loading...

          if (purchasePlanHistoryResponseModel?.status == true) {
            getSubscriptionPlan();
            getUserProfileResponseModel = await GetUserProfileApi.callApi(
                loginUserId: Database.loginUserFirebaseId);
            Database.getUserProfileResponseModel = getUserProfileResponseModel;
            update([Constant.idProfile]);
            Utils.showToast(
                Get.context!, purchasePlanHistoryResponseModel?.message ?? "");
            update([Constant.idSubscription]);

            Get.back(); // Close Bottom Sheet...
          } else {
            Utils.showToast(
                Get.context!, EnumLocale.txtSomeThingWentWrong.name.tr);
          }
        },
      )
          .then((value) async {
        Utils.showLog("Stripe Payment Successfully");
      }).catchError((e) {
        Utils.showLog("Stripe Payment Error !!!");
      });
      Get.back();
    } catch (e) {
      Get.back();
      Utils.showLog("Stripe Payment Failed !! => $e");
    }
  }

  Future<void> onClickStripe(num amount, String id, String packageType) async {
    try {
      Utils.showLog("Stripe Payment (Incodes) starting...");

      final publishableKey1 = Database
              .settingApiResponseModel?.data?.stripePublicKey ??
          "YOUR_STRIPE_PUBLISHABLE_KEY";
      final publishableKey =
          Database.settingApiResponseModel?.data?.stripePublicKey ??
              "YOUR_STRIPE_PUBLISHABLE_KEY";

      final secretKey1 = Database
              .settingApiResponseModel?.data?.stripePrivateKey ??
          "YOUR_STRIPE_SECRET_KEY";

      final secretKey =
          Database.settingApiResponseModel?.data?.stripePrivateKey ??
              "YOUR_STRIPE_SECRET_KEY";

      final currency =
          Database.settingApiResponseModel?.data?.currency?.currencyCode ??
              "INR";
      final merchantDisplayName = EnumLocale.txtAppName.name.tr;
      final merchantCountryCode = "IN";

      // Stripe needs smallest unit (paise/cents)
      final int minorAmount = (amount * 100).toInt();

      // --- Show loader until we're about to open the sheet (old UX) ---
      Get.dialog(const LoadingWidget(), barrierDismissible: false);
      await 600.milliseconds.delay();
      if (Get.isDialogOpen == true) Get.back();

      await IncodesPaymentServices.stripePayment(
        amount: minorAmount, // e.g. paise/cents
        currency: currency, // e.g. "INR"/"USD"
        secretKey: secretKey,
        publishableKey: publishableKey,
        merchantCountryCode: merchantCountryCode,
        merchantDisplayName: merchantDisplayName,
        description: "Purchase $packageType plan",
        isTest: true,

        onPaymentSuccess: () async {
          // ✅ SAME post-payment flow you asked for
          try {
            Get.dialog(const LoadingWidget(), barrierDismissible: false);

            final token = await FirebaseAccessToken.onGet() ?? "";
            final uid =
                Database.getUserProfileResponseModel?.user?.firebaseUid ?? "";

            purchasePlanHistoryResponseModel =
                await PurchasePlanHistoryApi.callApi(
              packageId: id,
              paymentGateway: "Stripe",
              token: token,
              uid: uid,
              packageType: packageType,
            );

            Get.back(); // Stop Loading

            if (purchasePlanHistoryResponseModel?.status == true) {
              // Your subscription/profile refresh flow
              getSubscriptionPlan();
              getUserProfileResponseModel = await GetUserProfileApi.callApi(
                  loginUserId: Database.loginUserFirebaseId);
              Database.getUserProfileResponseModel =
                  getUserProfileResponseModel;

              update([Constant.idProfile]);
              Utils.showToast(Get.context!,
                  purchasePlanHistoryResponseModel?.message ?? "");
              update([Constant.idSubscription]);

              // Close bottom sheet if open
              if (Get.isOverlaysOpen) Get.back();
            } else {
              Utils.showToast(
                  Get.context!, EnumLocale.txtSomeThingWentWrong.name.tr);
            }
          } catch (e) {
            if (Get.isDialogOpen == true) Get.back();
            Utils.showLog("Post-payment API error => $e");
            Utils.showToast(
                Get.context!, EnumLocale.txtSomeThingWentWrong.name.tr);
          }
        },

        onPaymentFailure: () {
          Utils.showToast(Get.context!, "Payment failed. Please try again.");
        },
      );

      Utils.showLog("Stripe payment flow finished.");
    } catch (e) {
      if (Get.isDialogOpen == true) Get.back();
      Utils.showLog("Stripe Payment Failed !! => $e");
      Utils.showToast(Get.context!, "Unable to start Stripe payment.");
    }
  }

  /// flutter wave
  Future<void> onClickFlutterWaveOld(
      num amount, String id, String packageType) async {
    Utils.showLog("Flutter Wave Payment Working....");
    try {
      Get.dialog(const LoadingWidget(),
          barrierDismissible: false); // Start Loading...
      FlutterWaveService.init(
        context: Get.context!,
        amount: (amount * 100).toString(),
        onPaymentComplete: () async {
          final token = await FirebaseAccessToken.onGet() ?? "";
          final uid =
              Database.getUserProfileResponseModel?.user?.firebaseUid ?? "";

          Utils.showLog("Flutter Wave Payment Successfully");

          Get.dialog(const LoadingWidget(),
              barrierDismissible: false); // Start Loading...

          // purchaseCoinPlan = await PurchaseCoinPlanApi.callApi(coinPlanId: id, paymentGateway: "Stripe", token: token, uid: uid);
          purchasePlanHistoryResponseModel =
              await PurchasePlanHistoryApi.callApi(
                  packageId: id,
                  paymentGateway: "RazorPay",
                  token: token,
                  uid: uid,
                  packageType: packageType);

          Get.back();

          if (purchasePlanHistoryResponseModel?.status == true) {
            getSubscriptionPlan();
            getUserProfileResponseModel = await GetUserProfileApi.callApi(
                loginUserId: Database.loginUserFirebaseId);
            Database.getUserProfileResponseModel = getUserProfileResponseModel;
            update([Constant.idProfile]);

            Utils.showToast(
                Get.context!, purchasePlanHistoryResponseModel?.message ?? "");
            update([Constant.idSubscription]);

            Get.back();
          } else {
            Utils.showToast(
                Get.context!, EnumLocale.txtSomeThingWentWrong.name.tr);
          }
        },
      );
      update();
      Get.back();
    } catch (e) {
      Get.back();
      Utils.showLog("Flutter Wave Payment Failed => $e");
    }
  }

  Future<void> onClickFlutterWave(
      num amount, String id, String packageType) async {
    Utils.showLog("Flutterwave Payment (Incodes) starting...");
    try {
      // Start Loading...
      Get.dialog(const LoadingWidget(), barrierDismissible: false);

      // Keys / customer info
      final publicKey1 =
          Database.settingApiResponseModel?.data?.flutterwaveKeyId ??
              "YOUR_FLUTTERWAVE_PUBLIC_KEY";
      final publicKey =
          Database.settingApiResponseModel?.data?.flutterwaveKeyId ??
              "YOUR_FLUTTERWAVE_PUBLIC_KEY";

      final currency =
          Database.settingApiResponseModel?.data?.currency?.currencyCode ??
              "NGN";

      final customerName =
          Database.getUserProfileResponseModel?.user?.name ?? "User";

      final customerEmail = Database.getUserProfileResponseModel?.user?.email ??
          "testUser@gmail.com";

      // Close loader right before opening payment sheet (so it doesn't block UI)
      if (Get.isDialogOpen == true) Get.back();

      // IncodesPaymentServices: amount in MAJOR units (no *100)
      await IncodesPaymentServices.flutterWavePayment(
        context: Get.context!,
        publicKey: publicKey,
        currency: currency,
        amount: amount.toString(),
        customerName: customerName,
        customerEmail: customerEmail,
        onPaymentSuccess: () async {
          // SAME success flow as your old method ↓
          try {
            Get.dialog(const LoadingWidget(),
                barrierDismissible: false); // Start Loading...

            final token = await FirebaseAccessToken.onGet() ?? "";
            final uid =
                Database.getUserProfileResponseModel?.user?.firebaseUid ?? "";

            Utils.showLog("Flutter Wave Payment Successfully");

            // NOTE: Keeping your original gateway name ("RazorPay") as-is
            purchasePlanHistoryResponseModel =
                await PurchasePlanHistoryApi.callApi(
              packageId: id,
              paymentGateway: "RazorPay",
              token: token,
              uid: uid,
              packageType: packageType,
            );

            Get.back(); // Stop Loading...

            if (purchasePlanHistoryResponseModel?.status == true) {
              getSubscriptionPlan();
              getUserProfileResponseModel = await GetUserProfileApi.callApi(
                  loginUserId: Database.loginUserFirebaseId);
              Database.getUserProfileResponseModel =
                  getUserProfileResponseModel;

              update([Constant.idProfile]);
              Utils.showToast(Get.context!,
                  purchasePlanHistoryResponseModel?.message ?? "");
              update([Constant.idSubscription]);

              // Close Bottom Sheet...
              if (Get.isOverlaysOpen) Get.back();
            } else {
              Utils.showToast(
                  Get.context!, EnumLocale.txtSomeThingWentWrong.name.tr);
            }
          } catch (e) {
            if (Get.isDialogOpen == true) Get.back();
            Utils.showLog("Flutterwave post-payment error => $e");
            Utils.showToast(
                Get.context!, EnumLocale.txtSomeThingWentWrong.name.tr);
          }
        },
        onPaymentFailure: () {
          Utils.showToast(Get.context!, "Payment failed. Please try again.");
        },
      );

      // Keep your original trailing calls safe:
      update();
      if (Get.isDialogOpen == true) Get.back(); // Stop Loading if still open
      Utils.showLog("Flutterwave payment flow finished.");
    } catch (e) {
      if (Get.isDialogOpen == true) Get.back(); // Stop Loading...
      Utils.showLog("Flutter Wave Payment Failed => $e");
    }
  }

  ///pay stack payment

  Future<void> onClickPayStack(
      num amount, String id, String packageType) async {
    Utils.showLog("Paystack Payment (Incodes) starting...");
    try {
      // Start Loading...
      Get.dialog(const LoadingWidget(), barrierDismissible: false);

      // --- Keys / customer info ---
      // NOTE: તમારા settings model પ્રમાણે field નામ adjust કરજો (e.g. paystackSecretKey)
      final settingsSecret =
          Database.settingApiResponseModel?.data?.stripePrivateKey; // Use correct property in real code if paystackSecretKey exists
      final secretKey1 = (settingsSecret != null && settingsSecret.isNotEmpty)
          ? settingsSecret
          : "YOUR_PAYSTACK_SECRET_KEY"; // fallback test key
      final secretKey =
          (settingsSecret != null && settingsSecret.isNotEmpty) ? settingsSecret : "YOUR_PAYSTACK_SECRET_KEY"; // fallback test key
      final customerEmail = Database.getUserProfileResponseModel?.user?.email ??
          "testuser@gmail.com";

      final currency1 =
          Database.settingApiResponseModel?.data?.currency?.currencyCode ??
              "NGN";
      final currency = "NGN";
      // Loader block ન રહે એ માટે sheet ખોલતા પહેલાં બંધ કરો
      if (Get.isDialogOpen == true) Get.back();

      // Incodes Paystack: amount **major unit** માં આપો (₦200 => 200)
      await IncodesPaymentServices.payStackPayment(
        context: Get.context!,
        secretKey: secretKey,
        customerEmail: customerEmail,
        amount: amount.toInt(), // major (no *100 here)
        currency: currency,

        onPaymentSuccess: () async {
          // ✅ SAME post-payment flow that your Flutterwave method had
          try {
            Get.dialog(const LoadingWidget(),
                barrierDismissible: false); // Start Loading...

            final token = await FirebaseAccessToken.onGet() ?? "";
            final uid =
                Database.getUserProfileResponseModel?.user?.firebaseUid ?? "";

            Utils.showLog("Paystack Payment Successfully");

            // NOTE: Keeping your original gateway name "RazorPay" as-is (as requested)
            purchasePlanHistoryResponseModel =
                await PurchasePlanHistoryApi.callApi(
              packageId: id,
              paymentGateway: "RazorPay",
              token: token,
              uid: uid,
              packageType: packageType,
            );

            Get.back(); // Stop Loading...

            if (purchasePlanHistoryResponseModel?.status == true) {
              getSubscriptionPlan();
              getUserProfileResponseModel = await GetUserProfileApi.callApi(
                  loginUserId: Database.loginUserFirebaseId);
              Database.getUserProfileResponseModel =
                  getUserProfileResponseModel;

              update([Constant.idProfile]);
              Utils.showToast(Get.context!,
                  purchasePlanHistoryResponseModel?.message ?? "");
              update([Constant.idSubscription]);

              // Close Bottom Sheet...
              if (Get.isOverlaysOpen) Get.back();
            } else {
              Utils.showToast(
                  Get.context!, EnumLocale.txtSomeThingWentWrong.name.tr);
            }
          } catch (e) {
            if (Get.isDialogOpen == true) Get.back();
            Utils.showLog("Paystack post-payment error => $e");
            Utils.showToast(
                Get.context!, EnumLocale.txtSomeThingWentWrong.name.tr);
          }
        },

        onPaymentFailure: () {
          Utils.showToast(Get.context!, "Payment failed. Please try again.");
        },
      );

      // trailing original calls (safety)
      update();
      if (Get.isDialogOpen == true) Get.back();
      Utils.showLog("Paystack payment flow finished.");
    } catch (e) {
      if (Get.isDialogOpen == true) Get.back();
      Utils.showLog("Paystack Payment Failed => $e");
    }
  }

  ///pay pal payment

  Future<void> onClickPayPal(num amount, String id, String packageType) async {
    Utils.showLog("PayPal Payment (Incodes) starting...");
    try {
      // Start Loading...
      Get.dialog(const LoadingWidget(), barrierDismissible: false);

      // --- Keys / customer info ---
      final customerEmail = Database.getUserProfileResponseModel?.user?.email ??
          "testuser@gmail.com";

      final currency =
          "USD"; // PayPal currency (set according to your requirement)

      // Loader block ન રહે એ માટે sheet ખોલતા પહેલાં બંધ કરો
      if (Get.isDialogOpen == true) Get.back();

      // Incodes PayPal integration
      await IncodesPaymentServices.paypalPayment(
        context: Get.context!,
        clientId:
            "YOUR_PAYPAL_CLIENT_ID",
        secretKey:
            "YOUR_PAYPAL_SECRET_KEY",
        transactions: [
          {
            "amount": {
              "total": amount.toString(), // dynamic amount
              "currency": currency,
              "details": {
                "subtotal": amount.toString(),
                "shipping": '0',
                "shipping_discount": 0
              },
            },
            "description": "Subscription purchase via PayPal",
            "item_list": {
              "items": [
                {
                  "name": "Subscription Plan",
                  "quantity": 1,
                  "price": amount.toString(),
                  "currency": currency
                },
              ],
            },
          },
        ],

        // ✅ Success
        onPaymentSuccess: () async {
          try {
            Get.dialog(const LoadingWidget(),
                barrierDismissible: false); // Start Loading...

            final token = await FirebaseAccessToken.onGet() ?? "";
            final uid =
                Database.getUserProfileResponseModel?.user?.firebaseUid ?? "";

            Utils.showLog("PayPal Payment Successfully");

            // NOTE: Keeping your original gateway name "RazorPay" as-is (as requested)
            purchasePlanHistoryResponseModel =
                await PurchasePlanHistoryApi.callApi(
              packageId: id,
              paymentGateway: "RazorPay",
              token: token,
              uid: uid,
              packageType: packageType,
            );

            Get.back(); // Stop Loading...

            if (purchasePlanHistoryResponseModel?.status == true) {
              getSubscriptionPlan();
              getUserProfileResponseModel = await GetUserProfileApi.callApi(
                  loginUserId: Database.loginUserFirebaseId);
              Database.getUserProfileResponseModel =
                  getUserProfileResponseModel;

              update([Constant.idProfile]);
              Utils.showToast(Get.context!,
                  purchasePlanHistoryResponseModel?.message ?? "");
              update([Constant.idSubscription]);

              // Close Bottom Sheet...
              if (Get.isOverlaysOpen) Get.back();
            } else {
              Utils.showToast(
                  Get.context!, EnumLocale.txtSomeThingWentWrong.name.tr);
            }
          } catch (e) {
            if (Get.isDialogOpen == true) Get.back();
            Utils.showLog("PayPal post-payment error => $e");
            Utils.showToast(
                Get.context!, EnumLocale.txtSomeThingWentWrong.name.tr);
          }
        },

        // ❌ Failure
        onPaymentFailure: () {
          Utils.showToast(Get.context!, "Payment failed. Please try again.");
        },
      );

      // trailing original calls (safety)
      update();
      if (Get.isDialogOpen == true) Get.back();
      Utils.showLog("PayPal payment flow finished.");
    } catch (e) {
      if (Get.isDialogOpen == true) Get.back();
      Utils.showLog("PayPal Payment Failed => $e");
    }
  }

  ///in app purchase payment
  Future<void> onClickInAppPurchase(
      num amount, String id, String packageType) async {
    Utils.showLog("InAppPurchase Payment (Incodes) starting...");
    try {
      // Start Loading...
      Get.dialog(const LoadingWidget(), barrierDismissible: false);

      final userId =
          Database.getUserProfileResponseModel?.user?.id.toString() ?? "123456";
      final productId =
          "com.android.coin100"; // 👉 Tamara productId yaha set karo

      // Loader block ન રહે એ માટે sheet ખોલતા પહેલાં બંધ કરો
      if (Get.isDialogOpen == true) Get.back();

      // ✅ Incodes InAppPurchase integration
      await IncodesPaymentServices.inAppPurchasePayment(
        userId: userId,
        productIds: [productId],
        amount: amount.toDouble(),

        // Success callback
        onPaymentSuccess: () async {
          try {
            Get.dialog(const LoadingWidget(),
                barrierDismissible: false); // Start Loading...

            final token = await FirebaseAccessToken.onGet() ?? "";
            final uid =
                Database.getUserProfileResponseModel?.user?.firebaseUid ?? "";

            Utils.showLog("InAppPurchase Payment Successfully");

            // NOTE: Gateway name tamaru requirement pramane mukvo
            purchasePlanHistoryResponseModel =
                await PurchasePlanHistoryApi.callApi(
              packageId: id,
              paymentGateway: "InAppPurchase",
              token: token,
              uid: uid,
              packageType: packageType,
            );

            Get.back(); // Stop Loading...

            if (purchasePlanHistoryResponseModel?.status == true) {
              getSubscriptionPlan();
              getUserProfileResponseModel = await GetUserProfileApi.callApi(
                  loginUserId: Database.loginUserFirebaseId);
              Database.getUserProfileResponseModel =
                  getUserProfileResponseModel;

              update([Constant.idProfile]);
              Utils.showToast(Get.context!,
                  purchasePlanHistoryResponseModel?.message ?? "");
              update([Constant.idSubscription]);

              // Close Bottom Sheet...
              if (Get.isOverlaysOpen) Get.back();
            } else {
              Utils.showToast(
                  Get.context!, EnumLocale.txtSomeThingWentWrong.name.tr);
            }
          } catch (e) {
            if (Get.isDialogOpen == true) Get.back();
            Utils.showLog("InAppPurchase post-payment error => $e");
            Utils.showToast(
                Get.context!, EnumLocale.txtSomeThingWentWrong.name.tr);
          }
        },

        // Failure callback
        onPaymentFailure: () {
          Utils.showToast(Get.context!, "Payment failed. Please try again.");
        },
      );

      // trailing original calls (safety)
      update();
      if (Get.isDialogOpen == true) Get.back();
      Utils.showLog("InAppPurchase payment flow finished.");
    } catch (e) {
      if (Get.isDialogOpen == true) Get.back();
      Utils.showLog("InAppPurchase Payment Failed => $e");
    }
  }

  ///cash free payment

  Future<void> onClickCashFree(
      num amount, String id, String packageType) async {
    Utils.showLog("CashFree Payment (Incodes) starting...");
    try {
      // Start Loading...
      Get.dialog(const LoadingWidget(), barrierDismissible: false);

      final customerName =
          "${Database.getUserProfileResponseModel?.user?.name ?? "John"}";
      final customerEmail = Database.getUserProfileResponseModel?.user?.email ??
          "john@example.com";
      final customerPhone1 =
          Database.getUserProfileResponseModel?.user?.phoneNumber ??
              "9876543210";

      final customerPhone = "9876543210";

      if (Get.isDialogOpen == true) Get.back();

      // ✅ Incodes CashFree integration
      await IncodesPaymentServices.cashFreePayment(
        context: Get.context!,
        clientId: "TEST430329ae80e0f32e41a393d78b923034",
        clientSecret: "TESTaf195616268bd6202eeb3bf8dc458956e7192a85",
        amount: amount.toDouble(),
        currency: "INR",
        customerName: customerName,
        customerEmail: customerEmail,
        customerPhone: customerPhone,
        paymentGatewayName: "Cashfree",

        // Success callback
        onPaymentSuccess: () async {
          try {
            Get.dialog(const LoadingWidget(),
                barrierDismissible: false); // Start Loading...

            final token = await FirebaseAccessToken.onGet() ?? "";
            final uid =
                Database.getUserProfileResponseModel?.user?.firebaseUid ?? "";

            Utils.showLog("CashFree Payment Successfully");

            purchasePlanHistoryResponseModel =
                await PurchasePlanHistoryApi.callApi(
              packageId: id,
              paymentGateway: "Cashfree",
              token: token,
              uid: uid,
              packageType: packageType,
            );

            Get.back(); // Stop Loading...

            if (purchasePlanHistoryResponseModel?.status == true) {
              getSubscriptionPlan();
              getUserProfileResponseModel = await GetUserProfileApi.callApi(
                  loginUserId: Database.loginUserFirebaseId);
              Database.getUserProfileResponseModel =
                  getUserProfileResponseModel;

              update([Constant.idProfile]);
              Utils.showToast(Get.context!,
                  purchasePlanHistoryResponseModel?.message ?? "");
              update([Constant.idSubscription]);

              // Close Bottom Sheet...
              if (Get.isOverlaysOpen) Get.back();
            } else {
              Utils.showToast(
                  Get.context!, EnumLocale.txtSomeThingWentWrong.name.tr);
            }
          } catch (e) {
            if (Get.isDialogOpen == true) Get.back();
            Utils.showLog("CashFree post-payment error => $e");
            Utils.showToast(
                Get.context!, EnumLocale.txtSomeThingWentWrong.name.tr);
          }
        },

        // Failure callback
        onPaymentFailure: () {
          Utils.showToast(Get.context!, "Payment failed. Please try again.");
        },
      );

      // trailing original calls (safety)
      update();
      if (Get.isDialogOpen == true) Get.back();
      Utils.showLog("CashFree payment flow finished.");
    } catch (e) {
      if (Get.isDialogOpen == true) Get.back();
      Utils.showLog("CashFree Payment Failed => $e");
    }
  }
}

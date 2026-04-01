import 'package:get/get.dart';
import 'package:jadeedi/ui/review_screen/controller/review_screen_controller.dart';

class ReviewScreenBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ReviewScreenController>(() => ReviewScreenController());
  }
}

import 'package:get/get.dart';
import 'package:jadeedi/ui/categories_screen/controller/categories_screen_controller.dart';

class CategoriesScreenBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CategoriesScreenController>(() => CategoriesScreenController());
  }
}

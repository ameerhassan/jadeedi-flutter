import 'package:get/get.dart';
import 'package:jadeedi/ui/confirm_location/controller/confirm_location_controller.dart';
import 'package:jadeedi/ui/near_by_listing_screen/controller/map_controller.dart';

class ConfirmLocationBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ConfirmLocationScreenController>(() => ConfirmLocationScreenController());
    Get.lazyPut<MapController>(() => MapController());
  }
}

import 'package:get/get.dart';
import 'package:jadeedi/ui/location_screen/controller/location_screen_controller.dart';
import 'package:jadeedi/ui/near_by_listing_screen/controller/map_controller.dart';

class LocationScreenBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<LocationScreenController>(() => LocationScreenController());
    Get.lazyPut<MapController>(() => MapController());
  }
}

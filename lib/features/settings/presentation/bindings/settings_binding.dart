import 'package:get/get.dart';
import '../controllers/settings_controller.dart';
import 'profile_binding.dart';

class SettingsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => SettingsController(), fenix: true);
    ProfileBinding().dependencies();
  }
}

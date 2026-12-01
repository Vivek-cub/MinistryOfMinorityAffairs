import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/bindings_interface.dart';
import 'package:get/get_instance/src/extension_instance.dart';
import 'package:ministry_of_minority_affairs/app/modules/dmwo/controller/dmwolist_controller.dart';
import 'package:ministry_of_minority_affairs/app/modules/dmwo/data/repo/dmwolist_repo_impl.dart';
import 'package:ministry_of_minority_affairs/app/services/api_service.dart';
import 'package:ministry_of_minority_affairs/app/services/auth_service.dart';

class DMWOListBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DMWOListController>(
      () => DMWOListController(
        DMWOListRepoImpl(Get.find<ApiService>()),
        Get.find<AuthService>(),
      ),
    );
  }
}

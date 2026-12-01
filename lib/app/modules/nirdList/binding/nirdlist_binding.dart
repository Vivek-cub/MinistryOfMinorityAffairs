import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/bindings_interface.dart';
import 'package:get/get_instance/src/extension_instance.dart';
import 'package:ministry_of_minority_affairs/app/modules/nirdList/controller/nirdlist_controller.dart';
import 'package:ministry_of_minority_affairs/app/modules/nirdList/data/repo/nirdlist_repo_impl.dart';
import 'package:ministry_of_minority_affairs/app/services/api_service.dart';
import 'package:ministry_of_minority_affairs/app/services/auth_service.dart';

class NirdlistBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<NirdlistController>(
      () => NirdlistController(
        NirdlistRepoImpl(Get.find<ApiService>()),
        Get.find<AuthService>(),
      ),
    );
  }
}

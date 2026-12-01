import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/bindings_interface.dart';
import 'package:get/get_instance/src/extension_instance.dart';
import 'package:ministry_of_minority_affairs/app/nird/controller/nird_question_controller.dart';
import 'package:ministry_of_minority_affairs/app/nird/data/repo/nird_question_repo_impl.dart';
import 'package:ministry_of_minority_affairs/app/services/api_service.dart';
import 'package:ministry_of_minority_affairs/app/services/auth_service.dart';

class NirdQuestionBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<NirdQuestionController>(
      () => NirdQuestionController(
        Get.find<AuthService>(),
        NirdQuestionRepoImpl(Get.find<ApiService>()),
      ),
    );
  }
}

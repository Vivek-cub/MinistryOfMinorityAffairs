import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/bindings_interface.dart';
import 'package:get/get_instance/src/extension_instance.dart';
import 'package:ministry_of_minority_affairs/app/modules/dmwo/question/controller/dmwo_question_controller.dart';
import 'package:ministry_of_minority_affairs/app/modules/dmwo/question/data/repo/dmwo_question_repo_impl.dart';
import 'package:ministry_of_minority_affairs/app/services/api_service.dart';
import 'package:ministry_of_minority_affairs/app/services/auth_service.dart';

class DMWOQuestionBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DMWOQuestionController>(
      () => DMWOQuestionController(
        Get.find<AuthService>(),
        DMWOQuestionRepoImpl(Get.find<ApiService>()),
      ),
    );
  }
}

import 'package:get/get.dart';
import 'package:ministry_of_minority_affairs/app/modules/dmwo/field/dmwofield_controller.dart';
import 'package:ministry_of_minority_affairs/app/modules/dmwo/field/dmwofield_repository.dart';
import 'package:ministry_of_minority_affairs/app/services/api_service.dart';

class DmwoFieldBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(
    () => DmwoFieldController(DmwoFieldRepository(Get.find<ApiService>())),
  );
}

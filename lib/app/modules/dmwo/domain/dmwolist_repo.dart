import 'package:ministry_of_minority_affairs/app/modules/dmwo/data/model/dmwolist_response_model.dart';

abstract class DMWOListRepo {
  Future<DMWOListResponseModel?> getDMWOList({required int page, required int limit});
}

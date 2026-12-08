import 'package:ministry_of_minority_affairs/app/modules/nirdList/data/model/nirdlist_response_model.dart';
import 'package:ministry_of_minority_affairs/app/modules/nirdList/data/model/nirdpr_summary_response_model.dart';

abstract class NirdlistRepo {
  Future<NirdListResponseModel?> getNirdList({
    required int page,
    required int limit,
  });
  Future<NirdprSummaryResponseModel?> getNirdSummary();
}

import 'package:ministry_of_minority_affairs/app/modules/projectList/data/model/project_response.dart';

abstract class CpoProjectListRepo {
  Future<ProjectResponse?> getCpoProjectList({
    required String status,
    required String paramName,
    required String sectorId,
    required String year,
    required String startDate,
    required String endDate,
  });
}

sealed class NetworkConstants {
  //static final String baseUrl = "http://49.249.23.234:80/";
  static final String baseUrl = "https://pmjvk.minorityaffairs.gov.in/";
  //http://49.249.23.234

  //static final String baseUrl = "https://msdp.minorityaffairs.gov.in/";
  static final String login = "api/v1/pms/login/login";
  static final String verifyOtp = "api/v1/pms/login/verifyOtp";
  static final String dashboard = "api/v1/pms/mobile/dashboard";
  //static final String projectList = "mobile-api/getProjectByStatus";
  static final String projectList = "api/v1/pms/mobile/getProjectByStatus";
  static final String uploadMilestoneFiles =
      "api/v1/pms/mobile/uploadMilestoneFiles";
  // static final String assignedProjectList =
  //     "api/v1/pms/mobile/getAllAssignedProjects";
  static final String getAllSector = "api/v1/pms/master/getAllSectors";
  static final String getAllFinancialYears =
      "api/v1/pms/master/getAllFinancialYears";
  static final String uploadProfileImage = "api/v1/pms/user/updateProfile";
  static final String updateLatLng = "api/v1/pms/mobile/updateLatLng";
  static final String pendingProjectList =
      "api/v1/pms/mobile/getProjectNotVisited";
  static final String stateDashboard = "api/v1/pms/mobile/stateDashboard";
  static final String stateOfficerList =
      "api/v1/pms/mobile/getStateProjectByStatus";

  static final String getOfficerDetails = "api/v1/pms/mobile/getOfficerDetails";
  static final String exportAssignedProjects =
      "api/v1/pms/mobile/exportAssignedProjects";
  static final String updateFunctionality =
      "api/v1/pms/mobile/updateFunctionality";
  //static final String getQuestionnaire = "api/v1/pms/tpqc/projects/";
  static final String getQuestionnaire = "api/v1/pms/tpqc/units/";
  static final String postQuestionnaire = "api/v1/pms/tpqc/units/";
  // static final String postQuestionnaire = "api/v1/pms/tpqc/projects/";
  //"api/v1/pms/tpqc/projects/9f1917104bb3434/submit";
  static final String createPin = "api/v1/pms/mobile/createPin";
  static final String verifyPin = "api/v1/pms/mobile/verifyPin";
  static final String nirdList = "api/v1/pms/nirdpr/units";
  static final String nirdQuestionDetails = "api/v1/pms/nirdpr/response";
  static final String nirdFilesUpload = "api/v1/pms/files/upload";
  static final String dwmoList = "api/v1/pms/project/units-list-by-role";
  static final String dwmoQuestion = "api/v1/pms/dmwo/response";
  static final String nirdUserSummary = "api/v1/pms/nirdpr/summary";
  static final String dwmoLatestQuestiojn =
      "api/v1/pms/dmwo/asset-verification/questions";
  static final String dwmoDraftSave =
      "api/v1/pms/dmwo/asset-verification/draft";
  static final String dwmoSubmit = "api/v1/pms/dmwo/asset-verification/submit";
}

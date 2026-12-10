import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ministry_of_minority_affairs/app/core/mixin/popup_mixin.dart';
import 'package:ministry_of_minority_affairs/app/core/mixin/snackbar_mixin.dart';
import 'package:ministry_of_minority_affairs/app/modules/dmwo/data/model/dmwolist_response_model.dart';
import 'package:ministry_of_minority_affairs/app/modules/dmwo/domain/dmwolist_repo.dart';
import 'package:ministry_of_minority_affairs/app/services/auth_service.dart';

class DMWOListController extends GetxController with SnackBarMixin, PopupMixin {
  final DMWOListRepo repo;
  final AuthService authService;

  DMWOListController(this.repo, this.authService);

  RxString statusFilter = "".obs;

  final searchQuery = ''.obs;

  // Loading state
  RxBool isLoading = true.obs;
  RxBool isDataLoaded = false.obs;

  RxString status = "".obs;
  RxBool geoStatus = false.obs;
  RxBool isShowingCalendar = false.obs;

  RxString paramName = "".obs;

  final RxList<DMWOProjectModel> projects = <DMWOProjectModel>[].obs;
  final RxList<DMWOProjectModel> allProjects = <DMWOProjectModel>[].obs;
  final RxInt totalProjectCount = 0.obs;

  int get notStartedProjectCount =>
      allProjects.where((project) {
        final status =
            project.dmwoAssetVerificationStatus?.trim().toUpperCase();
        return status == null ||
            status.isEmpty ||
            (status != 'DRAFT' && status != 'SUBMITTED');
      }).length;

  int get inProgressProjectCount =>
      allProjects
          .where(
            (project) =>
                project.dmwoAssetVerificationStatus?.trim().toUpperCase() ==
                'DRAFT',
          )
          .length;

  int get completedProjectCount =>
      allProjects
          .where(
            (project) =>
                project.dmwoAssetVerificationStatus?.trim().toUpperCase() ==
                'SUBMITTED',
          )
          .length;
  static const int pageSize = 10;
  final ScrollController listScrollController = ScrollController();
  final RxBool isLoadingMore = false.obs;
  int _page = 1;
  bool _hasMore = true;

  RxBool showFunctionalButton = false.obs;

  RxString userId = "".obs;
  final searchController = TextEditingController();

  @override
  void onClose() {
    searchController.dispose();
    listScrollController.dispose();
    super.onClose();
  }

  @override
  void onInit() {
    super.onInit();
    listScrollController.addListener(_onListScroll);
    loadProjects();
  }

  void _onListScroll() {
    // `position` is only valid when exactly one scrollable is attached.
    // GetX can keep a controller alive briefly while routes are changing.
    if (listScrollController.positions.length != 1) return;

    if (listScrollController.position.pixels >=
        listScrollController.position.maxScrollExtent - 200) {
      loadMoreProjects();
    }
  }

  Future<void> loadProjects() async {
    _page = 1;
    _hasMore = true;
    allProjects.clear();
    projects.clear();
    try {
      isLoading(true);
      isDataLoaded(false);

      final modelData = await repo.getDMWOList(page: _page, limit: pageSize);
      totalProjectCount.value = modelData?.data?.total ?? 0;
      if (modelData?.statusCode == "200") {
        final fetchedProjects = modelData?.data?.data ?? <DMWOProjectModel>[];
        allProjects.assignAll(fetchedProjects);
        _page = modelData?.data?.page ?? _page;
        final totalPages = modelData?.data?.totalPages;
        _hasMore =
            totalPages != null
                ? _page < totalPages
                : fetchedProjects.length >= pageSize;
        _filterProjects(searchQuery.value);
      }
      isDataLoaded(true);
    } catch (e) {
      throw Exception(e);
    } finally {
      isLoading(false);
    }
  }

  Future<void> loadMoreProjects() async {
    if (!_hasMore || isLoading.value || isLoadingMore.value) return;
    isLoadingMore(true);
    try {
      final nextPage = _page + 1;
      final modelData = await repo.getDMWOList(page: nextPage, limit: pageSize);
      if (modelData?.statusCode == '200') {
        totalProjectCount.value =
            modelData?.data?.total ?? totalProjectCount.value;
        final fetchedProjects = modelData?.data?.data ?? <DMWOProjectModel>[];
        allProjects.addAll(fetchedProjects);
        _page = modelData?.data?.page ?? nextPage;
        final totalPages = modelData?.data?.totalPages;
        _hasMore =
            totalPages != null
                ? _page < totalPages
                : fetchedProjects.length >= pageSize;
        _filterProjects(searchQuery.value);
      } else {
        _hasMore = false;
      }
    } finally {
      isLoadingMore(false);
    }
  }

  void onSearchChanged(String query) {
    searchQuery.value = query;
    _filterProjects(query);
  }

  void _filterProjects(String query) {
    final normalizedQuery = query.trim().toLowerCase();
    if (normalizedQuery.isEmpty) {
      projects.assignAll(allProjects);
      return;
    }

    projects.assignAll(
      allProjects.where((project) {
        final searchableValues = <String?>[
          project.titleOrProjectName,
          project.titleOrProjectName,
          project.id,
          project.unitCode,
          project.unitDistrict,
          project.unitBlock,
          project.unitState,
        ];
        return searchableValues.any(
          (value) => value?.toLowerCase().contains(normalizedQuery) ?? false,
        );
      }),
    );
  }
}

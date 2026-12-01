import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ministry_of_minority_affairs/app/core/mixin/popup_mixin.dart';
import 'package:ministry_of_minority_affairs/app/core/mixin/snackbar_mixin.dart';
import 'package:ministry_of_minority_affairs/app/modules/nirdList/data/model/nirdlist_response_model.dart';
import 'package:ministry_of_minority_affairs/app/modules/nirdList/domain/nirdlist_repo.dart';
import 'package:ministry_of_minority_affairs/app/services/auth_service.dart';

class NirdlistController extends GetxController with SnackBarMixin, PopupMixin {
  final NirdlistRepo repo;
  final AuthService authService;

  NirdlistController(this.repo, this.authService);

  RxString statusFilter = "".obs;

  final searchQuery = ''.obs;

  // Loading state
  RxBool isLoading = true.obs;
  RxBool isDataLoaded = false.obs;

  RxString status = "".obs;
  RxBool geoStatus = false.obs;
  RxBool isShowingCalendar = false.obs;

  RxString paramName = "".obs;

  final RxList<NirdData> projects = <NirdData>[].obs;
  final RxList<NirdData> allProjects = <NirdData>[].obs;
  static const int pageSize = 10;
  final ScrollController listScrollController = ScrollController();
  final RxBool isLoadingMore = false.obs;
  int _page = 1;
  bool _hasMore = true;

  RxBool showFunctionalButton = false.obs;

  RxString userId = "".obs;
  final searchController = TextEditingController();
  RxString username = "".obs;
  final RxString headerTitle = "Project List".obs;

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
    loadHeaderTitle();
    loadProjects();
  }

  Future<void> loadHeaderTitle() async {
    if (await authService.isNirdprOfficer()) {
      final userName = await authService.getUserName();
      if (userName != null && userName.trim().isNotEmpty) {
        headerTitle.value = userName.trim();
      }
    }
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

      final modelData = await repo.getNirdList(page: _page, limit: pageSize);
      if (modelData?.statusCode == "200") {
        username.value = modelData?.meta?.username ?? '';
        final fetchedProjects = modelData?.data ?? <NirdData>[];
        allProjects.assignAll(fetchedProjects);
        final pagination = modelData?.paginate;
        _page = pagination?.page ?? _page;
        _hasMore = pagination?.totalPages != null
            ? _page < pagination!.totalPages!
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
      final modelData = await repo.getNirdList(page: nextPage, limit: pageSize);
      if (modelData?.statusCode == '200') {
        final fetchedProjects = modelData?.data ?? <NirdData>[];
        allProjects.addAll(fetchedProjects);
        _page = modelData?.paginate?.page ?? nextPage;
        final totalPages = modelData?.paginate?.totalPages;
        _hasMore = totalPages != null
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
          project.project?.projectName,
          project.projectId,
          project.project?.projectCode,
          project.project?.projectUniqueId,
          project.district?.name,
          project.block?.name,
          project.project?.state?.name,
        ];
        return searchableValues.any(
          (value) => value?.toLowerCase().contains(normalizedQuery) ?? false,
        );
      }),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ministry_of_minority_affairs/app/core/mixin/popup_mixin.dart';
import 'package:ministry_of_minority_affairs/app/core/mixin/snackbar_mixin.dart';
import 'package:ministry_of_minority_affairs/app/modules/nirdList/data/model/nirdlist_response_model.dart';
import 'package:ministry_of_minority_affairs/app/modules/nirdList/data/model/nirdpr_summary_response_model.dart';
import 'package:ministry_of_minority_affairs/app/modules/nirdList/domain/nirdlist_repo.dart';

class NirdlistController extends GetxController with SnackBarMixin, PopupMixin {
  final NirdlistRepo repo;

  NirdlistController(this.repo);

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
  final RxString headerEmail = "".obs;
  final Rx<NirdprSummaryResponseModel?> summary =
      Rx<NirdprSummaryResponseModel?>(null);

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
    loadSummaryAndProjects();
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

  Future<void> loadSummaryAndProjects() async {
    try {
      summary.value = await repo.getNirdSummary();
      final userDetails = summary.value?.data?.userDetails;
      final name = userDetails?.name?.trim();
      final email = userDetails?.email?.trim();
      if (name != null && name.isNotEmpty) {
        headerTitle.value = name;
      }
      if (email != null && email.isNotEmpty) {
        headerEmail.value = email;
      }
    } catch (e) {
      debugPrint('Failed to load NIRD summary: $e');
    }
    await loadProjects();
  }

  int get totalCount => summary.value?.data?.allotted?.count ?? 0;
  int get submittedCount => summary.value?.data?.formsSubmitted?.count ?? 0;
  int get inDraftCount => summary.value?.data?.yetToSubmit?.inDraft ?? 0;
  int get notStartedCount => summary.value?.data?.yetToSubmit?.notStarted ?? 0;
  double get submittedProgress => totalCount == 0
      ? 0
      : (submittedCount / totalCount).clamp(0.0, 1.0);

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

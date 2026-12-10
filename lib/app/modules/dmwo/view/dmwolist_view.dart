import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:get/get_state_manager/src/simple/get_view.dart';
import 'package:ministry_of_minority_affairs/app/core/theme/theme_constants.dart';
import 'package:ministry_of_minority_affairs/app/core/widgets/search_bar_widget.dart';
import 'package:ministry_of_minority_affairs/app/core/widgets/title_text.dart';
import 'package:ministry_of_minority_affairs/app/core/widgets/work_progress_header.dart';
import 'package:ministry_of_minority_affairs/app/modules/dmwo/controller/dmwolist_controller.dart';
import 'package:ministry_of_minority_affairs/app/modules/dmwo/view/dmwo_project_card.dart';
import 'package:ministry_of_minority_affairs/app/routes/app_routes.dart';
import 'package:ministry_of_minority_affairs/app/utils/assets.dart';

class DMWOListView extends GetView<DMWOListController> {
  const DMWOListView({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: AppColors.background,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          top: false,
          bottom: true,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  WorkProgressHeader(
                    //title: controller.screenTitle,
                    title: "Project List",
                    subtitle: 'Track Progress of works in real-time',
                    avatarAssetPath: ImageAssets.emblemImage,
                    backIcon: Icons.arrow_back,
                    widget: Row(
                      children: [
                        Expanded(
                          child: Container(
                            // width: MediaQuery.of(context).size.width * 0.75,
                            margin: EdgeInsets.only(
                              top: AppDimensions.md,
                              left: AppDimensions.sm,
                              right: AppDimensions.sm,
                            ),

                            child: SearchBarWidget(
                              controller: controller.searchController,
                              hintText: 'Search',
                              onChanged: controller.onSearchChanged,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Projects List
                  Expanded(
                    child: Obx(() {
                      if (controller.isLoading.value ||
                          !controller.isDataLoaded.value) {
                        return const Center(child: CircularProgressIndicator());
                      } else {
                        return Column(
                          children: [
                            _totalProjectsCard(context),
                            Expanded(
                              child: RefreshIndicator(
                                onRefresh: () async {
                                  controller.searchController.clear();
                                  controller.searchQuery.value = '';
                                  await controller.loadProjects();
                                },
                                child:
                                    controller.projects.isNotEmpty
                                        ? Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: AppDimensions.sm,
                                            vertical: AppDimensions.md,
                                          ),
                                          child: ListView.separated(
                                            controller:
                                                controller.listScrollController,
                                            padding: EdgeInsets.zero,
                                            itemCount:
                                                controller.projects.length +
                                                (controller.isLoadingMore.value
                                                    ? 1
                                                    : 0),
                                            itemBuilder: (context, index) {
                                              if (index >=
                                                  controller.projects.length) {
                                                return const Padding(
                                                  padding: EdgeInsets.all(16),
                                                  child: Center(
                                                    child:
                                                        CircularProgressIndicator(),
                                                  ),
                                                );
                                              }
                                              return DMWOProjectCard(
                                                project:
                                                    controller.projects[index],
                                                onPressed: () {
                                                  final project =
                                                      controller
                                                          .projects[index];
                                                  final isSubmitted =
                                                      project
                                                          .dmwoAssetVerificationStatus
                                                          ?.trim()
                                                          .toUpperCase() ==
                                                      'SUBMITTED';
                                                  Get.toNamed(
                                                    AppRoutes
                                                        .dmwoFieldQuestionnaire,
                                                    arguments: {
                                                      'id': project.id,
                                                      'readOnly': isSubmitted,
                                                    },
                                                  );
                                                },
                                              );
                                            },
                                            separatorBuilder:
                                                (context, index) => SizedBox(
                                                  height: AppDimensions.sm,
                                                ),
                                          ),
                                        )
                                        : ListView(
                                          physics:
                                              const AlwaysScrollableScrollPhysics(),
                                          children: const [
                                            SizedBox(height: 120),
                                            Center(
                                              child: TitleText(
                                                text: 'No Project Found',
                                              ),
                                            ),
                                          ],
                                        ),
                              ),
                            ),
                          ],
                        );
                      }
                    }),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _totalProjectsCard(BuildContext context) => Container(
    margin: const EdgeInsets.fromLTRB(
      AppDimensions.sm,
      AppDimensions.sm,
      AppDimensions.sm,
      0,
    ),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [Color(0xFFF58220), Color(0xFFE45B10)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(20),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFFE45B10).withValues(alpha: 0.24),
          blurRadius: 14,
          offset: const Offset(0, 7),
        ),
      ],
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.apartment_rounded,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total Projects',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Assigned for field verification',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.88),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Obx(
                () => Text(
                  '${controller.totalProjectCount.value}',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _statusMetric('Not Started', controller.notStartedProjectCount),
              const SizedBox(width: 8),
              _statusMetric('In Progress', controller.inProgressProjectCount),
              const SizedBox(width: 8),
              _statusMetric('Completed', controller.completedProjectCount),
            ],
          ),
        ],
      ),
    ),
  );

  Widget _statusMetric(String label, int count) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.17),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          Text(
            '$count',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 3),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.94),
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

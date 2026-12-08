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
import 'package:ministry_of_minority_affairs/app/modules/nirdList/controller/nirdlist_controller.dart';
import 'package:ministry_of_minority_affairs/app/modules/nirdList/view/nird_project_card.dart';
import 'package:ministry_of_minority_affairs/app/routes/app_routes.dart';
import 'package:ministry_of_minority_affairs/app/utils/assets.dart';
import 'package:ministry_of_minority_affairs/app/utils/helpers.dart';

class NirdlistView extends GetView<NirdlistController> {
  const NirdlistView({super.key});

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
                  Obx(() => WorkProgressHeader(
                    title: controller.headerTitle.value,
                    subtitle: controller.headerEmail.value.isNotEmpty
                        ? controller.headerEmail.value
                        : 'Track Progress of works in real-time',
                    avatarAssetPath: ImageAssets.emblemImage,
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
                        IconButton(
                          tooltip: 'Logout',
                          onPressed: Helpers().onLogoutTap,
                          icon: const Icon(
                            Icons.logout,
                            color: AppColors.textWhite,
                          ),
                        ),
                      ],
                    ),
                  )),

                  Obx(() => _NirdSummaryCard(
                    total: controller.totalCount,
                    submitted: controller.submittedCount,
                    inDraft: controller.inDraftCount,
                    notStarted: controller.notStartedCount,
                    progress: controller.submittedProgress,
                  )),

                  // Projects List
                  Expanded(
                    child: Obx(() {
                      if (controller.isLoading.value ||
                          !controller.isDataLoaded.value) {
                        return const Center(child: CircularProgressIndicator());
                      } else {
                        return RefreshIndicator(
                          onRefresh: () async {
                            controller.searchController.clear();
                            controller.searchQuery.value = "";
                            await controller.loadSummaryAndProjects();
                          },
                          child:
                              controller.projects.isNotEmpty
                                  ? Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppDimensions.sm,
                                      vertical: AppDimensions.md,
                                    ),
                                    decoration: BoxDecoration(
                                      //color: AppColors.textWhite,
                                      borderRadius: BorderRadius.circular(
                                        AppDimensions.xs,
                                      ),
                                    ),
                                    child: ListView.separated(
                                      controller: controller.listScrollController,
                                      padding: EdgeInsets.zero,
                                      itemCount: controller.projects.length +
                                          (controller.isLoadingMore.value ? 1 : 0),
                                      itemBuilder: (context, index) {
                                        if (index >= controller.projects.length) {
                                          return const Padding(
                                            padding: EdgeInsets.all(16),
                                            child: Center(child: CircularProgressIndicator()),
                                          );
                                        }
                                        return NirdProjectCard(
                                          project: controller.projects[index],
                                          onPressed: () {
                                            Get.toNamed(
                                              AppRoutes.nirdQuestion,
                                              arguments: {
                                                "nirdData":
                                                    controller.projects[index],
                                                "id":
                                                    controller
                                                        .projects[index]
                                                        .nirdprResponseId,
                                                "username":
                                                    controller.username.value,
                                              },
                                            );
                                          },
                                        );
                                      },
                                      separatorBuilder: (context, index) {
                                        return SizedBox(
                                          height: AppDimensions.sm,
                                        );
                                      },
                                    ),
                                  )
                                  : Center(
                                    child: TitleText(text: "No Project Found"),
                                  ),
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
}

class _NirdSummaryCard extends StatelessWidget {
  const _NirdSummaryCard({
    required this.total,
    required this.submitted,
    required this.inDraft,
    required this.notStarted,
    required this.progress,
  });

  final int total;
  final int submitted;
  final int inDraft;
  final int notStarted;
  final double progress;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      elevation: 2,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            SizedBox(
              width: 72,
              height: 72,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 7,
                    backgroundColor: AppColors.background,
                    valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                  ),
                  Text('${(progress * 100).round()}%',
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('NIRDPR Forms',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 16,
                    runSpacing: 8,
                    children: [
                      _SummaryValue(label: 'Total', value: total),
                      _SummaryValue(label: 'Submitted', value: submitted),
                      _SummaryValue(label: 'In draft', value: inDraft),
                      _SummaryValue(label: 'Not started', value: notStarted),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryValue extends StatelessWidget {
  const _SummaryValue({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) => RichText(
    text: TextSpan(
      style: const TextStyle(color: AppColors.textPrimary, fontSize: 12),
      children: [
        TextSpan(text: '$value ', style: const TextStyle(fontWeight: FontWeight.bold)),
        TextSpan(text: label),
      ],
    ),
  );
}

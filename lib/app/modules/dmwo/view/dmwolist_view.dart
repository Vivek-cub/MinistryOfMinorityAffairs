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
import 'package:ministry_of_minority_affairs/app/modules/dmwo/question/view/dmwo_question.dart';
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
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        } else {
                          return RefreshIndicator(
                            onRefresh: () async {
                              controller.searchController.clear();
                              controller.searchQuery.value = "";
                              controller.loadProjects();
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
                                          return DMWOProjectCard(
                                            project: controller.projects[index],
                                            onPressed: () {
                                              Get.to(
                                                () => const DMWOQuestion(),
                                                arguments: {
                                                  "id":
                                                      controller
                                                          .projects[index]
                                                          .id,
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
                                      child: TitleText(
                                        text: "No Project Found",
                                      ),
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

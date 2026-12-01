import 'package:flutter/material.dart';
import 'package:ministry_of_minority_affairs/app/core/theme/theme_constants.dart';
import 'package:ministry_of_minority_affairs/app/nird/controller/nird_question_controller.dart';

class NirdProjectHeader extends StatelessWidget {
  const NirdProjectHeader({super.key, required this.controller});

  final NirdQuestionController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 14, 16, 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.newPrimary, AppColors.newPrimaryLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.newPrimary.withValues(alpha: .16),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.verified_outlined,
                color: Colors.white70,
                size: 16,
              ),
              const SizedBox(width: 6),
              const Expanded(
                child: Text(
                  'PMJVK  •  FIELD VERIFICATION',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: .7,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .16),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${controller.currentStep + 1}/3',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            controller.text('nameOfProjectOrAsset').text.isNotEmpty
                ? controller.text('nameOfProjectOrAsset').text
                : 'Project / Asset Name',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              height: 1.25,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            runSpacing: 5,
            children: [
              _HeaderMeta(
                icon: Icons.location_on_outlined,
                text:
                    controller.text('locationDiffersValue').text.isNotEmpty
                        ? controller.text('locationDiffersValue').text
                        : 'Location not provided',
              ),
              _HeaderMeta(
                icon: Icons.apartment_outlined,
                text:
                    controller.projectDetails?.typeOfProjectOrAsset ??
                    'Project asset',
              ),
              _HeaderMeta(
                icon: Icons.badge_outlined,
                text: controller.projectDetails?.pmjvkProjectOrAssetId ?? '',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeaderMeta extends StatelessWidget {
  const _HeaderMeta({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: Colors.white70),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white70, fontSize: 10),
          ),
        ),
      ],
    );
  }
}

class NirdStepIndicator extends StatelessWidget {
  const NirdStepIndicator({super.key, required this.currentStep});

  final int currentStep;

  static const labels = ['Asset Details', 'Tool 1', 'Tool 2'];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Row(
        children: List.generate(3, (index) {
          final active = index == currentStep;
          final completed = index < currentStep;
          return Expanded(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      Container(
                        height: 31,
                        width: 31,
                        decoration: BoxDecoration(
                          color:
                              active || completed
                                  ? AppColors.newPrimary
                                  : const Color(0xFFE2E8EF),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          completed ? Icons.check : _stepIcon(index),
                          size: 16,
                          color:
                              active || completed
                                  ? Colors.white
                                  : Colors.black45,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        labels[index],
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight:
                              active ? FontWeight.w700 : FontWeight.w500,
                          color: active ? AppColors.newPrimary : Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
                if (index != 2)
                  Container(
                    height: 2,
                    width: 18,
                    margin: const EdgeInsets.only(bottom: 18),
                    color:
                        index < currentStep
                            ? AppColors.newPrimary
                            : const Color(0xFFDCE3EA),
                  ),
              ],
            ),
          );
        }),
      ),
    );
  }

  IconData _stepIcon(int index) {
    switch (index) {
      case 0:
        return Icons.description_outlined;
      case 1:
        return Icons.fact_check_outlined;
      default:
        return Icons.analytics_outlined;
    }
  }
}

class NirdBottomNavigation extends StatelessWidget {
  const NirdBottomNavigation({
    super.key,
    required this.currentStep,
    required this.onPrevious,
    required this.onNext,
    required this.onSubmit,
    this.isLoading = false,
  });

  final int currentStep;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onSubmit;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: .06),
              blurRadius: 12,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: Row(
          children: [
            if (currentStep > 0)
              Expanded(
                child: OutlinedButton(
                  onPressed: onPrevious,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.newPrimary,
                    side: const BorderSide(color: AppColors.newPrimary),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(11),
                    ),
                  ),
                  child: const Text('Previous'),
                ),
              )
            else
              const Spacer(),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: ElevatedButton(
                onPressed:
                    isLoading ? null : (currentStep == 2 ? onSubmit : onNext),
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      currentStep == 2
                          ? AppColors.newSecondary
                          : AppColors.newPrimary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(11),
                  ),
                ),
                child:
                    isLoading
                        ? const SizedBox(
                          height: 17,
                          width: 17,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                        : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(currentStep == 2 ? 'Submit' : 'Next'),
                            const SizedBox(width: 7),
                            Icon(
                              currentStep == 2
                                  ? Icons.check_circle_outline
                                  : Icons.arrow_forward,
                              size: 17,
                            ),
                          ],
                        ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

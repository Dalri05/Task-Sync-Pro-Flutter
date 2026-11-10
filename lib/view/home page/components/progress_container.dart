import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../model/task_status.dart';
import '../../../res/app_color.dart';
import '../../../utils/utils.dart';
import '../../../view model/controller/home_controller.dart';

class ProgressContainer extends StatelessWidget {
  final int index;
  ProgressContainer({super.key, required this.index});
  final controller = Get.put(HomeController());

  @override
  Widget build(BuildContext context) {
    final TaskStatus status = TaskStatus.from(controller.list[index]);
    final days = int.parse(Utils.getDaysDiffirece(controller.list[index].date));
    final overdue = days < 0;
    return Container(
      height: 200,
      width: 180,
      margin: const EdgeInsets.only(left: 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.35),
              blurRadius: 12,
              offset: const Offset(0, 6)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            Positioned.fill(
                child: Image.asset(controller.list[index].image,
                    fit: BoxFit.cover)),
            // Escurece a base para o texto ficar legível sobre qualquer fundo.
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.05),
                      Colors.black.withValues(alpha: 0.55),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.calendar_today_rounded,
                              color: Colors.white70, size: 12),
                          const SizedBox(width: 5),
                          Text(
                            controller.list[index].date,
                            style: const TextStyle(
                                color: Colors.white70,
                                fontWeight: FontWeight.w600,
                                fontSize: 12),
                          ),
                        ],
                      ),
                      // Icon(Icons.more_vert_rounded,color: Colors.white,size: 20,)
                      SizedBox(
                        height: 15,
                        width: 20,
                        child: PopupMenuButton(
                          padding: EdgeInsets.zero,
                          color: primaryColor,
                          position: PopupMenuPosition.under,
                          onSelected: (value) {
                            controller.popupMenuSelected(value, index, context);
                          },
                          icon: const Icon(
                            Icons.more_vert_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                          itemBuilder: (context) {
                            return [
                              PopupMenuItem(
                                  value: 1,
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.swap_horiz_rounded,
                                        color: Colors.pinkAccent,
                                      ),
                                      Text(
                                        " ${'home_update_status'.tr}",
                                        style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold),
                                      )
                                    ],
                                  )),
                              PopupMenuItem(
                                  value: 2,
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.delete_outline,
                                        color: Colors.pinkAccent,
                                      ),
                                      Text(
                                        " ${'home_delete'.tr}",
                                        style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold),
                                      )
                                    ],
                                  ))
                            ];
                          },
                        ),
                      )
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    controller.list[index].title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        height: 1.15,
                        fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    controller.list[index].category,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                        fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.black38,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: status.color),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          height: 8,
                          width: 8,
                          decoration: BoxDecoration(
                              shape: BoxShape.circle, color: status.color),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          status.labelKey.tr,
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Container(
                    width: double.infinity,
                    height: 30,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                        color: overdue
                            ? Colors.redAccent.withValues(alpha: 0.9)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(20)),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                              overdue
                                  ? Icons.warning_amber_rounded
                                  : Icons.schedule_rounded,
                              size: 15,
                              color: overdue ? Colors.white : Colors.black87),
                          const SizedBox(width: 5),
                          Text(
                            (overdue ? 'home_days_overdue' : 'home_days_left')
                                .trParams({'days': days.abs().toString()}),
                            style: TextStyle(
                                color: overdue ? Colors.white : Colors.black87,
                                fontWeight: FontWeight.bold,
                                fontSize: 12),
                          ),
                        ],
                      ),
                    ),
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

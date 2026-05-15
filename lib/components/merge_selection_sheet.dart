import 'package:flutter/material.dart';
import 'package:trade_activity/model/get_all_activity_response_model.dart';

class MergeSelectionSheet extends StatefulWidget {
  final DataGetList currentActivity;
  final List<Map<String, dynamic>> initialSelected;
  final Function(List<num>) onMerge;

  const MergeSelectionSheet({
    super.key,
    required this.currentActivity,
    required this.initialSelected,
    required this.onMerge,
  });

  @override
  State<MergeSelectionSheet> createState() => _MergeSelectionSheetState();
}

class _MergeSelectionSheetState extends State<MergeSelectionSheet> {
  late List<Map<String, dynamic>> selectedActivities;

  @override
  void initState() {
    super.initState();
    selectedActivities = List.from(widget.initialSelected);
  }

  @override
  Widget build(BuildContext context) {
    final mergableActivities =
        myActivities.dataList
            ?.where((e) => e.activityId != widget.currentActivity.activityId)
            .toList() ??
        [];

    final kTheme = Theme.of(context);
    final isAllSelected =
        selectedActivities.length == mergableActivities.length &&
        mergableActivities.isNotEmpty;

    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      decoration: BoxDecoration(
        color: kTheme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: kTheme.colorScheme.outlineVariant,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 16, 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Merge Activities",
                      style: kTheme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      "Select activities to combine",
                      style: kTheme.textTheme.bodySmall?.copyWith(
                        color: kTheme.colorScheme.onSurface.withOpacity(0.5),
                      ),
                    ),
                  ],
                ),
                TextButton.icon(
                  onPressed: () {
                    setState(() {
                      if (isAllSelected) {
                        selectedActivities.clear();
                      } else {
                        selectedActivities =
                            mergableActivities
                                .map(
                                  (e) => {
                                    "id": e.activityId,
                                    "name":
                                        "Activity #${e.activityId} - ${e.activityDetails?.activityType ?? 'N/A'}",
                                  },
                                )
                                .toList();
                      }
                    });
                  },
                  icon: Icon(
                    isAllSelected ? Icons.check_circle : Icons.circle_outlined,
                    size: 20,
                  ),
                  label: Text(isAllSelected ? "Deselect All" : "Select All"),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: mergableActivities.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final activity = mergableActivities[index];
                final isSelected = selectedActivities.any(
                  (e) => e['id'] == activity.activityId,
                );
                final type = activity.activityDetails?.activityType ?? "N/A";
                final isItem = type.toLowerCase() == "item";

                return InkWell(
                  onTap: () {
                    setState(() {
                      if (isSelected) {
                        selectedActivities.removeWhere(
                          (e) => e['id'] == activity.activityId,
                        );
                      } else {
                        selectedActivities.add({
                          "id": activity.activityId,
                          "name": "Activity #${activity.activityId} - $type",
                        });
                      }
                    });
                  },
                  borderRadius: BorderRadius.circular(16),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color:
                          isSelected
                              ? kTheme.colorScheme.primaryContainer.withOpacity(
                                0.3,
                              )
                              : kTheme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color:
                            isSelected
                                ? kTheme.colorScheme.primary
                                : kTheme.colorScheme.outlineVariant,
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color:
                                isItem
                                    ? Colors.orange.withOpacity(0.1)
                                    : Colors.blue.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isItem
                                ? Icons.inventory_2_outlined
                                : Icons.miscellaneous_services_outlined,
                            color: isItem ? Colors.orange : Colors.blue,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Activity #${activity.activityId}",
                                style: kTheme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "$type • ${activity.selectedZones?.first.zoneName ?? 'N/A'}",
                                style: kTheme.textTheme.bodySmall?.copyWith(
                                  color: kTheme.colorScheme.onSurface
                                      .withOpacity(0.6),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Checkbox(
                          value: isSelected,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                          onChanged: (val) {
                            setState(() {
                              if (isSelected) {
                                selectedActivities.removeWhere(
                                  (e) => e['id'] == activity.activityId,
                                );
                              } else {
                                selectedActivities.add({
                                  "id": activity.activityId,
                                  "name":
                                      "Activity #${activity.activityId} - $type",
                                });
                              }
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
            decoration: BoxDecoration(
              color: kTheme.colorScheme.surface,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    "${selectedActivities.length} activities selected",
                    style: kTheme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                ElevatedButton(
                  onPressed:
                      selectedActivities.isEmpty
                          ? null
                          : () {
                            final ids =
                                selectedActivities
                                    .map((e) => e['id'] as num)
                                    .toList();
                            widget.onMerge(ids);
                            Navigator.pop(context);
                          },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kTheme.colorScheme.primary,
                    foregroundColor: kTheme.colorScheme.onPrimary,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 16,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    "Confirm Merge",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

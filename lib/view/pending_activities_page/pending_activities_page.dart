import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:trade_activity/model/get_all_activity_response_model.dart';
import 'package:trade_activity/utils/widget_extensions.dart';
import '../../components/my_activities_filter.dart';

class PendingActivitiesPage extends StatefulWidget {
  const PendingActivitiesPage({super.key, required this.activityListModel});

  final GetAllActivityResponseModel activityListModel;

  @override
  State<PendingActivitiesPage> createState() => _PendingActivitiesPageState();
}

class _PendingActivitiesPageState extends State<PendingActivitiesPage> {
  Color get serviceTypeColor => Theme.of(context).primaryColor;
  Color get itemTypeColor => Colors.accents[2];

  String selectedStatus = "Pending";
  List<Map<String, dynamic>> chipList = [
    {'label': 'Pending', 'icon': Icons.hourglass_empty},
    {'label': 'Approved', 'icon': Icons.check_circle},
    {'label': 'Rejected', 'icon': Icons.cancel},
  ];

  late List<DataGetList> allActivities;
  Map<DataGetList, String> activityStatusMap = {};

  @override
  void initState() {
    super.initState();
    allActivities = List.from(widget.activityListModel.dataList ?? []);
    // Initialize all as Pending for dummy data
    for (var activity in allActivities) {
      activityStatusMap[activity] = "Pending";
    }
  }

  List<DataGetList> get filteredList {
    return allActivities
        .where((activity) => activityStatusMap[activity] == selectedStatus)
        .toList();
  }

  void _approveActivity(DataGetList activity) {
    setState(() {
      activityStatusMap[activity] = "Approved";
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Activity Approved')),
    );
  }

  void _rejectActivity(DataGetList activity) {
    setState(() {
      activityStatusMap[activity] = "Rejected";
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Activity Rejected')),
    );
  }

  void _mergeActivity(DataGetList activity) {
    List<DataGetList> mergeableActivities = [];
    final pendingActivities = allActivities.where((a) => activityStatusMap[a] == "Pending").toList();
    
    for (var other in pendingActivities) {
      if (other == activity) continue;
      if (activity.itemList?.length == other.itemList?.length) {
        bool allQuantitiesMatch = true;
        for (int j = 0; j < (activity.itemList?.length ?? 0); j++) {
          if (activity.itemList![j].quantity != other.itemList![j].quantity) {
            allQuantitiesMatch = false;
            break;
          }
        }
        if (allQuantitiesMatch) {
          mergeableActivities.add(other);
        }
      }
    }

    if (mergeableActivities.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No mergeable activities found based on item quantities.')),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Merge Activities'),
          content: Text(
            'Found ${mergeableActivities.length} activity(s) with matching required quantities in different zones.\n\nMerge them together?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(context);
                setState(() {
                  for (var mergeable in mergeableActivities) {
                    allActivities.remove(mergeable);
                    activityStatusMap.remove(mergeable);
                  }
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Activities merged successfully! vendor will send items together.')),
                );
              },
              child: const Text('Merge'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final listToShow = filteredList;

    return Scaffold(
      appBar: AppBar(title: const Text("Pending Approvals")),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10.0),
        child: Column(
          spacing: 10,
          children: [
            Row(
              children: [
                Expanded(
                  child: Stack(
                    children: [
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: List.generate(chipList.length, (index) {
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: getChipWidget(
                                context,
                                chipList[index]["label"],
                                chipList[index]["icon"],
                              ),
                            );
                          }),
                        ),
                      ),
                      Positioned(
                        right: 0,
                        top: 0,
                        bottom: 0,
                        child: IgnorePointer(
                          child: Container(
                            width: 60,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                                colors: [
                                  Theme.of(context).scaffoldBackgroundColor.withOpacity(0.0),
                                  Theme.of(context).scaffoldBackgroundColor.withOpacity(0.7),
                                  Theme.of(context).scaffoldBackgroundColor,
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton.icon(
                  onPressed: () {
                    MyActivitiesFilter().showAsModalBottomSheetTypeSelect(context);
                  },
                  icon: const Icon(Icons.tune),
                  label: const Text("Filters"),
                ),
              ],
            ),
            Expanded(
              child: listToShow.isEmpty
                  ? const Center(child: Text("No activities found in this status."))
                  : AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      transitionBuilder: (Widget child, Animation<double> animation) {
                        return FadeTransition(opacity: animation, child: child);
                      },
                      child: ListView.separated(
                        key: ValueKey<String>(selectedStatus),
                        itemCount: listToShow.length,
                        separatorBuilder: (context, index) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final activityDet = listToShow[index];
                          
                          // Determine color based on status
                          Color cardColor;
                          if (selectedStatus == "Pending") {
                            cardColor = Colors.orange;
                          } else if (selectedStatus == "Approved") {
                            cardColor = Colors.green;
                          } else if (selectedStatus == "Rejected") {
                            cardColor = Colors.red.shade400;
                          } else {
                            cardColor = (activityDet.activityDetails?.activityType ?? "") == "Item" ? itemTypeColor : serviceTypeColor;
                          }
                              
                          return PendingActivityCard(
                            activityDet: activityDet,
                            color: cardColor,
                            status: selectedStatus,
                            onApprove: () => _approveActivity(activityDet),
                            onReject: () => _rejectActivity(activityDet),
                            onMerge: () => _mergeActivity(activityDet),
                          );
                        },
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  ActionChip getChipWidget(BuildContext context, String text, IconData icon) {
    final kTheme = Theme.of(context);
    final isTextSame = text == selectedStatus;
    
    // Status colors
    Color baseColor = kTheme.colorScheme.primary;
    if (text == "Approved") baseColor = Colors.green;
    if (text == "Rejected") baseColor = Colors.red;
    if (text == "Pending") baseColor = Colors.orange;

    final inactiveColor = kTheme.colorScheme.inverseSurface;
    final activeColor = baseColor;

    return ActionChip(
      visualDensity: const VisualDensity(horizontal: -4, vertical: -4),
      padding: const EdgeInsets.symmetric(horizontal: 6),
      labelPadding: const EdgeInsets.symmetric(horizontal: 4),
      avatar: Icon(icon, color: isTextSame ? activeColor : inactiveColor, size: 15),
      label: Text(
        text,
        style: kTheme.textTheme.labelSmall?.copyWith(
          fontWeight: isTextSame ? FontWeight.w900 : FontWeight.w500,
          color: isTextSame ? activeColor : inactiveColor,
        ),
      ),
      elevation: 3,
      onPressed: () {
        setState(() {
          selectedStatus = text;
        });
      },
      backgroundColor: isTextSame ? activeColor.withAlpha(30) : kTheme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isTextSame ? activeColor : inactiveColor.withAlpha(100),
          width: isTextSame ? 2 : 1,
        ),
      ),
    );
  }
}

class PendingActivityCard extends StatelessWidget {
  final DataGetList activityDet;
  final Color color;
  final String status;
  final VoidCallback onApprove;
  final VoidCallback onReject;
  final VoidCallback onMerge;

  const PendingActivityCard({
    super.key,
    required this.activityDet,
    required this.color,
    required this.status,
    required this.onApprove,
    required this.onReject,
    required this.onMerge,
  });

  @override
  Widget build(BuildContext context) {
    final kTheme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            color.withOpacity(0.2),
            color.withOpacity(0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 5,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Icon(Icons.location_on_rounded, size: 20, color: color),
              Text(
                "${activityDet.selectedZones?.first.zoneName ?? ""}",
                style: kTheme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w900),
              ),
              Text(" | ${activityDet.selectedZones?.first.states?.map((e) => e.stateName).join(", ") ?? ""} | ", style: kTheme.textTheme.labelSmall),
              Text(activityDet.activityDetails?.cityId?.toString() ?? "", style: kTheme.textTheme.labelSmall),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Expanded(
                child: getChild(context, "Activity Type : ", activityDet.activityDetails?.activityType ?? ""),
              ),
              Expanded(
                child: getChild(context, "Budget : ", activityDet.activityDetails?.budget?.toString() ?? ""),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Expanded(
                child: getChild(context, "Items required: ", "${activityDet.itemList?.length ?? 0}"),
              ),
            ],
          ),
          const SizedBox(height: 8),

          if (status == "Pending") ...[
            const Divider(height: 10, thickness: 0.5),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: onReject,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                      minimumSize: const Size(0, 30),
                    ),
                    child: const Text('Reject', style: TextStyle(fontSize: 12)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: onMerge,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.blue,
                      side: const BorderSide(color: Colors.blue),
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                      minimumSize: const Size(0, 30),
                    ),
                    child: const Text('Merge', style: TextStyle(fontSize: 12)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton(
                    onPressed: onApprove,
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.green,
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                      minimumSize: const Size(0, 30),
                    ),
                    child: const Text('Approve', style: TextStyle(fontSize: 12)),
                  ),
                ),
              ],
            )
          ]
        ],
      ),
    );
  }

  Row getChild(BuildContext context, String title, String value) {
    final kTheme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          style: kTheme.textTheme.labelSmall?.copyWith(
            color: kTheme.colorScheme.inverseSurface.withAlpha(150),
          ),
          maxLines: 2,
        ),
        Expanded(child: Text("$value ", style: kTheme.textTheme.labelSmall)),
      ],
    );
  }
}

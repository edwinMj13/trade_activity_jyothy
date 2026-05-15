import 'dart:math';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:trade_activity/model/get_all_activity_response_model.dart';
import 'package:trade_activity/utils/app_utils.dart';
import 'package:trade_activity/utils/widget_extensions.dart';
import 'package:trade_activity/viewModel/pending_activities_viewmodel.dart';
import 'package:trade_activity/components/merge_selection_sheet.dart';
import '../../components/my_activities_filter.dart';
import '../../utils/routes/app_routes.dart';
import '../../viewModel/home_viewmodel.dart';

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
  List<Map<String, dynamic>> chipList = [];

  late List<DataGetList> allActivities;
  Map<DataGetList, String> activityStatusMap = {};

  bool isSelectionMode = false;
  bool isSearchMode = false;
  List<num> selectedActivityIds = [];
  String searchText = "";
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    allActivities = List.from(widget.activityListModel.dataList ?? []);
    for (var activity in allActivities) {
      activityStatusMap[activity] = activity.status ?? "Pending";
    }
    _updateChipList();
  }

  void _updateChipList() {
    Set<String> availableStatuses = {
      'Pending',
      'Approved',
      'Rejected',
      ...activityStatusMap.values,
    };

    List<Map<String, dynamic>> newChipList = [];
    for (String status in availableStatuses) {
      IconData icon = Icons.label_outline;
      if (status == 'Pending')
        icon = Icons.hourglass_empty;
      else if (status == 'Approved')
        icon = Icons.check_circle;
      else if (status == 'Rejected')
        icon = Icons.cancel;

      int count = activityStatusMap.values.where((s) => s == status).length;
      newChipList.add({
        'status': status,
        'label': '$status ($count)',
        'icon': icon,
      });
    }

    newChipList.sort((a, b) {
      List<String> order = ['Pending', 'Approved', 'Rejected'];
      int indexA = order.indexOf(a['status']);
      int indexB = order.indexOf(b['status']);
      if (indexA == -1) indexA = 999;
      if (indexB == -1) indexB = 999;
      return indexA.compareTo(indexB);
    });

    chipList = newChipList;
    if (!availableStatuses.contains(selectedStatus) &&
        availableStatuses.isNotEmpty) {
      selectedStatus = chipList.first['status'];
    }
  }

  List<DataGetList> get filteredList {
    return allActivities.where((activity) {
      final matchesStatus = activityStatusMap[activity] == selectedStatus;
      if (searchText.isEmpty) return matchesStatus;

      final activityId = activity.activityId?.toString() ?? "";
      final zoneName =
          activity.selectedZones?.first.zoneName?.toLowerCase() ?? "";
      final type = activity.activityDetails?.activityType?.toLowerCase() ?? "";

      final matchesSearch =
          activityId.contains(searchText.toLowerCase()) ||
          zoneName.contains(searchText.toLowerCase()) ||
          type.contains(searchText.toLowerCase());

      return matchesStatus && matchesSearch;
    }).toList();
  }

  void _approveActivity(DataGetList activity) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CupertinoActivityIndicator()),
    );

    context.read<PendingActivitiesViewModel>().approveActivity(
      activityId: activity.activityId?.toInt() ?? 0,
      remarks: "Approved by consolidator",
      onSuccess: () {
        Navigator.pop(context); // Dismiss loading
        setState(() {
          activityStatusMap[activity] = "Approved";
          _updateChipList();
        });
        AppUtils.showSnackbar('Activity Approved', context);
      },
      onError: (error) {
        Navigator.pop(context); // Dismiss loading
        AppUtils.showSnackbar('Failed to approve: $error', context);
      },
    );
  }

  void _rejectActivity(DataGetList activity) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CupertinoActivityIndicator()),
    );
    context.read<PendingActivitiesViewModel>().rejectActivity(
      activityId: activity.activityId?.toInt() ?? 0,
      remarks: "Rejected by consolidator",
      onSuccess: () {
        Navigator.pop(context); // Dismiss loading
        setState(() {
          activityStatusMap[activity] = "Rejected";
          _updateChipList();
        });
        AppUtils.showSnackbar('Activity Rejected', context);
      },
      onError: (error) {
        Navigator.pop(context); // Dismiss loading
        AppUtils.showSnackbar('Failed to reject: $error', context);
      },
    );
  }

  void _mergeActivity(DataGetList activity, [List<num>? selectedIds]) {
    final kTheme = Theme.of(context);

    if (selectedIds == null || selectedIds.isEmpty) {
      AppUtils.showSnackbar('No activities selected for merging.', context);
      return;
    }

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          backgroundColor: kTheme.colorScheme.surface,
          surfaceTintColor: kTheme.colorScheme.surface,
          title: Row(
            children: [
              Icon(Icons.merge_type, color: kTheme.primaryColor),
              const SizedBox(width: 10),
              Text(
                'Confirm Merge',
                style: kTheme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: kTheme.colorScheme.onSurface,
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Are you sure you want to merge?',
                style: kTheme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: kTheme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: kTheme.colorScheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: kTheme.colorScheme.primary.withOpacity(0.2),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Selected Activity IDs:',
                      style: kTheme.textTheme.labelMedium?.copyWith(
                        color: kTheme.colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      selectedIds.join(", "),
                      style: kTheme.textTheme.bodyMedium?.copyWith(
                        color: kTheme.colorScheme.primary,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.1,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              RichText(
                text: TextSpan(
                  style: kTheme.textTheme.bodyMedium?.copyWith(
                    color: kTheme.colorScheme.onSurfaceVariant,
                  ),
                  children: [
                    const TextSpan(text: 'These will be merged into '),
                    TextSpan(
                      text: 'Activity #${activity.activityId}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const TextSpan(text: '.'),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    size: 16,
                    color: kTheme.colorScheme.error,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'This action cannot be undone.',
                      style: kTheme.textTheme.labelSmall?.copyWith(
                        color: kTheme.colorScheme.error,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          actionsPadding: const EdgeInsets.only(
            right: 16,
            bottom: 16,
            left: 16,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              style: TextButton.styleFrom(
                foregroundColor: kTheme.colorScheme.secondary,
              ),
              child: const Text('Cancel'),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);

                // Generate Random Merge ID
                final mergeId =
                    "MRG-${Random().nextInt(999999).toString().padLeft(6, '0')}";

                // Identify the actual objects for the summary page before removing them
                final mergedActivityObjects = allActivities
                    .where((a) => selectedIds.contains(a.activityId))
                    .toList();

                setState(() {
                  for (var id in selectedIds) {
                    allActivities.removeWhere((a) => a.activityId == id);
                    activityStatusMap.removeWhere(
                      (key, value) => key.activityId == id,
                    );
                  }
                  _updateChipList();
                });

                // Navigate to Merged Details Screen
                context.push(
                  AppRoutes.mergedActivityRoute,
                  extra: {
                    'mergeId': mergeId,
                    'targetActivity': activity,
                    'mergedActivities': mergedActivityObjects,
                  },
                );

                AppUtils.showSnackbar(
                  'Activities merged successfully!',
                  context,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: kTheme.primaryColor,
                foregroundColor: kTheme.colorScheme.onPrimary,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
              ),
              child: Text(
                'Confirm Merge',
                style: kTheme.textTheme.titleMedium?.copyWith(color: kTheme.colorScheme.surface),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final listToShow = filteredList;
    final kTheme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: isSearchMode
            ? TextField(
                controller: _searchController,
                autofocus: true,
                style: TextStyle(
                  color: kTheme.colorScheme.onPrimary,
                  fontSize: 16,
                ),
                onChanged: (val) {
                  setState(() {
                    searchText = val;
                  });
                },
                decoration: InputDecoration(
                  hintText: "Search ID, Zone, or Type...",
                  hintStyle: TextStyle(
                    color: kTheme.colorScheme.onPrimary.withOpacity(0.7),
                  ),
                  border: InputBorder.none,
                ),
              )
            : Text(isSelectionMode ? "Select Activities" : "Pending Approval"),
        actions: [
          if (isSearchMode)
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: () {
                setState(() {
                  isSearchMode = false;
                  searchText = "";
                  _searchController.clear();
                });
              },
            )
          else ...[
            IconButton(
              icon: const Icon(Icons.search),
              onPressed: () {
                setState(() {
                  isSearchMode = true;
                });
              },
            ),
            if (!isSelectionMode)
              IconButton(
                icon: const Icon(Icons.merge_type),
                onPressed: () {
                  setState(() {
                    isSelectionMode = true;
                    selectedActivityIds.clear();
                  });
                },
                tooltip: "Enter Merge Mode",
              ),
            if (isSelectionMode)
              TextButton(
                onPressed: () {
                  setState(() {
                    isSelectionMode = false;
                    selectedActivityIds.clear();
                  });
                },
                child: const Text(
                  "Cancel",
                  style: TextStyle(color: Colors.red),
                ),
              ),
          ],
        ],
      ),
      floatingActionButton: (isSelectionMode && selectedActivityIds.isNotEmpty)
          ? FloatingActionButton.extended(
              onPressed: () {
                if (selectedActivityIds.length > 1) {
                  final firstActivity = allActivities.firstWhere(
                    (a) => a.activityId == selectedActivityIds.first,
                  );
                  _mergeActivity(
                    firstActivity,
                    selectedActivityIds.skip(1).toList(),
                  );
                  setState(() {
                    isSelectionMode = false;
                    selectedActivityIds.clear();
                  });
                } else {
                  AppUtils.showSnackbar(
                    "Select at least 2 activities to merge",
                    context,
                  );
                }
              },
              label: Text("Merge (${selectedActivityIds.length})",style: kTheme.textTheme.titleMedium?.copyWith(color: kTheme.colorScheme.surface),),
              icon: Icon(Icons.merge_type,color: kTheme.colorScheme.surface,),
              backgroundColor: Colors.blue,
            )
          : null,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(
                children: [
                  ...chipList.map((chip) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: getChipWidget(
                        context,
                        chip['status'],
                        chip['label'],
                        chip['icon'],
                      ),
                    );
                  }),
                  TextButton.icon(
                    onPressed: () {
                      MyActivitiesFilter().showAsModalBottomSheetTypeSelect(
                        context,
                      );
                    },
                    icon: const Icon(Icons.tune),
                    label: const Text("Filters"),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: listToShow.isEmpty
                  ? const Center(child: Text("No activities found."))
                  : LayoutBuilder(
                      builder: (context, constraints) {
                        bool isDesktop = constraints.maxWidth > 800;
                        return AnimatedSwitcher(
                          duration: const Duration(milliseconds: 300),
                          child: RefreshIndicator.adaptive(
                            onRefresh: () async {
                              final homeVM = context.read<HomeViewModel>();
                              await homeVM.callAddActData();
                              if (homeVM.activityResponse.data != null) {
                                final freshData = List<DataGetList>.from(
                                  homeVM.activityResponse.data!.dataList ?? [],
                                );
                                setState(() {
                                  for (var activity in freshData) {
                                    bool exists = allActivities.any(
                                      (element) =>
                                          element.activityId ==
                                          activity.activityId,
                                    );
                                    if (!exists) {
                                      allActivities.insert(0, activity);
                                      activityStatusMap[activity] =
                                          activity.status ?? "Pending";
                                    }
                                  }
                                  _updateChipList();
                                });
                              }
                            },
                            child: isDesktop
                                ? _buildDesktopTable(listToShow, kTheme)
                                : _buildMobileList(listToShow, kTheme),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  void _navigateToDetails(DataGetList activityDet, Color cardColor) {
    context.push(
      AppRoutes.activityDetailsRoute,
      extra: {
        'activityDet': activityDet,
        'color': cardColor,
        'status': selectedStatus,
        'onApprove': () {
          Navigator.pop(context);
          _approveActivity(activityDet);
        },
        'onReject': () {
          Navigator.pop(context);
          _rejectActivity(activityDet);
        },
        'onMerge': (List<num> selectedIds) {
          _mergeActivity(activityDet, selectedIds);
        },
      },
    );
  }

  Widget _buildDesktopTable(List<DataGetList> listToShow, ThemeData kTheme) {
    return SingleChildScrollView(
      scrollDirection: Axis.vertical,
      child: Align(
        alignment: Alignment.topLeft,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: DataTable(
              showCheckboxColumn: isSelectionMode,
              headingTextStyle: kTheme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              columns: const [
                DataColumn(label: Text("ID")),
                DataColumn(label: Text("Zone & State")),
                DataColumn(label: Text("City")),
                DataColumn(label: Text("Type")),
                DataColumn(label: Text("Budget")),
                DataColumn(label: Text("Items")),
                DataColumn(label: Text("Actions")),
              ],
              rows: listToShow.map((activityDet) {
                Color cardColor;
                if (selectedStatus == "Pending") {
                  cardColor =
                      activityDet.activityDetails?.activityType
                              ?.toLowerCase() ==
                          "item"
                      ? Colors.orange
                      : Colors.blue;
                } else if (selectedStatus == "Approved") {
                  cardColor = Colors.green;
                } else {
                  cardColor = Colors.red;
                }

                final isSelected = selectedActivityIds.contains(
                  activityDet.activityId,
                );

                return DataRow(
                  selected: isSelected,
                  onSelectChanged: isSelectionMode
                      ? (val) {
                          setState(() {
                            if (val == true) {
                              selectedActivityIds.add(activityDet.activityId!);
                            } else {
                              selectedActivityIds.remove(
                                activityDet.activityId,
                              );
                            }
                          });
                        }
                      : null,
                  cells: [
                    DataCell(
                      Text(
                        "#${activityDet.activityId ?? ''}",
                        style: TextStyle(
                          color: cardColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      onTap: () {
                        if (!isSelectionMode) {
                          _navigateToDetails(activityDet, cardColor);
                        }
                      },
                    ),
                    DataCell(
                      Text(
                        "${activityDet.selectedZones?.first.zoneName ?? ''} - ${activityDet.selectedZones?.first.states?.map((e) => e.stateName).join(', ') ?? ''}",
                      ),
                    ),
                    DataCell(
                      Text(
                        activityDet.activityDetails?.cityId?.toString() ?? "",
                      ),
                    ),
                    DataCell(
                      Text(activityDet.activityDetails?.activityType ?? ""),
                    ),
                    DataCell(
                      Text(
                        "₹${activityDet.activityDetails?.budget?.toString() ?? '0'}",
                      ),
                    ),
                    DataCell(Text("${activityDet.itemList?.length ?? 0}")),
                    DataCell(
                      isSelectionMode
                          ? const SizedBox()
                          : selectedStatus == "Pending"
                          ? Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(
                                    Icons.check_circle,
                                    color: Colors.green,
                                  ),
                                  onPressed: () =>
                                      _approveActivity(activityDet),
                                  tooltip: "Approve",
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.cancel,
                                    color: Colors.red,
                                  ),
                                  onPressed: () => _rejectActivity(activityDet),
                                  tooltip: "Reject",
                                ),
                              ],
                            )
                          : const SizedBox(),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMobileList(List<DataGetList> listToShow, ThemeData kTheme) {
    return ListView.separated(
      key: ValueKey<String>(selectedStatus),
      padding: const EdgeInsets.all(16),
      itemCount: listToShow.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final activityDet = listToShow[index];
        Color cardColor;
        if (selectedStatus == "Pending") {
          cardColor =
              activityDet.activityDetails?.activityType?.toLowerCase() == "item"
              ? Colors.orange
              : Colors.blue;
        } else if (selectedStatus == "Approved") {
          cardColor = Colors.green;
        } else {
          cardColor = Colors.red;
        }

        return InkWell(
          onTap: () {
            if (isSelectionMode) {
              setState(() {
                if (selectedActivityIds.contains(activityDet.activityId)) {
                  selectedActivityIds.remove(activityDet.activityId);
                } else {
                  selectedActivityIds.add(activityDet.activityId!);
                }
              });
            } else {
              _navigateToDetails(activityDet, cardColor);
            }
          },
          child: PendingActivityCard(
            activityDet: activityDet,
            color: cardColor,
            status: selectedStatus,
            selectionMode: isSelectionMode,
            isSelected: selectedActivityIds.contains(activityDet.activityId),
            onSelected: (val) {
              setState(() {
                if (val == true) {
                  selectedActivityIds.add(activityDet.activityId!);
                } else {
                  selectedActivityIds.remove(activityDet.activityId);
                }
              });
            },
            onApprove: () => _approveActivity(activityDet),
            onReject: () => _rejectActivity(activityDet),
          ),
        );
      },
    );
  }

  ActionChip getChipWidget(
    BuildContext context,
    String status,
    String label,
    IconData icon,
  ) {
    final kTheme = Theme.of(context);
    final isTextSame = status == selectedStatus;

    Color baseColor = kTheme.colorScheme.primary;
    if (status == "Approved") baseColor = Colors.green;
    if (status == "Rejected") baseColor = Colors.red;
    if (status == "Pending") baseColor = Colors.orange;

    final inactiveColor = kTheme.colorScheme.inverseSurface;
    final activeColor = baseColor;

    return ActionChip(
      visualDensity: const VisualDensity(horizontal: -4, vertical: -4),
      padding: const EdgeInsets.symmetric(horizontal: 6),
      labelPadding: const EdgeInsets.symmetric(horizontal: 4),
      avatar: Icon(
        icon,
        size: 16,
        color: isTextSame ? Colors.white : inactiveColor.withAlpha(150),
      ),
      label: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          color: isTextSame ? Colors.white : inactiveColor.withAlpha(150),
          fontWeight: isTextSame ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      onPressed: () {
        setState(() {
          selectedStatus = status;
        });
      },
      backgroundColor: isTextSame ? activeColor : inactiveColor.withAlpha(0),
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
  final bool selectionMode;
  final bool isSelected;
  final ValueChanged<bool?>? onSelected;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  const PendingActivityCard({
    super.key,
    required this.activityDet,
    required this.color,
    required this.status,
    this.selectionMode = false,
    this.isSelected = false,
    this.onSelected,
    required this.onApprove,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    final kTheme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withOpacity(0.2), color.withOpacity(0.05)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: isSelected
            ? Border.all(color: kTheme.colorScheme.primary, width: 2)
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: 5,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: color.withOpacity(0.3)),
                      ),
                      child: Text(
                        "#${activityDet.activityId ?? ""}",
                        style: kTheme.textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: color,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(Icons.location_on_rounded, size: 18, color: color),
                    Text(
                      "${activityDet.selectedZones?.first.zoneName ?? ""}",
                      style: kTheme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      " | ${activityDet.selectedZones?.first.states?.map((e) => e.stateName).join(", ") ?? ""} | ",
                      style: kTheme.textTheme.labelSmall,
                    ),
                    Text(
                      activityDet.activityDetails?.cityId?.toString() ?? "",
                      style: kTheme.textTheme.labelSmall,
                    ),
                  ],
                ),
              ),
              if (selectionMode)
                Checkbox(
                  value: isSelected,
                  onChanged: onSelected,checkColor: kTheme.colorScheme.surface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Expanded(
                child: getChild(
                  context,
                  "Activity Type : ",
                  activityDet.activityDetails?.activityType ?? "",
                ),
              ),
              Expanded(
                child: getChild(
                  context,
                  "Budget : ",
                  activityDet.activityDetails?.budget?.toString() ?? "",
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Expanded(
                child: getChild(
                  context,
                  "Items required: ",
                  "${activityDet.itemList?.length ?? 0}",
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (status == "Pending" && !selectionMode) ...[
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
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 8,
                      ),
                      minimumSize: const Size(0, 30),
                    ),
                    child: const Text('Reject', style: TextStyle(fontSize: 12)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: onApprove,
                    style: FilledButton.styleFrom(
                      foregroundColor: Colors.green,
                      side: const BorderSide(color: Colors.green),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 8,
                      ),
                      minimumSize: const Size(0, 30),
                    ),
                    child: const Text(
                      'Approve',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ),
              ],
            ),
          ],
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
        Expanded(
          child: Text(
            "$value ",
            style: kTheme.textTheme.labelSmall,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:trade_activity/model/get_all_activity_response_model.dart';
import 'package:trade_activity/components/merge_selection_sheet.dart';
import 'package:trade_activity/utils/widget_extensions.dart';
import 'package:trade_activity/utils/app_utils.dart';
import '../../components/my_activities_filter.dart';
import '../../utils/routes/app_routes.dart';
import '../../viewModel/common_viewModel.dart';
import '../../viewModel/home_viewmodel.dart';

class MyActivitiesPage extends StatefulWidget {
  MyActivitiesPage({super.key, required this.activityListModel});

  GetAllActivityResponseModel activityListModel;

  @override
  State<MyActivitiesPage> createState() => _MyActivitiesPageState();
}

class _MyActivitiesPageState extends State<MyActivitiesPage> {
  List<DataGetList>? activityList;
  Color get serviceTypeColor => Theme.of(context).primaryColor;
  Color get itemTypeColor => Colors.accents[2];

  String selectedActivityType = "All";
  bool isSelectionMode = false;
  bool isSearchMode = false;
  List<num> selectedActivityIds = [];
  String searchText = "";
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    activityList = widget.activityListModel.dataList;
    inflateList(selectedActivityType);
  }

  List<Map<String, dynamic>> buildChipList(List<String> activityTypes) {
    final List<Map<String, dynamic>> chipList = [
      {'label': 'All', 'icon': Icons.apps},
    ];

    final activityChips = activityTypes.map((type) {
      return {'label': type, 'icon': _getIconForType(type)};
    }).toList();

    final endingChips = [
      {'label': 'Pending', 'icon': Icons.hourglass_empty},
      {'label': 'Approved', 'icon': Icons.check_circle},
    ];

    chipList.addAll(activityChips);
    chipList.addAll(endingChips);
    return chipList;
  }

  IconData _getIconForType(String type) {
    switch (type.toLowerCase()) {
      case 'service':
        return Icons.miscellaneous_services;
      case 'item':
        return Icons.inventory_2;
      default:
        return Icons.category;
    }
  }

  List<DataGetList> get filteredList {
    var list = activityList ?? [];
    if (searchText.isEmpty) return list;

    return list.where((activity) {
      final activityId = activity.activityId?.toString() ?? "";
      final zoneName =
          activity.selectedZones?.first.zoneName?.toLowerCase() ?? "";
      final type =
          activity.activityDetails?.activityType?.toLowerCase() ?? "";

      return activityId.contains(searchText.toLowerCase()) ||
          zoneName.contains(searchText.toLowerCase()) ||
          type.contains(searchText.toLowerCase());
    }).toList();
  }

  void _mergeActivities() {
    if (selectedActivityIds.length < 2) {
      AppUtils.showSnackbar("Select at least 2 activities to merge", context);
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Merge Activities'),
        content: Text(
          'Merge ${selectedActivityIds.length} selected activities?\n\nThey will be merged without any condition.',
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
                for (var id in selectedActivityIds) {
                  widget.activityListModel.dataList?.removeWhere(
                    (a) => a.activityId == id,
                  );
                }
                inflateList(selectedActivityType);
                isSelectionMode = false;
                selectedActivityIds.clear();
              });
              AppUtils.showSnackbar('Activities merged successfully!', context);
            },
            child: const Text('Merge'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final kTheme = Theme.of(context);
    final addActViewModel = context.read<CommonViewModel>();
    final chipList = buildChipList(
      addActViewModel.activityTypePopupResponse.data?.dataList
              ?.map((elem) => elem.dropDownValue ?? "")
              .toList() ??
          [],
    );
    final listToShow = filteredList;

    return Scaffold(
      appBar: AppBar(
        title:
            isSearchMode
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
                : Text(isSelectionMode ? "Select Activities" : "My Activities"),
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
            if (!isSelectionMode &&
                widget.activityListModel.title != "My Activities")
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
      floatingActionButton:
          (isSelectionMode && selectedActivityIds.isNotEmpty)
              ? FloatingActionButton.extended(
                onPressed: _mergeActivities,
                label: Text("Merge (${selectedActivityIds.length})"),
                icon: const Icon(Icons.merge_type),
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
                                widget.activityListModel =
                                    homeVM.activityResponse.data!;
                                setState(() {
                                  inflateList(selectedActivityType);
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


  void _navigateToDetails(DataGetList activityDet, Color color) {
    context.push(
      AppRoutes.activityDetailsRoute,
      extra: {
        'activityDet': activityDet,
        'color': color,
        'status': activityDet.status ?? "Pending",
        'onMerge': (List<num> selectedIds) {
          // Handle merge from details if needed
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
              headingTextStyle: kTheme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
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
            if (selectedActivityType == "Pending") {
              cardColor = Colors.orange;
            } else if (selectedActivityType == "Approved") {
              cardColor = Colors.green;
            } else if (selectedActivityType == "Item") {
              cardColor = Colors.orange;
            } else if (selectedActivityType == "Service") {
              cardColor = Colors.blue;
            } else {
              if (activityDet.status == "Approved") {
                cardColor = Colors.green;
              } else {
                cardColor = activityDet.activityDetails?.activityType?.toLowerCase() == "item"
                    ? Colors.orange
                    : Colors.blue;
              }
            }

            final isSelected = selectedActivityIds.contains(activityDet.activityId);

            return DataRow(
              selected: isSelected,
              onSelectChanged: isSelectionMode
                  ? (val) {
                      setState(() {
                        if (val == true) {
                          selectedActivityIds.add(activityDet.activityId!);
                        } else {
                          selectedActivityIds.remove(activityDet.activityId);
                        }
                      });
                    }
                  : null,
              cells: [
                DataCell(
                  Text(
                    "#${activityDet.activityId ?? ''}",
                    style: TextStyle(color: cardColor, fontWeight: FontWeight.bold),
                  ),
                  onTap: () {
                    if (!isSelectionMode) {
                      _navigateToDetails(activityDet, cardColor);
                    }
                  },
                ),
                DataCell(Text(
                  "${activityDet.selectedZones?.first.zoneName ?? ''} - ${activityDet.selectedZones?.first.states?.map((e) => e.stateName).join(', ') ?? ''}",
                )),
                DataCell(Text(activityDet.activityDetails?.cityId?.toString() ?? "")),
                DataCell(Text(activityDet.activityDetails?.activityType ?? "")),
                DataCell(Text("₹${activityDet.activityDetails?.budget?.toString() ?? '0'}")),
                DataCell(Text("${activityDet.itemList?.length ?? 0}")),
                DataCell(
                  isSelectionMode
                      ? const SizedBox()
                      : IconButton(
                          icon: const Icon(Icons.edit, size: 18),
                          onPressed: () {
                            context.push(
                              AppRoutes.addActivityRoute,
                              extra: {
                                "type": "edit",
                                "activityId": activityDet.activityId,
                              },
                            );
                          },
                          tooltip: "Edit",
                        ),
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
      key: ValueKey<String>(selectedActivityType),
      padding: const EdgeInsets.all(16),
      itemCount: listToShow.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final activityDet = listToShow[index];
        Color color;
        if (selectedActivityType == "Pending") {
          color = Colors.orange;
        } else if (selectedActivityType == "Approved") {
          color = Colors.green;
        } else if (selectedActivityType == "Item") {
          color = Colors.orange;
        } else if (selectedActivityType == "Service") {
          color = Colors.blue;
        } else {
          if (activityDet.status == "Approved") {
            color = Colors.green;
          } else {
            color = activityDet.activityDetails?.activityType?.toLowerCase() == "item"
                ? Colors.orange
                : Colors.blue;
          }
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
              _navigateToDetails(activityDet, color);
            }
          },
          child: ActivityCard(
            activityDet: activityDet,
            color: color,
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
          ),
        );
      },
    );
  }

  ActionChip getChipWidget(BuildContext context, String text, IconData icon) {
    final kTheme = Theme.of(context);
    final inactiveColor = kTheme.colorScheme.inverseSurface;
    Color activeColor;
    if (text == "Pending" || text == "Item") {
      activeColor = Colors.orange;
    } else if (text == "Approved") {
      activeColor = Colors.green;
    } else if (text == "Service") {
      activeColor = Colors.blue;
    } else {
      activeColor = kTheme.colorScheme.primary;
    }
    final isTextSame = text == selectedActivityType;

    return ActionChip(
      visualDensity: const VisualDensity(horizontal: -4, vertical: -4),
      padding: const EdgeInsets.symmetric(horizontal: 6),
      labelPadding: const EdgeInsets.symmetric(horizontal: 4),
      avatar: Icon(
        icon,
        color: isTextSame ? Colors.white : inactiveColor.withAlpha(150),
        size: 16,
      ),
      label: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          color: isTextSame ? Colors.white : inactiveColor.withAlpha(150),
          fontWeight: isTextSame ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      onPressed: () {
        setState(() {
          selectedActivityType = text;
          inflateList(text);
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

  void inflateList(String text) {
    var rawList = widget.activityListModel.dataList ?? [];
    if (text == "All") {
      activityList = rawList;
    } else if (text == "Pending" || text == "Approved") {
      activityList = rawList.where((e) => e.status == text).toList();
    } else {
      activityList =
          rawList
              .where((e) => e.activityDetails?.activityType == text)
              .toList();
    }
  }
}

class ActivityCard extends StatefulWidget {
  final DataGetList activityDet;
  final Color color;
  final bool selectionMode;
  final bool isSelected;
  final ValueChanged<bool?>? onSelected;

  const ActivityCard({
    super.key,
    required this.activityDet,
    required this.color,
    this.selectionMode = false,
    this.isSelected = false,
    this.onSelected,
  });

  @override
  State<ActivityCard> createState() => _ActivityCardState();
}

class _ActivityCardState extends State<ActivityCard> {
  bool showAllItems = false;

  @override
  Widget build(BuildContext context) {
    final items = widget.activityDet.itemList ?? [];
    final visibleCount = showAllItems ? items.length : 1;
    final kTheme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            widget.color.withOpacity(0.2),
            widget.color.withOpacity(0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border:
            widget.isSelected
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
                        color: widget.color.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: widget.color.withOpacity(0.3)),
                      ),
                      child: Text(
                        "#${widget.activityDet.activityId ?? ""}",
                        style: kTheme.textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: widget.color,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      Icons.location_on_rounded,
                      size: 18,
                      color: widget.color,
                    ),
                    Text(
                      "${widget.activityDet.selectedZones?.first.zoneName ?? ""}",
                      style: kTheme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      " | ${widget.activityDet.selectedZones?.first.states?.map((e) => e.stateName).join(", ") ?? ""} | ",
                      style: kTheme.textTheme.labelSmall,
                    ),
                    Text(
                      widget.activityDet.activityDetails?.cityId?.toString() ??
                          "",
                      style: kTheme.textTheme.labelSmall,
                    ),
                  ],
                ),
              ),
              if (widget.selectionMode)
                Checkbox(
                  value: widget.isSelected,
                  onChanged: widget.onSelected,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                )
              else
                IconButton(
                  icon: const Icon(Icons.edit, size: 18),
                  onPressed: () {
                    context.push(
                      AppRoutes.addActivityRoute,
                      extra: {
                        "type": "edit",
                        "activityId": widget.activityDet.activityId,
                      },
                    );
                  },
                ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: getChild(
                  context,
                  "Type: ",
                  widget.activityDet.activityDetails?.activityType ?? "",
                ),
              ),
              Expanded(
                child: getChild(
                  context,
                  "Budget: ",
                  widget.activityDet.activityDetails?.budget?.toString() ?? "",
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...List.generate(visibleCount, (index) {
            final item = items[index];
            return ActivityItemCard(
              itemList: item,
              actType: widget.activityDet.activityDetails?.activityType ?? "",
              color: widget.color,
            );
          }),
          if (items.length > 1)
            TextButton(
              onPressed: () => setState(() => showAllItems = !showAllItems),
              child: Text(
                showAllItems ? "Show less" : "Show ${items.length - 1} more...",
                style: TextStyle(color: widget.color, fontSize: 12),
              ),
            ),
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
        ),
        Expanded(
          child: Text(
            value,
            style: kTheme.textTheme.labelSmall,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class ActivityItemCard extends StatelessWidget {
  final ItemGetList itemList;
  final String actType;
  final Color color;

  const ActivityItemCard({
    super.key,
    required this.itemList,
    required this.actType,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final kTheme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: kTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        children: [
          if (actType == "Item")
            _row(context, "Code:", itemList.itemCode ?? "", true),
          _row(context, "Desc:", itemList.itemDescription ?? "", false),
          Row(
            children: [
              Expanded(child: _row(context, "Qty:", "${itemList.quantity}", false)),
              Expanded(child: _row(context, "UOM:", itemList.uom ?? "", false)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _row(BuildContext context, String t, String v, bool highlight) {
    final kTheme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Text(
            t,
            style: TextStyle(
              fontSize: 10,
              color: highlight ? color : Colors.grey,
              fontWeight: highlight ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              v,
              style: const TextStyle(fontSize: 10),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

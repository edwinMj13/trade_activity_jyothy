import 'dart:math' as math;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:trade_activity/model/get_all_activity_response_model.dart';
import 'package:trade_activity/utils/widget_extensions.dart';

import '../../components/custom_textform_field_widget.dart';
import '../../components/my_activities_filter.dart';
import '../../components/simple_dropdown_widget.dart';
import '../../data/local/hardcode_data.dart';
import '../../utils/routes/app_routes.dart';
import '../../utils/table_utils.dart';
import '../../viewModel/common_viewModel.dart';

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

  // List<MyActivityList>? lastActivityList;

  String selectedActivityType = "";

  List<Map<String, dynamic>> buildChipList(List<String> activityTypes) {
    // Static first item
    final List<Map<String, dynamic>> chipList = [
      {'label': 'All', 'icon': Icons.apps},
    ];

    // Map activity types to chip format
    final activityChips = activityTypes.map((type) {
      return {'label': type, 'icon': _getIconForType(type)};
    }).toList();

    // Static last items
    final endingChips = [
      {'label': 'Pending', 'icon': Icons.hourglass_empty},
      {'label': 'Approved', 'icon': Icons.check_circle},
    ];

    // Combine all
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
        return Icons.category; // fallback
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    selectedActivityType = "All";
    activityList = widget.activityListModel.dataList;
    inflateList(selectedActivityType);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final addActViewModel = context.read<CommonViewModel>();
    final chipList = buildChipList(
      addActViewModel.activityTypePopupResponse.data?.dataList
              ?.map((elem) => elem.dropDownValue ?? "")
              .toList() ??
          [],
    );
    return Scaffold(
      appBar: AppBar(title: const Text("My Activities")),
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
                      /// Scrollable chips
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

                      /// Fade effect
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
                                  Theme.of(
                                    context,
                                  ).scaffoldBackgroundColor.withOpacity(0.0),
                                  Theme.of(
                                    context,
                                  ).scaffoldBackgroundColor.withOpacity(0.7),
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

                /// Filters button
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
            // Row(
            //   mainAxisAlignment: MainAxisAlignment.end,
            //   spacing: 5,
            //   children: [
            //     TextButton(onPressed: (){
            //       MyActivitiesFilter().showAsModalBottomSheetTypeSelect(
            //           context,
            //       );
            //     }, child: Text("Filters"))
            //   ],
            // ),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (Widget child, Animation<double> animation) {
                  // You can use a FadeTransition or SlideTransition here
                  return FadeTransition(opacity: animation, child: child);
                },
                child: ListView.separated(
                  key: ValueKey<String>(selectedActivityType),
                  itemCount: activityList?.length ?? 1,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final activityDet = activityList?[index];
                    return ActivityCard(
                      activityDet: activityDet,
                      activityTypeTitle: "Activity Type : ",
                      description: "Budget : ",
                      color:
                          (activityDet?.activityDetails?.activityType ?? "") ==
                              "Item"
                          ? itemTypeColor
                          : serviceTypeColor,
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
    final inactiveColor = kTheme
        .colorScheme
        .inverseSurface; //text!="All"?text=="Item"?itemTypeColor:serviceTypeColor:kTheme.colorScheme.inverseSurface;
    final activeColor = text != "All"
        ? text == "Item"
              ? itemTypeColor
              : serviceTypeColor
        : kTheme.colorScheme.primary;
    final isTextSame = text == selectedActivityType;

    return ActionChip(
      // materialTapTargetSize: MaterialTapTargetSize.shrinkWrap, // removes extra height
      visualDensity: const VisualDensity(horizontal: -4, vertical: -4),
      // compact
      padding: const EdgeInsets.symmetric(horizontal: 6),
      labelPadding: const EdgeInsets.symmetric(horizontal: 4),
      avatar: Icon(
        icon,
        color: isTextSame ? activeColor : inactiveColor,
        size: 15,
      ),

      label: Text(
        text,
        style: kTheme.textTheme.labelSmall?.copyWith(
          fontWeight: isTextSame ? FontWeight.w900 : FontWeight.w500,
          color: isTextSame ? activeColor : inactiveColor,
        ),
      ),

      elevation: 3,

      onPressed: () {
        selectedActivityType = text;
        setState(() {
          inflateList(text);
        });
      },

      backgroundColor: isTextSame
          ? activeColor.withAlpha(30)
          : kTheme.colorScheme.surface,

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
    activityList = text == "All"
        ? widget.activityListModel.dataList
        : widget.activityListModel.dataList
              ?.where(
                (element) => element.activityDetails?.activityType == text,
              )
              .toList();
    print("activity Type - ${text} ====   List - ${activityList}");
  }
}

class ActivityCard extends StatefulWidget {
  final DataGetList? activityDet;

  const ActivityCard({
    super.key,
    this.activityDet,
    required this.description,
    required this.activityTypeTitle,
    required this.color,
  });

  final String activityTypeTitle;
  final String description;
  final Color color;

  @override
  State<ActivityCard> createState() => _ActivityCardState();
}

class _ActivityCardState extends State<ActivityCard> {
  bool showAllItems = false;

  @override
  Widget build(BuildContext context) {
    final items = widget.activityDet?.itemList ?? [];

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
        // color: Theme
        //     .of(context)
        //     .colorScheme
        //     .primary
        //     .withAlpha(50),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// Location
              Wrap(
                spacing: 5,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Icon(
                    Icons.location_on_rounded,
                    size: 20,
                    color: widget.color,
                  ),
                  Text(
                    "${widget.activityDet?.selectedZones?.first.zoneName ?? ""}",
                    style: kTheme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Text(
                    " | ${widget.activityDet?.selectedZones?.first.states?.map((e) => e.stateName).join(", ") ?? ""} | ",
                    style: kTheme.textTheme.labelSmall,
                  ),
                  Text(
                    widget.activityDet?.activityDetails?.cityId?.toString() ??
                        "",
                    style: kTheme.textTheme.labelSmall,
                  ),
                ],
              ),

              const SizedBox(height: 6),

              /// Activity info
              // Row(
              //   crossAxisAlignment: CrossAxisAlignment.start,
              //   mainAxisSize: MainAxisSize.min,
              //   children: [
              //     Text("${activityDet?.type} | "),
              //     Expanded(child: getChild(context, description, activityDet?.budget ?? "")),
              //   ],
              // ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Expanded(
                    child: getChild(
                      context,
                      widget.activityTypeTitle,
                      widget.activityDet?.activityDetails?.activityType ?? "",
                    ),
                  ),
                  Expanded(
                    child: getChild(
                      context,
                      widget.description,
                      widget.activityDet?.activityDetails?.budget?.toString() ??
                          "",
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 8),

              /// Items
              ...List.generate(visibleCount, (itemIndex) {
                final itemList = items[itemIndex];

                return ActivityItemCard(
                  itemList: itemList,
                  itemCodeTitle: "Code : ",
                  itemDescriptionTitle: "Description : ",
                  itemQuantityTitle: "Quantity : ",
                  itemLocationTitle: "Location : ",
                  itemUamTitle: "UOM : ",
                  actType:
                      widget.activityDet?.activityDetails?.activityType ?? "",
                  color: widget.color,
                );
              }),
              if ((items.length ?? 1) > 1)
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(height: 5),
                    InkWell(
                      onTap: () {
                        setState(() {
                          showAllItems = !showAllItems;
                        });
                      },
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          color: kTheme.colorScheme.inverseSurface.withAlpha(
                            10,
                          ),
                        ),
                        child: Center(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Text(
                                showAllItems
                                    ? "Show less"
                                    : "Show ${(items.length ?? 1) - 1} more...",
                                style: kTheme.textTheme.displaySmall?.copyWith(
                                  color: widget.color,
                                  // fontWeight: FontWeight.w00,
                                ),
                              ),
                              Icon(
                                showAllItems
                                    ? Icons.keyboard_arrow_up
                                    : Icons.keyboard_arrow_down,
                                color: widget.color,
                                size: 15,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
          Positioned(
            top: 0,
            right: 0,
            child: InkWell(
              onTap: () {
                context.push(
                  AppRoutes.addActivityRoute,
                  extra: {
                    "type": "edit",
                    "activityId": widget.activityDet?.activityId,
                  },
                );
              },
              customBorder: CircleBorder(),
              child: Padding(
                padding: const EdgeInsets.all(5.0),
                child: Icon(Icons.edit, size: 15),
              ),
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
      // mainAxisAlignment: MainAxisAlignment.start,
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

class ActivityItemCard extends StatelessWidget {
  final ItemGetList itemList;
  final String itemCodeTitle;
  final String itemDescriptionTitle;
  final String itemQuantityTitle;
  final String itemLocationTitle;
  final String itemUamTitle;
  final String actType;
  final Color color;

  const ActivityItemCard({
    super.key,
    required this.itemList,
    required this.itemCodeTitle,
    required this.itemDescriptionTitle,
    required this.itemQuantityTitle,
    required this.itemLocationTitle,
    required this.itemUamTitle,
    required this.actType,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final kTheme = Theme.of(context);
    return Container(
      // elevation: 5,
      margin: EdgeInsets.symmetric(vertical: 3),
      decoration: BoxDecoration(
        color: kTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: kTheme.colorScheme.inverseSurface.withAlpha(40),
            blurRadius: 4,
            spreadRadius: 1.4,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Column(
          children: <Widget>[
            if (actType == "Item")
              getChildFromList(
                context,
                itemCodeTitle,
                itemList.itemCode ?? "",
                color,
              ),
            getChildFromList(
              context,
              itemDescriptionTitle,
              itemList.itemDescription ?? "",
              color,
            ),
            getChildFromList(
              context,
              itemQuantityTitle,
              itemList.quantity?.toString() ?? "",
              color,
            ),
            Row(
              children: [
                if (actType == "Item")
                  Expanded(
                    child: getChildFromList(
                      context,
                      itemLocationTitle,
                      itemList.deposByState
                              ?.map((e) => e.stateName)
                              .join(", ") ??
                          "",
                      color,
                    ),
                  ),
                Expanded(
                  child: getChildFromList(
                    context,
                    itemUamTitle,
                    itemList.uom ?? "",
                    color,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Row getChildFromList(
    BuildContext context,
    String title,
    String value,
    Color color,
  ) {
    final kTheme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 5,
      children: [
        !title.contains("Code")
            ? Text(
                title,
                style: kTheme.textTheme.labelSmall?.copyWith(
                  color: Colors.grey,
                ),
                maxLines: 2,
              )
            : Container(
                padding: EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                decoration: BoxDecoration(
                  color: color.withAlpha(50),
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Row(
                  spacing: 5,
                  children: [
                    Icon(Icons.code, size: 15, color: color),
                    Text(
                      "Code",
                      style: kTheme.textTheme.bodySmall?.copyWith(
                        color: kTheme.colorScheme.inverseSurface.withAlpha(150),
                      ),
                      maxLines: 2,
                    ),
                  ],
                ),
              ),
        Expanded(child: Text("$value ", style: kTheme.textTheme.labelSmall)),
      ],
    );
  }
}

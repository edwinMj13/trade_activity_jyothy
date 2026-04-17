import 'package:flutter/material.dart';
import 'package:trade_activity/model/popup_response.dart';
import '../res/app_dimensions.dart';
import '../utils/app_utils.dart';
import '../utils/multiple_selection_utils.dart';
import 'custom_line_widget.dart';

class TabMultipleSelectionWidget extends StatefulWidget {
  final List<PopupDataList> parentList; // Zones
  final List<PopupDataList> childList; // All States
  final List<PopupDataList> initialSelectedList;
  final Function(List<PopupDataList>) onApply;
  final String title;
  final Color darkColor;
  final Color lightColor;
  final double minHeight;
  final double maxHeight;
  // final VoidCallback? onExport;
  // final VoidCallback? onRefresh;

  const TabMultipleSelectionWidget({
    super.key,
    required this.parentList,
    required this.childList,
    required this.initialSelectedList,
    required this.onApply,
    this.title = "Select State",
    required this.darkColor,
    required this.lightColor,
    required this.minHeight,
    required this.maxHeight,
    // this.onExport,
    // this.onRefresh,
  });

  @override
  State<TabMultipleSelectionWidget> createState() =>
      _TabMultipleSelectionWidgetState();
}

class _TabMultipleSelectionWidgetState extends State<TabMultipleSelectionWidget>
    with SingleTickerProviderStateMixin {
  late List<PopupDataList> _tempSelectedList;
  late List<PopupDataList> _filteredParentList;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tempSelectedList = List.from(widget.initialSelectedList);
    _updateFilteredList();
    _ensureAtLeastOneSelectedForEachZone();
    _tabController = TabController(
      length: _filteredParentList.length,
      vsync: this,
      initialIndex: 0,
    );
  }

  void _updateFilteredList() {
    _filteredParentList = widget.parentList.where((zone) {
      return widget.childList.any((state) => state.parentId == zone.dropDownId);
    }).toList();
  }

  @override
  void didUpdateWidget(TabMultipleSelectionWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.parentList != oldWidget.parentList ||
        widget.childList != oldWidget.childList) {
      _updateFilteredList();
      _tabController.dispose();
      _tabController = TabController(
        length: _filteredParentList.length,
        vsync: this,
        initialIndex: 0,
      );
      _ensureAtLeastOneSelectedForEachZone();
    }
  }

  void _ensureAtLeastOneSelectedForEachZone() {
    for (var zone in _filteredParentList) {
      final statesInZone = widget.childList
          .where((s) => s.parentId == zone.dropDownId)
          .toList();

      final anySelectedForZone = _tempSelectedList.any(
        (s) => s.parentId == zone.dropDownId,
      );
      if (!anySelectedForZone) {
        _tempSelectedList.add(statesInZone.first);
      }
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _toggleSelection(PopupDataList item) {
    setState(() {
      final isCurrentlySelected = _tempSelectedList.any(
        (e) => e.dropDownId == item.dropDownId,
      );
      if (isCurrentlySelected) {
        // Check if there are other states selected for this parent zone
        final otherStatesSelectedInZone = _tempSelectedList.any(
          (e) => e.parentId == item.parentId && e.dropDownId != item.dropDownId,
        );

        if (otherStatesSelectedInZone) {
          _tempSelectedList.removeWhere((e) => e.dropDownId == item.dropDownId);
        } else {
          // Rule: At least one state must be selected.
          // If trying to unselect the last one, we don't allow it.
          // Optionally show a message or just ignore.
        }
      } else {
        _tempSelectedList.add(item);
      }
    });
  }

  void _toggleSelectAll(List<PopupDataList> tabItems) {
    if (tabItems.isEmpty) return;

    final allInTabSelected = tabItems.every(
      (item) => _tempSelectedList.any((e) => e.dropDownId == item.dropDownId),
    );

    setState(() {
      if (allInTabSelected) {
        // Deselect all for this tab EXCEPT the first one (to maintain "at least 1" rule)
        final tabIdsToRemove = tabItems
            .skip(1) // Keep the first one
            .map((e) => e.dropDownId)
            .toSet();

        _tempSelectedList.removeWhere(
          (e) => tabIdsToRemove.contains(e.dropDownId),
        );

        // Ensure the first one IS selected (in case it wasn't for some reason, though it should be)
        if (!_tempSelectedList.any(
          (e) => e.dropDownId == tabItems.first.dropDownId,
        )) {
          _tempSelectedList.add(tabItems.first);
        }
      } else {
        // Select all for this tab
        for (var item in tabItems) {
          if (!_tempSelectedList.any((e) => e.dropDownId == item.dropDownId)) {
            _tempSelectedList.add(item);
          }
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final kTheme = Theme.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(
        AppDimensions.isWebSize(context) ? 20 : 10,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag Handle
          AppUtils.verticalSpacer(AppDimensions.isWebSize(context) ? 10 : 5),
          Center(
            child: Container(
              height: 5,
              width: 50,
              decoration: BoxDecoration(
                color: kTheme.colorScheme.inverseSurface.withAlpha(100),
                borderRadius: BorderRadius.circular(5),
              ),
            ),
          ),
          AppUtils.verticalSpacer(AppDimensions.isWebSize(context) ? 20 : 10),

          // Title
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.title,
                    style: kTheme.textTheme.titleLarge?.copyWith(
                      color: widget.darkColor,
                      fontSize: AppDimensions.isWebSize(context)
                          ? AppDimensions.veryVeryBigText
                          : AppDimensions.mediumText,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                // if (widget.onRefresh != null)
                //   _headerAction(
                //     icon: Icons.refresh_rounded,
                //     onTap: widget.onRefresh!,
                //     context: context,
                //   ),
                // if (widget.onRefresh != null && widget.onExport != null)
                //   AppUtils.horizontalSpacer(10),
                // if (widget.onExport != null)
                //   _headerAction(
                //     icon: Icons.download_rounded,
                //     onTap: widget.onExport!,
                //     context: context,
                //   ),
              ],
            ),
          ),
          AppUtils.verticalSpacer(10),

          // Custom TabBar
          SizedBox(
            width: double.infinity,
            child: TabBar(
              controller: _tabController,
              isScrollable: false,
              tabAlignment: TabAlignment.fill,
              labelColor: widget.darkColor,
              unselectedLabelColor: kTheme.disabledColor,
              dividerColor: kTheme.colorScheme.inverseSurface.withAlpha(10),
              indicatorColor: widget.darkColor,
              indicatorSize: TabBarIndicatorSize.tab,
              tabs: _filteredParentList
                  .map(
                    (zone) => Tab(
                      child: Text(
                        zone.dropDownValue ?? "",
                        style: kTheme.textTheme.labelMedium?.copyWith(
                          fontSize: AppDimensions.isWebSize(context)
                              ? AppDimensions.bigText
                              : AppDimensions.smallText,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          const CustomLineWidget(),

          // TabBarView Content
          SizedBox(
            height: widget.maxHeight,
            child: TabBarView(
              controller: _tabController,
              children: _filteredParentList.map((zone) {
                final filteredStates = widget.childList
                    .where((state) => state.parentId == zone.dropDownId)
                    .toList();

                return _buildStateList(filteredStates, context, kTheme);
              }).toList(),
            ),
          ),

          // Bottom Buttons
          MultipleSelectionUtils.bottomButtonActionSection(
            kTheme,
            context,
            applyCallback: () {
              widget.onApply(_tempSelectedList);
              Navigator.pop(context);
            },
            cancelCallback: () => Navigator.pop(context),
            darkColor: widget.darkColor,
            lightColor: widget.lightColor,
          ),
        ],
      ),
    );
  }

  Widget _headerAction({
    required IconData icon,
    required VoidCallback onTap,
    required BuildContext context,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: widget.lightColor.withAlpha(50),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 20, color: widget.darkColor),
      ),
    );
  }

  Widget _buildStateList(
    List<PopupDataList> states,
    BuildContext context,
    ThemeData kTheme,
  ) {
    if (states.isEmpty) {
      return const Center(child: Text("No states available for this zone."));
    }

    final allSelected = states.every(
      (item) => _tempSelectedList.any((e) => e.dropDownId == item.dropDownId),
    );

    return Column(
      children: [
        // Select All for Tab
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: InkWell(
            onTap: () => _toggleSelectAll(states),
            child: Row(
              children: [
                Transform.scale(
                  scale: AppDimensions.isWebSize(context) ? 1.3 : 1,
                  child: SizedBox(
                    height: 25,
                    width: 25,
                    child: Checkbox(
                      value: allSelected,
                      activeColor: widget.darkColor,
                      checkColor: kTheme.colorScheme.surface,
                      onChanged: (val) => _toggleSelectAll(states),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ),
                AppUtils.horizontalSpacer(10),
                Text(
                  "Select All",
                  style: kTheme.textTheme.labelMedium?.copyWith(
                    fontSize: AppDimensions.isWebSize(context)
                        ? AppDimensions.bigText
                        : AppDimensions.smallText,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),

        // States List
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            itemCount: states.length,
            itemBuilder: (context, index) {
              final item = states[index];
              final isSelected = _tempSelectedList.any(
                (e) => e.dropDownId == item.dropDownId,
              );

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: InkWell(
                  onTap: () => _toggleSelection(item),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? widget.lightColor
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(
                        AppDimensions.isWebSize(context) ? 10 : 5,
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        Transform.scale(
                          scale: AppDimensions.isWebSize(context) ? 1.1 : 0.8,
                          child: SizedBox(
                            height: 24,
                            width: 24,
                            child: Checkbox(
                              value: isSelected,
                              checkColor: kTheme.colorScheme.surface,
                              activeColor: widget.darkColor,
                              onChanged: (val) => _toggleSelection(item),
                            ),
                          ),
                        ),
                        AppUtils.horizontalSpacer(10),
                        Expanded(
                          child: Text(
                            item.dropDownValue ?? "",
                            style: kTheme.textTheme.bodyMedium?.copyWith(
                              color: widget.darkColor,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

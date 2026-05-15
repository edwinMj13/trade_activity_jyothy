import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trade_activity/components/merge_selection_sheet.dart';
import 'package:trade_activity/model/get_all_activity_response_model.dart';
import 'package:trade_activity/res/app_dimensions.dart';
import 'package:trade_activity/utils/app_utils.dart';
import 'package:trade_activity/viewModel/add_activity_viewModel.dart';

class ActivityDetailsPage extends StatefulWidget {
  final DataGetList activityDet;
  final Color color;
  final String status;
  final VoidCallback? onApprove;
  final VoidCallback? onReject;
  final Function(List<num>)? onMerge;

  const ActivityDetailsPage({
    super.key,
    required this.activityDet,
    required this.color,
    required this.status,
    this.onApprove,
    this.onReject,
    this.onMerge,
  });

  @override
  State<ActivityDetailsPage> createState() => _ActivityDetailsPageState();
}

class _ActivityDetailsPageState extends State<ActivityDetailsPage> {
  List<Map<String, dynamic>> selectedActivities = [];
  bool _isMergeSectionVisible = false;

  void _showMergeSelection() {
    setState(() {
      _isMergeSectionVisible = !_isMergeSectionVisible;
    });
  }

  @override
  Widget build(BuildContext context) {
    final kTheme = Theme.of(context);

    return Scaffold(
      // backgroundColor: kTheme.colorScheme,
      appBar: AppBar(
        title: const Text("Activity Details"),
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: kTheme.colorScheme.onSurface,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildMainSummaryCard(kTheme),
                    const SizedBox(height: 24),
                    _buildSectionHeader(kTheme, "Location Details", Icons.map_outlined),
                    const SizedBox(height: 12),
                    _buildZonesAndStatesSection(kTheme),
                    if (_isMergeSectionVisible) ...[
                      const SizedBox(height: 24),
                      _buildMergeSelectionSection(kTheme),
                    ],
                    if (selectedActivities.isNotEmpty && !_isMergeSectionVisible) ...[
                      const SizedBox(height: 24),
                      _buildSelectedMergeActivities(kTheme),
                    ],
                    const SizedBox(height: 24),
                    _buildSectionHeader(kTheme, "Items Required", Icons.inventory_2_outlined),
                    const SizedBox(height: 12),
                    _buildItemsList(context, kTheme),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
            if (widget.status == "Pending" && widget.onApprove != null)
              _buildStickyActionButtons(context),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(ThemeData kTheme, String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 20, color: kTheme.colorScheme.primary),
        const SizedBox(width: 8),
        Text(
          title,
          style: kTheme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: kTheme.colorScheme.onSurface,
          ),
        ),
      ],
    );
  }

  Widget _buildMainSummaryCard(ThemeData kTheme) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: kTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: kTheme.shadowColor.withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "ID: #${widget.activityDet.activityId}",
                    style: kTheme.textTheme.titleSmall?.copyWith(
                      color: kTheme.colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.activityDet.activityDetails?.activityType ?? "General Activity",
                    style: kTheme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
              _buildSmallBadge(
                kTheme,
                widget.status.toUpperCase(),
                widget.color.withOpacity(0.15),
                widget.color,
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Divider(height: 1),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _buildSummaryItem(
                  kTheme,
                  Icons.location_city_outlined,
                  "City",
                  widget.activityDet.activityDetails?.cityId?.toString() ?? "N/A",
                ),
              ),
              Container(height: 30, width: 1, color: kTheme.colorScheme.outlineVariant),
              Expanded(
                child: _buildSummaryItem(
                  kTheme,
                  Icons.payments_outlined,
                  "Budget",
                  "₹${widget.activityDet.activityDetails?.budget?.toString() ?? "0"}",
                ),
              ),
              Container(height: 30, width: 1, color: kTheme.colorScheme.outlineVariant),
              Expanded(
                child: _buildSummaryItem(
                  kTheme,
                  Icons.shopping_bag_outlined,
                  "Items",
                  "${widget.activityDet.itemList?.length ?? 0} Total",
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(ThemeData kTheme, IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, size: 18, color: kTheme.colorScheme.onSurface.withOpacity(0.5)),
        const SizedBox(height: 6),
        Text(
          label,
          style: kTheme.textTheme.labelSmall?.copyWith(
            color: kTheme.colorScheme.onSurface.withOpacity(0.5),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: kTheme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildZonesAndStatesSection(ThemeData kTheme) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kTheme.colorScheme.outlineVariant.withOpacity(0.5)),
      ),
      child: _buildZonesAndStates(kTheme),
    );
  }

  Widget _buildSelectedMergeActivities(ThemeData kTheme) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kTheme.colorScheme.secondaryContainer.withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: kTheme.colorScheme.secondary.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.merge_type, color: kTheme.colorScheme.secondary, size: 20),
              const SizedBox(width: 8),
              Text(
                "Activities to Merge",
                style: kTheme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: kTheme.colorScheme.onSecondaryContainer,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: selectedActivities.map((activity) {
              return Chip(
                label: Text(
                  activity['name'],
                  style: const TextStyle(fontSize: 12),
                ),
                backgroundColor: kTheme.colorScheme.secondaryContainer,
                onDeleted: () {
                  setState(() {
                    selectedActivities.removeWhere(
                      (e) => e['id'] == activity['id'],
                    );
                  });
                },
                deleteIcon: Icon(Icons.close, size: 14, color: kTheme.colorScheme.onSecondaryContainer),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildZonesAndStates(ThemeData kTheme) {
    final zones = widget.activityDet.selectedZones ?? [];

    if (zones.isEmpty) {
      return Text(
        "No zones available",
        style: kTheme.textTheme.bodySmall?.copyWith(
          color: kTheme.colorScheme.onSurface.withOpacity(0.5),
          fontStyle: FontStyle.italic,
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: zones.map((zone) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.layers_outlined, size: 16, color: kTheme.colorScheme.primary),
                  const SizedBox(width: 8),
                  Text(
                    zone.zoneName ?? "Unknown Zone",
                    style: kTheme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: kTheme.colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: (zone.states ?? []).map((state) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: kTheme.colorScheme.primary.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: kTheme.colorScheme.primary.withOpacity(0.2)),
                    ),
                    child: Text(
                      state.stateName ?? "",
                      style: kTheme.textTheme.labelSmall?.copyWith(
                        color: kTheme.colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildStickyActionButtons(BuildContext context) {
    final kTheme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        color: kTheme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: kTheme.shadowColor.withOpacity(0.08),
            blurRadius: 15,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Row(
        children: [
          if (widget.onReject != null) ...[
            Expanded(
              flex: 1,
              child: OutlinedButton(
                onPressed: widget.onReject,
                style: OutlinedButton.styleFrom(
                  foregroundColor: kTheme.colorScheme.error,
                  side: BorderSide(color: kTheme.colorScheme.error, width: 1.2),
                  // padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text('Reject', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(width: 12),
          ],
          // if (widget.onMerge != null) ...[
          //   Expanded(
          //     flex: 1,
          //     child: OutlinedButton(
          //       onPressed: _showMergeSelection,
          //       style: OutlinedButton.styleFrom(
          //         foregroundColor: kTheme.colorScheme.primary,
          //         side: BorderSide(color: kTheme.colorScheme.primary, width: 1.2),
          //         padding: const EdgeInsets.symmetric(vertical: 16),
          //         shape: RoundedRectangleBorder(
          //           borderRadius: BorderRadius.circular(16),
          //         ),
          //       ),
          //       child: const Text('Merge', style: TextStyle(fontWeight: FontWeight.bold)),
          //     ),
          //   ),
          //   const SizedBox(width: 12),
          // ],
          if (widget.onApprove != null)
            Expanded(
              flex: 2,
              child: ElevatedButton(
                onPressed: widget.onApprove,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4CAF50),
                  foregroundColor: Colors.white,
                  // padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 0,
                ),
                child: const Text('Approve', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildItemsList(BuildContext context, ThemeData kTheme) {
    final items = widget.activityDet.itemList ?? [];
    final activityType =
        widget.activityDet.activityDetails?.activityType?.toLowerCase() ?? "";

    if (items.isEmpty) {
      return Text(
        "No items attached to this activity.",
        style: kTheme.textTheme.bodyMedium?.copyWith(
          color: kTheme.colorScheme.onSurface.withOpacity(0.5),
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      separatorBuilder: (context, index) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        final item = items[index];
        if (activityType == "item") {
          return _buildItemTypeWidget(context, kTheme, item);
        } else if (activityType == "service") {
          return _buildServiceTypeWidget(context, kTheme, item);
        } else {
          return _buildItemTypeWidget(context, kTheme, item); // Fallback
        }
      },
    );
  }

  Widget _buildItemTypeWidget(
    BuildContext context,
    ThemeData kTheme,
    ItemGetList item,
  ) {
    final allDepos = item.deposByState
            ?.expand((e) => e.depos ?? [])
            .map((e) => e.depoName ?? "")
            .where((e) => e.isNotEmpty)
            .toList() ??
        [];
    final allBrands = item.brands?.map((e) => e.toString()).toList() ?? [];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: kTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: kTheme.colorScheme.outlineVariant.withOpacity(0.5)),
        boxShadow: [
          BoxShadow(
            color: kTheme.shadowColor.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.itemDescription ?? "Unknown Item",
                      style: kTheme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                        color: kTheme.colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "Item Code: ${item.itemCode ?? "N/A"}",
                      style: kTheme.textTheme.labelMedium?.copyWith(
                        color: kTheme.colorScheme.onSurface.withOpacity(0.5),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              _buildSmallBadge(
                kTheme,
                "${item.quantity ?? 0} ${item.uom ?? ""}",
                kTheme.colorScheme.primaryContainer.withOpacity(0.3),
                kTheme.colorScheme.primary,
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (allDepos.isNotEmpty) ...[
            _buildSectionTitle(kTheme, "Depos"),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: allDepos.map((d) => _buildChip(kTheme, d, kTheme.colorScheme.surfaceVariant)).toList(),
            ),
            const SizedBox(height: 20),
          ],
          if (allBrands.isNotEmpty) ...[
            _buildSectionTitle(kTheme, "Available Brands"),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: allBrands
                  .map((b) => _buildChip(kTheme, "Brand $b", kTheme.colorScheme.secondaryContainer.withOpacity(0.3)))
                  .toList(),
            ),
            const SizedBox(height: 20),
          ],
          if (item.specificationText?.isNotEmpty == true || item.specificationAttachments != null) ...[
            _buildSectionTitle(kTheme, "Specifications"),
            const SizedBox(height: 8),
            if (item.specificationText?.isNotEmpty == true)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: kTheme.colorScheme.surfaceVariant.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  item.specificationText!,
                  style: kTheme.textTheme.bodyMedium?.copyWith(
                    color: kTheme.colorScheme.onSurface.withOpacity(0.8),
                  ),
                ),
              ),
            if (item.specificationAttachments != null) ...[
              const SizedBox(height: 10),
              InkWell(
                onTap: () {}, // TODO: Open attachment
                child: Row(
                  children: [
                    Icon(Icons.attach_file_rounded, size: 18, color: kTheme.colorScheme.primary),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        "View Attachment: ${item.specificationAttachments}",
                        style: kTheme.textTheme.bodySmall?.copyWith(
                          color: kTheme.colorScheme.primary,
                          fontWeight: FontWeight.bold,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 20),
          ],
          if (item.artworkNeeded == true)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: kTheme.colorScheme.tertiaryContainer.withOpacity(0.5),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: kTheme.colorScheme.tertiary.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Icon(Icons.auto_awesome_outlined, size: 20, color: kTheme.colorScheme.tertiary),
                  const SizedBox(width: 12),
                  Text(
                    "Artwork Needed",
                    style: kTheme.textTheme.labelLarge?.copyWith(
                      color: kTheme.colorScheme.onTertiaryContainer,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildServiceTypeWidget(
    BuildContext context,
    ThemeData kTheme,
    ItemGetList item,
  ) {
    final allBrands = item.brands?.map((e) => e.toString()).toList() ?? [];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: kTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: kTheme.colorScheme.outlineVariant.withOpacity(0.5)),
        boxShadow: [
          BoxShadow(
            color: kTheme.shadowColor.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  item.itemDescription ?? "Unknown Service",
                  style: kTheme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: kTheme.colorScheme.onSurface,
                  ),
                ),
              ),
              _buildSmallBadge(
                kTheme,
                "Qty: ${item.quantity ?? 0}",
                kTheme.colorScheme.secondaryContainer.withOpacity(0.3),
                kTheme.colorScheme.secondary,
              ),
            ],
          ),
          if (allBrands.isNotEmpty) ...[
            const SizedBox(height: 20),
            _buildSectionTitle(kTheme, "Associated Brands"),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: allBrands
                  .map((b) => _buildChip(kTheme, "Brand $b", kTheme.colorScheme.surfaceVariant))
                  .toList(),
            ),
          ],
          if (item.specificationText?.isNotEmpty == true) ...[
            const SizedBox(height: 20),
            _buildSectionTitle(kTheme, "Service Details"),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: kTheme.colorScheme.surfaceVariant.withOpacity(0.3),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                item.specificationText!,
                style: kTheme.textTheme.bodyMedium?.copyWith(
                  color: kTheme.colorScheme.onSurface.withOpacity(0.8),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSectionTitle(ThemeData kTheme, String title) {
    return Text(
      title.toUpperCase(),
      style: kTheme.textTheme.labelSmall?.copyWith(
        color: kTheme.colorScheme.onSurface.withOpacity(0.5),
        fontWeight: FontWeight.bold,
        letterSpacing: 1.2,
      ),
    );
  }

  Widget _buildSmallBadge(
    ThemeData kTheme,
    String text,
    Color bgColor,
    Color textColor,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: kTheme.textTheme.labelSmall?.copyWith(
          color: textColor,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildChip(ThemeData kTheme, String text, Color bgColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        text,
        style: kTheme.textTheme.labelSmall?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }


  Widget _buildMergeSelectionSection(ThemeData kTheme) {
    final mergableActivities =
        myActivities.dataList
            ?.where((e) => e.activityId != widget.activityDet.activityId)
            .toList() ??
        [];

    final isAllSelected =
        selectedActivities.length == mergableActivities.length &&
        mergableActivities.isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: kTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: kTheme.colorScheme.primary.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
            color: kTheme.shadowColor.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Merge Activities",
                    style: kTheme.textTheme.titleMedium?.copyWith(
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
                      selectedActivities = mergableActivities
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
          const SizedBox(height: 16),
          const Divider(height: 1),
          const SizedBox(height: 16),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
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
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? kTheme.colorScheme.primaryContainer.withOpacity(0.2)
                        : kTheme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSelected
                          ? kTheme.colorScheme.primary
                          : kTheme.colorScheme.outlineVariant,
                      width: isSelected ? 1.5 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: isItem
                              ? kTheme.colorScheme.tertiaryContainer.withOpacity(0.3)
                              : kTheme.colorScheme.secondaryContainer.withOpacity(0.3),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          isItem
                              ? Icons.inventory_2_outlined
                              : Icons.miscellaneous_services_outlined,
                          color: isItem ? kTheme.colorScheme.tertiary : kTheme.colorScheme.secondary,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Activity #${activity.activityId}",
                              style: kTheme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                            Text(
                              "$type • ${activity.selectedZones?.first.zoneName ?? 'N/A'}",
                              style: kTheme.textTheme.bodySmall?.copyWith(
                                fontSize: 11,
                                color: kTheme.colorScheme.onSurface.withOpacity(
                                  0.6,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Transform.scale(
                        scale: 0.9,
                        child: Checkbox(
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
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          if (selectedActivities.isNotEmpty) ...[
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  if (widget.onMerge != null) {
                    final ids = selectedActivities
                        .map((e) => e['id'] as num)
                        .toList();
                    widget.onMerge!(ids);
                    setState(() {
                      _isMergeSectionVisible = false;
                    });
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: kTheme.colorScheme.primary,
                  foregroundColor: kTheme.colorScheme.onPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  "Confirm Merge (${selectedActivities.length})",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

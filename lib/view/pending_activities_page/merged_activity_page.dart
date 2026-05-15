import 'package:flutter/material.dart';
import 'package:trade_activity/model/get_all_activity_response_model.dart';
import 'package:trade_activity/res/app_colors.dart';
import 'package:trade_activity/res/app_dimensions.dart';

class MergedActivityPage extends StatelessWidget {
  final String mergeId;
  final DataGetList targetActivity;
  final List<DataGetList> mergedActivities;

  const MergedActivityPage({
    super.key,
    required this.mergeId,
    required this.targetActivity,
    required this.mergedActivities,
  });

  @override
  Widget build(BuildContext context) {
    final kTheme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text("Merged Activity Details"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildMergeIdCard(kTheme),
            const SizedBox(height: 20),
            Text(
              "Target Activity",
              style: kTheme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            _buildActivityBriefCard(targetActivity, kTheme, isTarget: true),
            const SizedBox(height: 20),
            Text(
              "Merged Activities (${mergedActivities.length})",
              style: kTheme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            ...mergedActivities.map((activity) => Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: _buildActivityBriefCard(activity, kTheme),
                )),
          ],
        ),
      ),
    );
  }

  Widget _buildMergeIdCard(ThemeData kTheme) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: kTheme.primaryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: kTheme.primaryColor.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          const Icon(Icons.merge_type, size: 40, color: AppColors.primary),
          const SizedBox(height: 10),
          Text(
            "Merge Successful",
            style: kTheme.textTheme.titleLarge?.copyWith(
              color: kTheme.primaryColor,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            "Merge ID: $mergeId",
            style: kTheme.textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w900,
              letterSpacing: 1.2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActivityBriefCard(DataGetList activity, ThemeData kTheme, {bool isTarget = false}) {
    return Card(
      elevation: isTarget ? 4 : 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: isTarget ? BorderSide(color: kTheme.primaryColor, width: 2) : BorderSide.none,
      ),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Activity #${activity.activityId}",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                if (isTarget)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: kTheme.primaryColor,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text(
                      "TARGET",
                      style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                  ),
              ],
            ),
            const Divider(),
            _buildDetailRow(Icons.location_on, "Zone", activity.selectedZones?.first.zoneName ?? "N/A"),
            _buildDetailRow(Icons.category, "Type", activity.activityDetails?.activityType ?? "N/A"),
            _buildDetailRow(Icons.account_balance_wallet, "Budget", "₹${activity.activityDetails?.budget ?? 0}"),
            _buildDetailRow(Icons.list_alt, "Items", "${activity.itemList?.length ?? 0} items"),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey),
          const SizedBox(width: 8),
          Text("$label: ", style: const TextStyle(color: Colors.grey, fontSize: 13)),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

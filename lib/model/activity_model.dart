import 'package:trade_activity/model/popup_response.dart';
import 'package:trade_activity/model/sales_popup_response.dart';

import 'get_all_activity_response_model.dart';

class ActivityFormModel {
  List<PopupDataList>? zone;
  List<PopupDataList>? state;
  String? city;
  PopupDataList? activityType;
  num? tentativeBudget;
  String? attachmentPath;

  ActivityFormModel({
    this.zone,
    this.state,
    this.city,
    this.activityType,
    this.tentativeBudget,
    this.attachmentPath,
  });

  Map<String, dynamic> toMap() {
    return {
      "zone": zone,
      "state": state,
      "city": city,
      "activityType": activityType,
      "tentativeBudget": tentativeBudget,
      "attachmentPath": attachmentPath,
    };
  }

  factory ActivityFormModel.fromMap(Map<String, dynamic> map) {
    return ActivityFormModel(
      zone: map["city"],
      state: map["state"],
      city: map["city"],
      activityType: map["activityType"],
      tentativeBudget: map["tentativeBudget"],
      attachmentPath: map["attachmentPath"],
    );
  }

  @override
  String toString() {
    return "ActivityFormModel(zones: ${zone?.map((e) => e.dropDownValue).toList()},states: ${state?.map((e) => e.dropDownValue).toList()},city: $city,activityType: ${activityType?.dropDownValue},tentativeBudget: $tentativeBudget,attachmentPath: $attachmentPath)";
  }
}

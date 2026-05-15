class MergeActivityRequestModel {
  num? parentActivityId;
  List<num>? mergeActivityIds;

  MergeActivityRequestModel({this.parentActivityId, this.mergeActivityIds});

  MergeActivityRequestModel.fromJson(dynamic json) {
    parentActivityId = json['parentActivityId'];
    mergeActivityIds = json['mergeActivityIds'] != null ? json['mergeActivityIds'].cast<num>() : [];
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['parentActivityId'] = parentActivityId;
    map['mergeActivityIds'] = mergeActivityIds;
    return map;
  }
}

import '../data/local/hardcode_data.dart';

class GetAllActivityResponseModel {
  GetAllActivityResponseModel({this.result, this.remarks, this.dataList});

  GetAllActivityResponseModel.fromJson(dynamic json) {
    result = json['Result'];
    remarks = json['Remarks'];
    if (json['DataList'] != null) {
      dataList = [];
      json['DataList'].forEach((v) {
        dataList?.add(DataGetList.fromJson(v));
      });
    }
  }
  num? result;
  String? remarks;
  List<DataGetList>? dataList;
  GetAllActivityResponseModel copyWith({
    num? result,
    String? remarks,
    List<DataGetList>? dataList,
  }) => GetAllActivityResponseModel(
    result: result ?? this.result,
    remarks: remarks ?? this.remarks,
    dataList: dataList ?? this.dataList,
  );
  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['Result'] = result;
    map['Remarks'] = remarks;
    if (dataList != null) {
      map['DataList'] = dataList?.map((v) => v.toJson()).toList();
    }
    return map;
  }
}

class DataGetList {
  DataGetList({
    this.activityId,
    this.userId,
    this.activityDetails,
    this.selectedZones,
    this.itemList,
  });

  DataGetList.fromJson(dynamic json) {
    activityId = json['ActivityId'];
    userId = json['UserId'];
    activityDetails = json['ActivityDetails'] != null
        ? ActivityGetDetails.fromJson(json['ActivityDetails'])
        : null;
    if (json['SelectedZones'] != null) {
      selectedZones = [];
      json['SelectedZones'].forEach((v) {
        selectedZones?.add(SelectedZones.fromJson(v));
      });
    }
    if (json['ItemList'] != null) {
      itemList = [];
      json['ItemList'].forEach((v) {
        itemList?.add(ItemGetList.fromJson(v));
      });
    }
  }
  num? activityId;
  num? userId;
  ActivityGetDetails? activityDetails;
  List<SelectedZones>? selectedZones;
  List<ItemGetList>? itemList;
  DataGetList copyWith({
    num? activityId,
    num? userId,
    ActivityGetDetails? activityDetails,
    List<SelectedZones>? selectedZones,
    List<ItemGetList>? itemList,
  }) => DataGetList(
    activityId: activityId ?? this.activityId,
    userId: userId ?? this.userId,
    activityDetails: activityDetails ?? this.activityDetails,
    selectedZones: selectedZones ?? this.selectedZones,
    itemList: itemList ?? this.itemList,
  );
  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['ActivityId'] = activityId;
    map['UserId'] = userId;
    if (activityDetails != null) {
      map['ActivityDetails'] = activityDetails?.toJson();
    }
    if (selectedZones != null) {
      map['SelectedZones'] = selectedZones?.map((v) => v.toJson()).toList();
    }
    if (itemList != null) {
      map['ItemList'] = itemList?.map((v) => v.toJson()).toList();
    }
    return map;
  }
}

class ItemGetList {
  ItemGetList({
    this.itemId,
    this.itemCodeId,
    this.itemCode,
    this.itemDescription,
    this.quantity,
    this.uom,
    this.field1,
    this.depoIds,
    this.deposByState,
  });

  ItemGetList.fromJson(dynamic json) {
    itemId = json['ItemId'];
    itemCodeId = json['ItemCodeId'];
    itemCode = json['ItemCode'];
    itemDescription = json['ItemDescription'];
    quantity = json['Quantity'];
    uom = json['Uom'];
    field1 = json['Field1'];
    depoIds = json['depoIds'] != null ? json['depoIds'].cast<num>() : [];
    if (json['deposByState'] != null) {
      deposByState = [];
      json['deposByState'].forEach((v) {
        deposByState?.add(DeposByState.fromJson(v));
      });
    }
  }
  num? itemId;
  num? itemCodeId;
  String? itemCode;
  String? itemDescription;
  num? quantity;
  String? uom;
  String? field1;
  List<num>? depoIds;
  List<DeposByState>? deposByState;
  ItemGetList copyWith({
    num? itemId,
    num? itemCodeId,
    String? itemCode,
    String? itemDescription,
    num? quantity,
    String? uom,
    String? field1,
    List<num>? depoIds,
    List<DeposByState>? deposByState,
  }) => ItemGetList(
    itemId: itemId ?? this.itemId,
    itemCodeId: itemCodeId ?? this.itemCodeId,
    itemCode: itemCode ?? this.itemCode,
    itemDescription: itemDescription ?? this.itemDescription,
    quantity: quantity ?? this.quantity,
    uom: uom ?? this.uom,
    field1: field1 ?? this.field1,
    depoIds: depoIds ?? this.depoIds,
    deposByState: deposByState ?? this.deposByState,
  );
  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['ItemId'] = itemId;
    map['ItemCodeId'] = itemCodeId;
    map['ItemCode'] = itemCode;
    map['ItemDescription'] = itemDescription;
    map['Quantity'] = quantity;
    map['Uom'] = uom;
    map['Field1'] = field1;
    map['depoIds'] = depoIds;
    if (deposByState != null) {
      map['deposByState'] = deposByState?.map((v) => v.toJson()).toList();
    }
    return map;
  }
}

class DeposByState {
  DeposByState({this.stateId, this.stateName, this.depos});

  DeposByState.fromJson(dynamic json) {
    stateId = json['StateId'];
    stateName = json['StateName'];
    if (json['depos'] != null) {
      depos = [];
      json['depos'].forEach((v) {
        depos?.add(Depos.fromJson(v));
      });
    }
  }
  num? stateId;
  String? stateName;
  List<Depos>? depos;
  DeposByState copyWith({
    num? stateId,
    String? stateName,
    List<Depos>? depos,
  }) => DeposByState(
    stateId: stateId ?? this.stateId,
    stateName: stateName ?? this.stateName,
    depos: depos ?? this.depos,
  );
  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['StateId'] = stateId;
    map['StateName'] = stateName;
    if (depos != null) {
      map['depos'] = depos?.map((v) => v.toJson()).toList();
    }
    return map;
  }
}

class Depos {
  Depos({this.depoId, this.depoName});

  Depos.fromJson(dynamic json) {
    depoId = json['DepoId'];
    depoName = json['DepoName'];
  }
  num? depoId;
  String? depoName;
  Depos copyWith({num? depoId, String? depoName}) =>
      Depos(depoId: depoId ?? this.depoId, depoName: depoName ?? this.depoName);
  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['DepoId'] = depoId;
    map['DepoName'] = depoName;
    return map;
  }
}

class SelectedZones {
  SelectedZones({this.zoneId, this.zoneName, this.states});

  SelectedZones.fromJson(dynamic json) {
    zoneId = json['ZoneId'];
    zoneName = json['ZoneName'];
    if (json['States'] != null) {
      states = [];
      json['States'].forEach((v) {
        states?.add(States.fromJson(v));
      });
    }
  }
  num? zoneId;
  String? zoneName;
  List<States>? states;
  SelectedZones copyWith({
    num? zoneId,
    String? zoneName,
    List<States>? states,
  }) => SelectedZones(
    zoneId: zoneId ?? this.zoneId,
    zoneName: zoneName ?? this.zoneName,
    states: states ?? this.states,
  );
  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['ZoneId'] = zoneId;
    map['ZoneName'] = zoneName;
    if (states != null) {
      map['States'] = states?.map((v) => v.toJson()).toList();
    }
    return map;
  }
}

class States {
  States({this.stateId, this.stateName});

  States.fromJson(dynamic json) {
    stateId = json['StateId'];
    stateName = json['StateName'];
  }
  num? stateId;
  String? stateName;
  States copyWith({num? stateId, String? stateName}) => States(
    stateId: stateId ?? this.stateId,
    stateName: stateName ?? this.stateName,
  );
  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['StateId'] = stateId;
    map['StateName'] = stateName;
    return map;
  }
}

class ActivityGetDetails {
  ActivityGetDetails({
    this.zoneIds,
    this.stateIds,
    this.cityId,
    this.activityType,
    this.budget,
    this.attachmentPath,
    this.field1,
    this.field2,
    this.field3,
  });

  ActivityGetDetails.fromJson(dynamic json) {
    zoneIds = json['zoneIds'] != null ? json['zoneIds'].cast<num>() : [];
    stateIds = json['stateIds'] != null ? json['stateIds'].cast<num>() : [];
    cityId = json['CityId'];
    activityType = json['ActivityType'];
    budget = json['Budget'];
    attachmentPath = json['AttachmentPath'];
    field1 = json['Field1'];
    field2 = json['Field2'];
    field3 = json['Field3'];
  }
  List<num>? zoneIds;
  List<num>? stateIds;
  dynamic cityId;
  String? activityType;
  num? budget;
  String? attachmentPath;
  dynamic field1;
  dynamic field2;
  dynamic field3;
  ActivityGetDetails copyWith({
    List<num>? zoneIds,
    List<num>? stateIds,
    dynamic cityId,
    String? activityType,
    num? budget,
    String? attachmentPath,
    dynamic field1,
    dynamic field2,
    dynamic field3,
  }) => ActivityGetDetails(
    zoneIds: zoneIds ?? this.zoneIds,
    stateIds: stateIds ?? this.stateIds,
    cityId: cityId ?? this.cityId,
    activityType: activityType ?? this.activityType,
    budget: budget ?? this.budget,
    attachmentPath: attachmentPath ?? this.attachmentPath,
    field1: field1 ?? this.field1,
    field2: field2 ?? this.field2,
    field3: field3 ?? this.field3,
  );
  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['zoneIds'] = zoneIds;
    map['stateIds'] = stateIds;
    map['CityId'] = cityId;
    map['ActivityType'] = activityType;
    map['Budget'] = budget;
    map['AttachmentPath'] = attachmentPath;
    map['Field1'] = field1;
    map['Field2'] = field2;
    map['Field3'] = field3;
    return map;
  }
}

final myActivities = GetAllActivityResponseModel.fromJson({
  "Result": 1,
  "Remarks": "Activity fetched successfully",
  "DataList": [
    {
      "ActivityId": 52,
      "UserId": 1,
      "ActivityDetails": {
        "zoneIds": [1],
        "stateIds": [1, 2, 3],
        "CityId": null,
        "ActivityType": "item",
        "Budget": 1234.00,
        "AttachmentPath": "Screenshot 2026-03-18 at 11.48.07 AM.png",
        "Field1": null,
        "Field2": null,
        "Field3": null,
      },
      "SelectedZones": [
        {
          "ZoneId": 1,
          "ZoneName": "South",
          "States": [
            {"StateId": 1, "StateName": "Kerala"},
            {"StateId": 2, "StateName": "TamilNadu"},
            {"StateId": 3, "StateName": "Karnataka"},
          ],
        },
      ],
      "ItemList": [
        {
          "ItemId": 57,
          "ItemCodeId": 1,
          "ItemCode": "47847498",
          "ItemDescription": " Exo Dishwash T-shirt South Hindi",
          "Quantity": 100.00,
          "Uom": "nos",
          "Field1": "",
          "depoIds": [2],
          "deposByState": [
            {
              "StateId": 1,
              "StateName": "Kerala",
              "depos": [
                {"DepoId": 2, "DepoName": "Angamaly"},
              ],
            },
          ],
        },
      ],
    },
  ],
});

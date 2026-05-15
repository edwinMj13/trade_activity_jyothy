class GetAllActivityResponseModel {
  GetAllActivityResponseModel({
    this.result,
    this.remarks,
    this.dataList,
    this.title,
  });

  GetAllActivityResponseModel.fromJson(dynamic json) {
    result = json['result'];
    remarks = json['remarks'];
    if (json['dataList'] != null) {
      dataList = [];
      json['dataList'].forEach((v) {
        dataList?.add(DataGetList.fromJson(v));
      });
    }
  }
  num? result;
  String? remarks;
  String? title;
  List<DataGetList>? dataList;
  GetAllActivityResponseModel copyWith({  num? result,
    String? remarks,
    String? title,
    List<DataGetList>? dataList,
  }) => GetAllActivityResponseModel(  result: result ?? this.result,
    remarks: remarks ?? this.remarks,
    title: title ?? this.title,
    dataList: dataList ?? this.dataList,
  );
  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['result'] = result;
    map['remarks'] = remarks;
    if (dataList != null) {
      map['dataList'] = dataList?.map((v) => v.toJson()).toList();
    }
    return map;
  }

}

class DataGetList {
  DataGetList({
    this.activityId,
    this.userId,
    this.status,
    this.activityDetails,
    this.selectedZones,
    this.itemList,});

  DataGetList.fromJson(dynamic json) {
    activityId = json['activityId'];
    userId = json['userId'];
    status = json['status'];
    activityDetails = json['activityDetails'] != null ? ActivityGetDetails.fromJson(json['activityDetails']) : null;
    if (json['selectedZones'] != null) {
      selectedZones = [];
      json['selectedZones'].forEach((v) {
        selectedZones?.add(SelectedZones.fromJson(v));
      });
    }
    if (json['itemList'] != null) {
      itemList = [];
      json['itemList'].forEach((v) {
        itemList?.add(ItemGetList.fromJson(v));
      });
    }
  }
  num? activityId;
  num? userId;
  String? status;
  ActivityGetDetails? activityDetails;
  List<SelectedZones>? selectedZones;
  List<ItemGetList>? itemList;
  DataGetList copyWith({  num? activityId,
    num? userId,
    ActivityGetDetails? activityDetails,
    List<SelectedZones>? selectedZones,
    List<ItemGetList>? itemList,
  }) => DataGetList(  activityId: activityId ?? this.activityId,
    userId: userId ?? this.userId,
    activityDetails: activityDetails ?? this.activityDetails,
    selectedZones: selectedZones ?? this.selectedZones,
    itemList: itemList ?? this.itemList,
  );
  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['activityId'] = activityId;
    map['userId'] = userId;
    map['status'] = status;
    if (activityDetails != null) {
      map['activityDetails'] = activityDetails?.toJson();
    }
    if (selectedZones != null) {
      map['selectedZones'] = selectedZones?.map((v) => v.toJson()).toList();
    }
    if (itemList != null) {
      map['itemList'] = itemList?.map((v) => v.toJson()).toList();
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
    this.brands,
    this.specificationText,
    this.specificationAttachments,
    this.artworkNeeded,
    this.multipleArtworkNeeded,
    this.deposByState,});

  ItemGetList.fromJson(dynamic json) {
    itemId = json['itemId'];
    itemCodeId = json['itemCodeId'];
    itemCode = json['itemCode'];
    itemDescription = json['itemDescription'];
    quantity = json['quantity'];
    uom = json['uom'];
    field1 = json['field1'];
    depoIds = json['depoIds'] != null ? json['depoIds'].cast<num>() : [];
    brands = json['brands'] != null ? json['brands'].cast<num>() : [];
    specificationText = json['specificationText'];
    specificationAttachments = json['specificationAttachments'];
    artworkNeeded = json['artworkNeeded'];
    multipleArtworkNeeded = json['multipleArtworkNeeded'];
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
  dynamic field1;
  List<num>? depoIds;
  List<num>? brands;
  dynamic specificationText;
  dynamic specificationAttachments;
  bool? artworkNeeded;
  dynamic multipleArtworkNeeded;
  List<DeposByState>? deposByState;
  ItemGetList copyWith({  num? itemId,
    num? itemCodeId,
    String? itemCode,
    String? itemDescription,
    num? quantity,
    String? uom,
    dynamic field1,
    List<num>? depoIds,
    List<num>? brands,
    dynamic specificationText,
    dynamic specificationAttachments,
    bool? artworkNeeded,
    dynamic multipleArtworkNeeded,
    List<DeposByState>? deposByState,
  }) => ItemGetList(  itemId: itemId ?? this.itemId,
    itemCodeId: itemCodeId ?? this.itemCodeId,
    itemCode: itemCode ?? this.itemCode,
    itemDescription: itemDescription ?? this.itemDescription,
    quantity: quantity ?? this.quantity,
    uom: uom ?? this.uom,
    field1: field1 ?? this.field1,
    depoIds: depoIds ?? this.depoIds,
    brands: brands ?? this.brands,
    specificationText: specificationText ?? this.specificationText,
    specificationAttachments: specificationAttachments ?? this.specificationAttachments,
    artworkNeeded: artworkNeeded ?? this.artworkNeeded,
    multipleArtworkNeeded: multipleArtworkNeeded ?? this.multipleArtworkNeeded,
    deposByState: deposByState ?? this.deposByState,
  );
  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['itemId'] = itemId;
    map['itemCodeId'] = itemCodeId;
    map['itemCode'] = itemCode;
    map['itemDescription'] = itemDescription;
    map['quantity'] = quantity;
    map['uom'] = uom;
    map['field1'] = field1;
    map['depoIds'] = depoIds;
    map['brands'] = brands;
    map['specificationText'] = specificationText;
    map['specificationAttachments'] = specificationAttachments;
    map['artworkNeeded'] = artworkNeeded;
    map['multipleArtworkNeeded'] = multipleArtworkNeeded;
    if (deposByState != null) {
      map['deposByState'] = deposByState?.map((v) => v.toJson()).toList();
    }
    return map;
  }

}

class DeposByState {
  DeposByState({
    this.stateId,
    this.stateName,
    this.depos,});

  DeposByState.fromJson(dynamic json) {
    stateId = json['stateId'];
    stateName = json['stateName'];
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
  DeposByState copyWith({  num? stateId,
    String? stateName,
    List<Depos>? depos,
  }) => DeposByState(  stateId: stateId ?? this.stateId,
    stateName: stateName ?? this.stateName,
    depos: depos ?? this.depos,
  );
  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['stateId'] = stateId;
    map['stateName'] = stateName;
    if (depos != null) {
      map['depos'] = depos?.map((v) => v.toJson()).toList();
    }
    return map;
  }

}

class Depos {
  Depos({
    this.depoId,
    this.depoName,});

  Depos.fromJson(dynamic json) {
    depoId = json['depoId'];
    depoName = json['depoName'];
  }
  num? depoId;
  String? depoName;
  Depos copyWith({  num? depoId,
    String? depoName,
  }) => Depos(  depoId: depoId ?? this.depoId,
    depoName: depoName ?? this.depoName,
  );
  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['depoId'] = depoId;
    map['depoName'] = depoName;
    return map;
  }

}

class SelectedZones {
  SelectedZones({
    this.zoneId,
    this.zoneName,
    this.states,});

  SelectedZones.fromJson(dynamic json) {
    zoneId = json['zoneId'];
    zoneName = json['zoneName'];
    if (json['states'] != null) {
      states = [];
      json['states'].forEach((v) {
        states?.add(States.fromJson(v));
      });
    }
  }
  num? zoneId;
  String? zoneName;
  List<States>? states;
  SelectedZones copyWith({  num? zoneId,
    String? zoneName,
    List<States>? states,
  }) => SelectedZones(  zoneId: zoneId ?? this.zoneId,
    zoneName: zoneName ?? this.zoneName,
    states: states ?? this.states,
  );
  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['zoneId'] = zoneId;
    map['zoneName'] = zoneName;
    if (states != null) {
      map['states'] = states?.map((v) => v.toJson()).toList();
    }
    return map;
  }
  @override
  String toString() {
    return 'SelectedZones('
        'zoneId: $zoneId, '
        'zoneName: $zoneName, '
        'states: ${states?.map((e) => e.toString()).toList()}'
        ')';
  }

}

class States {
  States({
    this.stateId,
    this.stateName,});

  States.fromJson(dynamic json) {
    stateId = json['stateId'];
    stateName = json['stateName'];
  }
  num? stateId;
  String? stateName;
  States copyWith({  num? stateId,
    String? stateName,
  }) => States(  stateId: stateId ?? this.stateId,
    stateName: stateName ?? this.stateName,
  );
  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['stateId'] = stateId;
    map['stateName'] = stateName;
    return map;
  }
  @override
  String toString() {
    return 'States(stateId: $stateId, stateName: $stateName)';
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
    this.field3,});

  ActivityGetDetails.fromJson(dynamic json) {
    zoneIds = json['zoneIds'] != null ? json['zoneIds'].cast<num>() : [];
    stateIds = json['stateIds'] != null ? json['stateIds'].cast<num>() : [];
    cityId = json['cityId'];
    activityType = json['activityType'];
    budget = json['budget'];
    attachmentPath = json['attachmentPath'];
    field1 = json['field1'];
    field2 = json['field2'];
    field3 = json['field3'];
  }
  List<num>? zoneIds;
  List<num>? stateIds;
  dynamic cityId;
  String? activityType;
  num? budget;
  String? attachmentPath;
  String? field1;
  dynamic field2;
  dynamic field3;
  ActivityGetDetails copyWith({  List<num>? zoneIds,
    List<num>? stateIds,
    dynamic cityId,
    String? activityType,
    num? budget,
    String? attachmentPath,
    String? field1,
    dynamic field2,
    dynamic field3,
  }) => ActivityGetDetails(  zoneIds: zoneIds ?? this.zoneIds,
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
    map['cityId'] = cityId;
    map['activityType'] = activityType;
    map['budget'] = budget;
    map['attachmentPath'] = attachmentPath;
    map['field1'] = field1;
    map['field2'] = field2;
    map['field3'] = field3;
    return map;
  }

}

final myActivities = GetAllActivityResponseModel.fromJson({
  "result": 1,
  "remarks": "Activity fetched successfully",
  "dataList": [
    {
      "activityId": 67,
      "userId": 1,
      "status": "Pending",
      "activityDetails": {
        "zoneIds": [
          1,
          2
        ],
        "stateIds": [
          1,
          4
        ],
        "cityId": 10,
        "activityType": "item",
        "budget": 5000.00,
        "attachmentPath": "/uploads/test.pdf",
        "field1": "Sample Note",
        "field2": null,
        "field3": null
      },
      "selectedZones": [
        {
          "zoneId": 1,
          "zoneName": "South",
          "states": [
            {
              "stateId": 1,
              "stateName": "Kerala"
            }
          ]
        },
        {
          "zoneId": 2,
          "zoneName": "North",
          "states": [
            {
              "stateId": 4,
              "stateName": "Telangana"
            }
          ]
        }
      ],
      "itemList": [
        {
          "itemId": 83,
          "itemCodeId": 2,
          "itemCode": "17847498",
          "itemDescription": "T-Shirt Printing",
          "quantity": 100.00,
          "uom": "PCS",
          "field1": null,
          "depoIds": [
            1,
            2
          ],
          "brands": [
            1,
            2
          ],
          "specificationText": null,
          "specificationAttachments": null,
          "artworkNeeded": true,
          "multipleArtworkNeeded": null,
          "deposByState": [
            {
              "stateId": 1,
              "stateName": "Kerala",
              "depos": [
                {
                  "depoId": 1,
                  "depoName": "Kochi"
                },
                {
                  "depoId": 2,
                  "depoName": "Angamaly"
                }
              ]
            }
          ]
        }
      ]
    },
    {
      "activityId": 66,
      "userId": 1,
      "status": "Pending",
      "activityDetails": {
        "zoneIds": [
          1,
          2
        ],
        "stateIds": [
          1,
          4
        ],
        "cityId": 10,
        "activityType": "item",
        "budget": 5000.00,
        "attachmentPath": "/uploads/test.pdf",
        "field1": "Sample Note",
        "field2": null,
        "field3": null
      },
      "selectedZones": [
        {
          "zoneId": 1,
          "zoneName": "South",
          "states": [
            {
              "stateId": 1,
              "stateName": "Kerala"
            }
          ]
        },
        {
          "zoneId": 2,
          "zoneName": "North",
          "states": [
            {
              "stateId": 4,
              "stateName": "Telangana"
            }
          ]
        }
      ],
      "itemList": [
        {
          "itemId": 82,
          "itemCodeId": 2,
          "itemCode": "17847498",
          "itemDescription": "T-Shirt Printing",
          "quantity": 100.00,
          "uom": "PCS",
          "field1": null,
          "depoIds": [
            1,
            2
          ],
          "brands": [
            1,
            2
          ],
          "specificationText": null,
          "specificationAttachments": null,
          "artworkNeeded": true,
          "multipleArtworkNeeded": null,
          "deposByState": [
            {
              "stateId": 1,
              "stateName": "Kerala",
              "depos": [
                {
                  "depoId": 1,
                  "depoName": "Kochi"
                },
                {
                  "depoId": 2,
                  "depoName": "Angamaly"
                }
              ]
            }
          ]
        }
      ]
    },
    {
      "activityId": 50,
      "userId": 1,
      "status": "Pending",
      "activityDetails": {
        "zoneIds": [
          1,
          2
        ],
        "stateIds": [
          1,
          4
        ],
        "cityId": 10,
        "activityType": "service",
        "budget": 350.00,
        "attachmentPath": "/uploads/test.pdf",
        "field1": "Sample Note",
        "field2": null,
        "field3": null
      },
      "selectedZones": [
        {
          "zoneId": 1,
          "zoneName": "South",
          "states": [
            {
              "stateId": 1,
              "stateName": "Kerala"
            }
          ]
        },
        {
          "zoneId": 2,
          "zoneName": "North",
          "states": [
            {
              "stateId": 4,
              "stateName": "Telangana"
            }
          ]
        }
      ],
      "itemList": [
        {
          "itemId": 82,
          "itemCodeId": 0,
          "itemCode": "",
          "itemDescription": "T-Shirt Printing",
          "quantity": 100.00,
          "uom": "",
          "field1": null,
          "depoIds": [],
          "brands": [
            1,
            2
          ],
          "specificationText": null,
          "specificationAttachments": null,
          "artworkNeeded": false,
          "multipleArtworkNeeded": null,
          "deposByState": []
        }
      ]
    }
  ]
});
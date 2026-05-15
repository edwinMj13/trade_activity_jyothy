class CreateActivityRequestModel {
  CreateActivityRequestModel({
      this.activityId,
      this.activityDetails, 
      this.itemList,});

  CreateActivityRequestModel.fromJson(dynamic json) {
    activityId = json['activityId'];
    activityDetails = json['activityDetails'] != null ? ActivityDetails.fromJson(json['activityDetails']) : null;
    if (json['itemList'] != null) {
      itemList = [];
      json['itemList'].forEach((v) {
        itemList?.add(ItemList.fromJson(v));
      });
    }
  }
  num? activityId;
  ActivityDetails? activityDetails;
  List<ItemList>? itemList;
CreateActivityRequestModel copyWith({  num? activityId,
  ActivityDetails? activityDetails,
  List<ItemList>? itemList,
}) => CreateActivityRequestModel(  activityId: activityId ?? this.activityId,
  activityDetails: activityDetails ?? this.activityDetails,
  itemList: itemList ?? this.itemList,
);
  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['activityId'] = activityId;
    if (activityDetails != null) {
      map['activityDetails'] = activityDetails?.toJson();
    }
    if (itemList != null) {
      map['itemList'] = itemList?.map((v) => v.toJson()).toList();
    }
    return map;
  }
@override
  String toString() {
    // TODO: implement toString
    return "CreateActivityRequestModel(activityId: $activityId, activityDetails: $activityDetails, itemList: $itemList)";
  }
}
// "brands": [1,2],
// "specificationText": "igvhabx a  ",
// "specificationAttach": ["",""],
// "artworkNeeded": true,
// "multipleArtworkNeeded": true,
class ItemList {
  ItemList({
      this.itemCodeId, 
      this.itemDescription, 
      this.quantity, 
      this.uom, 
      this.depoIds, 
      this.brands,
      this.specificationText,
      this.specificationAttachments,
      this.artworkNeeded,
      this.multipleArtworkNeeded,
  });

  ItemList.fromJson(dynamic json) {
    itemCodeId = json['itemCodeId'];
    itemDescription = json['itemDescription'];
    quantity = json['quantity'];
    uom = json['uom'];
    depoIds = json['depoIds'] != null ? json['depoIds'].cast<num>() : [];
    brands = json['brands'];
    specificationText = json['specificationText'];
    specificationAttachments = json['specificationAttachments'];
    artworkNeeded = json['artworkNeeded'];
    multipleArtworkNeeded = json['multipleArtworkNeeded'];
  }
  num? itemCodeId;
  String? itemDescription;
  num? quantity;
  String? uom;
  List<num>? depoIds;
  List<num>? brands;
  String? specificationText;
  List<dynamic>? specificationAttachments;
  bool? artworkNeeded;
  bool? multipleArtworkNeeded;

  ItemList copyWith({  num? itemCodeId,
  String? itemDescription,
  num? quantity,
  String? uom,
  List<num>? depoIds,
    List<num>? brands,
    String? specificationText,
    List<String>? specificationAttachments,
    bool? artworkNeeded,
    bool? multipleArtworkNeeded,
}) => ItemList(  itemCodeId: itemCodeId ?? this.itemCodeId,
  itemDescription: itemDescription ?? this.itemDescription,
  quantity: quantity ?? this.quantity,
  uom: uom ?? this.uom,
  depoIds: depoIds ?? this.depoIds,
    brands: brands ?? this.brands,
    specificationText: specificationText ?? this.specificationText,
    specificationAttachments: specificationAttachments ?? this.specificationAttachments,
    artworkNeeded: artworkNeeded ?? this.artworkNeeded,
    multipleArtworkNeeded: multipleArtworkNeeded ?? this.multipleArtworkNeeded,
);
  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['itemCodeId'] = itemCodeId;
    map['itemDescription'] = itemDescription;
    map['quantity'] = quantity;
    map['uom'] = uom;
    map['depoIds'] = depoIds;
    map['brands'] = brands;
    map['specificationText'] = specificationText;
    map['specificationAttachments'] = specificationAttachments;
    map['artworkNeeded'] = artworkNeeded;
    map['multipleArtworkNeeded'] = multipleArtworkNeeded;
    return map;
  }

  @override
  String toString() {
    // TODO: implement toString
    return "ItemList(itemCodeId: $itemCodeId, itemDescription: $itemDescription, quantity: $quantity, uom: $uom, depoIds: $depoIds, brands: $brands, specificationText: $specificationText, specificationAttachments: ${specificationAttachments?.map((element)=>element.substring(0,10)).toList()}, artworkNeeded: $artworkNeeded, multipleArtworkNeeded: $multipleArtworkNeeded)";
  }

}

class ActivityDetails {
  ActivityDetails({
      this.activityId,
      this.zoneIds, 
      this.stateIds, 
      this.activityType, 
      this.city, 
      this.budget, 
      this.attachmentPath,});

  ActivityDetails.fromJson(dynamic json) {
    activityId = json['activityId'];
    zoneIds = json['zoneIds'] != null ? json['zoneIds'].cast<num>() : [];
    stateIds = json['stateIds'] != null ? json['stateIds'].cast<num>() : [];
    activityType = json['activityType'];
    city = json['city'];
    budget = json['budget'];
    attachmentPath = json['attachmentPath'];
  }
  num? activityId;
  List<num>? zoneIds;
  List<num>? stateIds;
  String? activityType;
  String? city;
  num? budget;
  List<String>? attachmentPath;
ActivityDetails copyWith({  num? activityId,
  List<num>? zoneIds,
  List<num>? stateIds,
  String? activityType,
  String? city,
  num? budget,
  List<String>? attachmentPath,
}) => ActivityDetails(  activityId: activityId ?? this.activityId,
  zoneIds: zoneIds ?? this.zoneIds,
  stateIds: stateIds ?? this.stateIds,
  activityType: activityType ?? this.activityType,
  city: city ?? this.city,
  budget: budget ?? this.budget,
  attachmentPath: attachmentPath ?? this.attachmentPath,
);
  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['activityId'] = activityId;
    map['zoneIds'] = zoneIds;
    map['stateIds'] = stateIds;
    map['activityType'] = activityType;
    map['city'] = city;
    map['budget'] = budget;
    map['attachmentPath'] = attachmentPath;
    return map;
  }
@override
  String toString() {
    // TODO: implement toString
    return "ActivityDetails(activityId: $activityId, zoneIds: $zoneIds, stateIds: $stateIds, activityType: $activityType, city: $city, budget: $budget, attachmentPath: ${attachmentPath?.map((element)=>element.substring(0,10)).toList()})";
  }
}

final dummyCreateActivityRequest = CreateActivityRequestModel.fromJson({
  "activityDetails": {
    "zoneIds": [7],
    "stateIds": [3],
    "activityType": "Item",
    "city": "Ernakulam",
    "budget": 5000.0,
    "attachmentPath": ["/uploads/activity_final.jpg",""]
  },
  "itemList": [
    {
      "itemCodeId": 4,
      "itemDescription": "skjfskfsf",
      "quantity": 100,
      "uom": "units",
      "depoIds": [2],
      "brands": [1,2],
      "specificationText": "igvhabx a  ",
      "specificationAttachments": ["",""],
      "artworkNeeded": true,
      "multipleArtworkNeeded": true,
    },
    {
      "itemCodeId": 1,
      "itemDescription": "skjfskfsf",
      "quantity": 100,
      "uom": "units",
      "depoIds": [2],
      "brands": [1,2],
      "specificationText": "igvhabx a  ",
      "specificationAttachments": ["",""],
      "artworkNeeded": true,
      "multipleArtworkNeeded": true,
    }
  ]
});
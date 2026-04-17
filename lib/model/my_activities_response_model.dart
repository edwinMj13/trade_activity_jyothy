import '../data/local/hardcode_data.dart';

class MyActivitiesResponseModel {
  MyActivitiesResponseModel({this.result, this.myActivityList});

  MyActivitiesResponseModel.fromJson(dynamic json) {
    result = json['Result'];
    if (json['myActivityList'] != null) {
      myActivityList = [];
      json['myActivityList'].forEach((v) {
        myActivityList?.add(MyActivityList.fromJson(v));
      });
    }
  }

  num? result;
  List<MyActivityList>? myActivityList;
  int get getTotalMyActivities => myActivityList?.length ?? 0;

  MyActivitiesResponseModel copyWith({
    num? result,
    List<MyActivityList>? myActivityList,
  }) => MyActivitiesResponseModel(
    result: result ?? this.result,
    myActivityList: myActivityList ?? this.myActivityList,
  );

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['Result'] = result;
    if (myActivityList != null) {
      map['myActivityList'] = myActivityList?.map((v) => v.toJson()).toList();
    }
    return map;
  }
}

class MyActivityList {
  MyActivityList({
    this.zone,
    this.state,
    this.city,
    this.type,
    this.budget,
    this.itemListDetails,
  });

  MyActivityList.fromJson(dynamic json) {
    zone = json['zone'];
    state = json['state'];
    city = json['city'];
    type = json['type'];
    budget = json['budget'];
    if (json['itemListDetails'] != null) {
      itemListDetails = [];
      json['itemListDetails'].forEach((v) {
        itemListDetails?.add(ItemListDetails.fromJson(v));
      });
    }
  }

  String? zone;
  String? state;
  String? city;
  String? type;
  String? budget;
  List<ItemListDetails>? itemListDetails;

  MyActivityList copyWith({
    String? zone,
    String? state,
    String? city,
    String? type,
    String? budget,
    List<ItemListDetails>? itemListDetails,
  }) => MyActivityList(
    zone: zone ?? this.zone,
    state: state ?? this.state,
    city: city ?? this.city,
    type: type ?? this.type,
    budget: budget ?? this.budget,
    itemListDetails: itemListDetails ?? this.itemListDetails,
  );

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['zone'] = zone;
    map['state'] = state;
    map['city'] = city;
    map['type'] = type;
    map['budget'] = budget;
    if (itemListDetails != null) {
      map['itemListDetails'] = itemListDetails?.map((v) => v.toJson()).toList();
    }
    return map;
  }
}

class ItemListDetails {
  ItemListDetails({
    this.popupOne,
    this.popupTwo,
    this.popupLocation,
    this.quantity,
    this.uom,
  });

  ItemListDetails.fromJson(dynamic json) {
    popupOne = json['popupOne'];
    popupTwo = json['popupTwo'];
    popupLocation = json['popupLocation'];
    quantity = json['quantity'];
    uom = json['uom'];
  }

  String? popupOne;
  String? popupTwo;
  String? popupLocation;
  String? quantity;
  String? uom;

  ItemListDetails copyWith({
    String? popupOne,
    String? popupTwo,
    String? popupLocation,
    String? quantity,
    String? uom,
  }) => ItemListDetails(
    popupOne: popupOne ?? this.popupOne,
    popupTwo: popupTwo ?? this.popupTwo,
    popupLocation: popupLocation ?? this.popupLocation,
    quantity: quantity ?? this.quantity,
    uom: uom ?? this.uom,
  );

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['popupOne'] = popupOne;
    map['popupTwo'] = popupTwo;
    map['popupLocation'] = popupLocation;
    map['quantity'] = quantity;
    map['uom'] = uom;
    return map;
  }
}

// final myActivities = MyActivitiesResponseModel.fromJson(
//   HardcodeData.activityList,
// );

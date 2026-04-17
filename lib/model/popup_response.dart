import '../data/local/hardcode_data.dart';

class PopupResponse {
  num? result;
  String? remarks;
  List<PopupDataList>? dataList;

  PopupResponse({
    this.result,
    this.remarks,
    this.dataList,
  });

  factory PopupResponse.fromMap(Map<String, dynamic> map) {
    return PopupResponse(
      result: map['Result'],
      remarks: map['Remarks'],
      dataList: (map['dataList'] as List?)
          ?.map((e) => PopupDataList.fromMap(e))
          .toList(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "Result": result,
      "Remarks": remarks,
      "dataList": dataList?.map((e) => e.toMap()).toList(),
    };
  }

  PopupResponse copyWith({
    num? result,
    String? remarks,
    List<PopupDataList>? dataList,
  }) {
    return PopupResponse(
      result: result ?? this.result,
      remarks: remarks ?? this.remarks,
      dataList: dataList ?? this.dataList,
    );
  }
}

class PopupDataList {
  int? dropDownId;
  String? dropDownValue;
  String? field1;
  int? parentId;
  String? description;

  PopupDataList({
    this.dropDownId,
    this.dropDownValue,
    this.field1,
    this.parentId,
    this.description,
  });

  factory PopupDataList.fromMap(Map<String, dynamic> map) {
    return PopupDataList(
      dropDownId: map['DropDownId']?.toInt(),
      dropDownValue: map['DropDownValue'],
      field1: map['Field1'],
      parentId: map['ParentId']?.toInt(),
      description: map['Description'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "DropDownId": dropDownId,
      "DropDownValue": dropDownValue,
      "Field1": field1,
      "ParentId": parentId,
      "Description": description,
    };
  }

  PopupDataList copyWith({
    int? dropDownId,
    String? dropDownValue,
    String? field1,
    int? parentId,
    String? description,
  }) {
    return PopupDataList(
      dropDownId: dropDownId ?? this.dropDownId,
      dropDownValue: dropDownValue ?? this.dropDownValue,
      field1: field1 ?? this.field1,
      parentId: parentId ?? this.parentId,
      description: description ?? this.description,
    );
  }

  @override
  String toString() {
    return "PopupDataList(id: $dropDownId, value: $dropDownValue)";
  }
}

final itemCodeDummyResponse = PopupResponse.fromMap({
  "Result": 1,
  "Remarks": "Item codes fetched successfully",
  "dataList": [
    {"DropDownId": 1, "DropDownValue": "47847498", "Field1": "", "ParentId": 0},
    {"DropDownId": 2, "DropDownValue": "17847498", "Field1": "", "ParentId": 0},
    {"DropDownId": 3, "DropDownValue": "67847498", "Field1": "", "ParentId": 0},
    {"DropDownId": 4, "DropDownValue": "77847498", "Field1": "", "ParentId": 0},
    {"DropDownId": 5, "DropDownValue": "27847498", "Field1": "", "ParentId": 0},
    {"DropDownId": 6, "DropDownValue": "37847498", "Field1": "", "ParentId": 0},
    {"DropDownId": 7, "DropDownValue": "87847498", "Field1": "", "ParentId": 0},
    {"DropDownId": 8, "DropDownValue": "97847498", "Field1": "", "ParentId": 0},
    {"DropDownId": 9, "DropDownValue": "11847498", "Field1": "", "ParentId": 0},
    {
      "DropDownId": 10,
      "DropDownValue": "21847498",
      "Field1": "",
      "ParentId": 0,
    },
    {
      "DropDownId": 11,
      "DropDownValue": "31847498",
      "Field1": "",
      "ParentId": 0,
    },
    {
      "DropDownId": 12,
      "DropDownValue": "41847498",
      "Field1": "",
      "ParentId": 0,
    },
    {
      "DropDownId": 13,
      "DropDownValue": "51847498",
      "Field1": "",
      "ParentId": 0,
    },
  ],
});

final itemDescriptionDummyResponse = PopupResponse.fromMap({
  "Result": 1,
  "Remarks": "Item descriptions fetched successfully",
  "dataList": [
    {
      "DropDownId": 1,
      "DropDownValue": "Exo Dishwash T-shirt South Hindi",
      "Field1": "nos",
      "ParentId": 0,
    },
    {
      "DropDownId": 2,
      "DropDownValue": "Pril Dishwash T-shirt South Marathi",
      "Field1": "nos",
      "ParentId": 0,
    },
    {
      "DropDownId": 3,
      "DropDownValue": "Ujala T-shirt South Malayalam",
      "Field1": "nos",
      "ParentId": 0,
    },
    {
      "DropDownId": 4,
      "DropDownValue": "Exo Branded Cap",
      "Field1": "nos",
      "ParentId": 0,
    },
    {
      "DropDownId": 5,
      "DropDownValue": "Pril Promotional Cap",
      "Field1": "nos",
      "ParentId": 0,
    },
    {
      "DropDownId": 6,
      "DropDownValue": "Exo Flex Banner",
      "Field1": "ft",
      "ParentId": 0,
    },
    {
      "DropDownId": 7,
      "DropDownValue": "Pril Shop Banner",
      "Field1": "ft",
      "ParentId": 0,
    },
    {
      "DropDownId": 8,
      "DropDownValue": "Product Display Stand",
      "Field1": "nos",
      "ParentId": 0,
    },
    {
      "DropDownId": 9,
      "DropDownValue": "Shelf Strip Branding",
      "Field1": "mtr",
      "ParentId": 0,
    },
    {
      "DropDownId": 10,
      "DropDownValue": "Canopy Tent Branding",
      "Field1": "set",
      "ParentId": 0,
    },
    {
      "DropDownId": 11,
      "DropDownValue": "Branded Table Cover",
      "Field1": "nos",
      "ParentId": 0,
    },
    {
      "DropDownId": 12,
      "DropDownValue": "Branded Water Bottle",
      "Field1": "nos",
      "ParentId": 0,
    },
    {
      "DropDownId": 13,
      "DropDownValue": "Carry Bag Branding",
      "Field1": "nos",
      "ParentId": 0,
    },
  ],
});

final itemDepoDummyResponse = PopupResponse.fromMap({
  "Result": 1,
  "Remarks": "Locations fetched successfully",
  "dataList": [
    {"DropDownId": 1, "DropDownValue": "Anderi", "Field1": "", "ParentId": 0},
    {"DropDownId": 2, "DropDownValue": "Angamaly", "Field1": "", "ParentId": 0},
    {
      "DropDownId": 3,
      "DropDownValue": "Royapetta",
      "Field1": "",
      "ParentId": 0,
    },
    {"DropDownId": 4, "DropDownValue": "Kodanad", "Field1": "", "ParentId": 0},
  ],
});

final zonesDummyResponse = PopupResponse.fromMap({
  "Result": 1,
  "Remarks": "Zones fetched successfully",
  "dataList": [
    {"DropDownId": 1, "DropDownValue": "South", "Field1": "", "ParentId": 0},
    {"DropDownId": 2, "DropDownValue": "North", "Field1": "", "ParentId": 0},
    {"DropDownId": 3, "DropDownValue": "East", "Field1": "", "ParentId": 0},
    {"DropDownId": 4, "DropDownValue": "West", "Field1": "", "ParentId": 0},
  ],
});

final actTypeDummyResponse = PopupResponse.fromMap({
  "Result": 1,
  "Remarks": "Activity types fetched successfully",
  "dataList": [
    {"DropDownId": 1, "DropDownValue": "Item", "Field1": "", "ParentId": 0,"Description": "",},
    {"DropDownId": 2, "DropDownValue": "Service", "Field1": "", "ParentId": 0,"Description": "",},
  ],
});

final statesDummyResponse = PopupResponse.fromMap({
  "Result": 1,
  "Remarks": "Dropdown data fetched successfully",
  "dataList": [
    {
      "DropDownId": 1,
      "DropDownValue": "Kerala",
      "ParentId": 1,
      "Field1": "",
      "Description": "",
    },
    {
      "DropDownId": 2,
      "DropDownValue": "TamilNadu",
      "ParentId": 1,
      "Field1": "",
      "Description": "",
    },
    {
      "DropDownId": 3,
      "DropDownValue": "Karnataka",
      "ParentId": 1,
      "Field1": "",
      "Description": "",
    },
  ],
});

class SalesDropDownResponse {
  int? result;
  String? remarks;
  String? fetchdate;
  List<SalesDropDownList>? salesDropDownList;

  SalesDropDownResponse(
      {this.result, this.remarks, this.fetchdate, this.salesDropDownList});

  SalesDropDownResponse.fromJson(Map<String, dynamic> json) {
    result = json['Result'];
    remarks = json['Remarks'];
    fetchdate = json['Fetchdate'];
    if (json['SalesDropDownList'] != null) {
      salesDropDownList = <SalesDropDownList>[];
      json['SalesDropDownList'].forEach((v) {
        salesDropDownList!.add(SalesDropDownList.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['Result'] = result;
    data['Remarks'] = remarks;
    data['Fetchdate'] = fetchdate;
    if (salesDropDownList != null) {
      data['SalesDropDownList'] =
          salesDropDownList!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class SalesDropDownList {
  int? dropDownId;
  int? result;
  String? dropDownValue;
  String? field1;

  SalesDropDownList({this.dropDownId, this.result, this.dropDownValue,this.field1});

  SalesDropDownList.fromJson(Map<String, dynamic> json) {
    dropDownId = json['DropDownId'];
    result = json['Result'];
    dropDownValue = json['DropDownValue'];
    field1 = json['Field1'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['DropDownId'] = dropDownId;
    data['Result'] = result;
    data['DropDownValue'] = dropDownValue;
    data['Field1'] = field1;
    return data;
  }

  @override
  String toString() {
    // TODO: implement toString
    return "SalesDropDownList(dropDownId: $dropDownId, result: $result, dropDownValue: $dropDownValue,  Field1: $field1)";
  }
}
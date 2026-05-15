class VerifyOtpResponseModel {
  int? result;
  String? remarks;
  String? fetchdate;
  List<TradeMarketingDetails>? tradeMarketingDetails;

  VerifyOtpResponseModel({
    this.result,
    this.remarks,
    this.fetchdate,
    this.tradeMarketingDetails,
  });

  VerifyOtpResponseModel.fromJson(Map<String, dynamic> json) {
    result = json['Result'];
    remarks = json['Remarks'];
    fetchdate = json['Fetchdate'];
    if (json['TradeMarketingDetails'] != null) {
      tradeMarketingDetails = <TradeMarketingDetails>[];
      json['TradeMarketingDetails'].forEach((v) {
        tradeMarketingDetails!.add(TradeMarketingDetails.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['Result'] = result;
    data['Remarks'] = remarks;
    data['Fetchdate'] = fetchdate;
    if (tradeMarketingDetails != null) {
      data['TradeMarketingDetails'] =
          tradeMarketingDetails!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class TradeMarketingDetails {
  int? tradeMarketingUserId;
  int? result;
  String? tradeMarketingUserName;
  String? dOB;
  String? mobileNo;
  String? userAddress;
  int? pinCode;
  double? latitude;
  double? longitude;
  String? userRole;
  int? userRoleId;
  bool? active;
  String? email;
  String? fCMID;
  String? atrributes1;
  String? atrributes2;
  String? atrributes3;
  String? atrributes4;
  String? atrributes5;
  String? atrributes6;
  String? atrributes7;
  String? atrributes8;
  String? atrributes9;
  String? atrributes10;

  TradeMarketingDetails({
    this.tradeMarketingUserId,
    this.result,
    this.tradeMarketingUserName,
    this.dOB,
    this.mobileNo,
    this.userAddress,
    this.pinCode,
    this.latitude,
    this.longitude,
    this.userRole,
    this.userRoleId,
    this.active,
    this.email,
    this.fCMID,
    this.atrributes1,
    this.atrributes2,
    this.atrributes3,
    this.atrributes4,
    this.atrributes5,
    this.atrributes6,
    this.atrributes7,
    this.atrributes8,
    this.atrributes9,
    this.atrributes10,
  });

  TradeMarketingDetails.fromJson(Map<String, dynamic> json) {
    tradeMarketingUserId = json['TradeMarketingUserID'];
    result = json['Result'];
    tradeMarketingUserName = json['TradeMarketingUserName'];
    dOB = json['DOB'];
    mobileNo = json['MobileNo'];
    userAddress = json['UserAddress'];
    pinCode = json['PinCode'];
    latitude = json['Latitude'];
    longitude = json['Longitude'];
    userRole = json['UserRole'];
    userRoleId = json['UserRoleID'];
    active = json['Active'];
    email = json['Email'];
    fCMID = json['FCMID'];
    atrributes1 = json['Atrributes1'];
    atrributes2 = json['Atrributes2'];
    atrributes3 = json['Atrributes3'];
    atrributes4 = json['Atrributes4'];
    atrributes5 = json['Atrributes5'];
    atrributes6 = json['Atrributes6'];
    atrributes7 = json['Atrributes7'];
    atrributes8 = json['Atrributes8'];
    atrributes9 = json['Atrributes9'];
    atrributes10 = json['Atrributes10'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['TradeMarketingUserID'] = tradeMarketingUserId;
    data['Result'] = result;
    data['TradeMarketingUserName'] = tradeMarketingUserName;
    data['DOB'] = dOB;
    data['MobileNo'] = mobileNo;
    data['UserAddress'] = userAddress;
    data['PinCode'] = pinCode;
    data['Latitude'] = latitude;
    data['Longitude'] = longitude;
    data['UserRole'] = userRole;
    data['UserRoleID'] = userRoleId;
    data['Active'] = active;
    data['Email'] = email;
    data['FCMID'] = fCMID;
    data['Atrributes1'] = atrributes1;
    data['Atrributes2'] = atrributes2;
    data['Atrributes3'] = atrributes3;
    data['Atrributes4'] = atrributes4;
    data['Atrributes5'] = atrributes5;
    data['Atrributes6'] = atrributes6;
    data['Atrributes7'] = atrributes7;
    data['Atrributes8'] = atrributes8;
    data['Atrributes9'] = atrributes9;
    data['Atrributes10'] = atrributes10;
    return data;
  }
}

class SendOtpResponseModel {
  int? result;
  String? remarks;
  String? fetchdate;
  List<TradeMarketingDetails>? tradeMarketingDetails;

  SendOtpResponseModel({
    this.result,
    this.remarks,
    this.fetchdate,
    this.tradeMarketingDetails,
  });

  SendOtpResponseModel.fromJson(Map<String, dynamic> json) {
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
  String? mobileNo;
  String? email;

  TradeMarketingDetails({
    this.tradeMarketingUserId,
    this.result,
    this.tradeMarketingUserName,
    this.mobileNo,
    this.email,
  });

  TradeMarketingDetails.fromJson(Map<String, dynamic> json) {
    tradeMarketingUserId = json['TradeMarketingUserId'];
    result = json['Result'];
    tradeMarketingUserName = json['TradeMarketingUserName'];
    mobileNo = json['MobileNo'];
    email = json['Email'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['TradeMarketingUserId'] = tradeMarketingUserId;
    data['Result'] = result;
    data['TradeMarketingUserName'] = tradeMarketingUserName;
    data['MobileNo'] = mobileNo;
    data['Email'] = email;
    return data;
  }
}

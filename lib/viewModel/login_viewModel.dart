import 'package:flutter/material.dart';
import 'package:trade_activity/data/local/db/data_box_key.dart';
import 'package:trade_activity/data/local/db/db_client.dart';
import 'package:trade_activity/data/local/db/data_boxes.dart';
import 'package:trade_activity/model/user_data/user_data.dart';
import 'package:trade_activity/data/remote/repository/api_repository.dart';
import 'package:trade_activity/model/send_otp_response_model.dart';

class LoginViewModel extends ChangeNotifier {
  final ApiRepository _apiRepository;
  final DbClient _dbClient;

  LoginViewModel(this._apiRepository, this._dbClient);

  SendOtpResponseModel? _otpResponse;
  SendOtpResponseModel? get otpResponse => _otpResponse;

  bool get isLoggedIn {
    // Check if user exists in database on initial load
    var user = _dbClient.getData(
      boxName: DataBoxes.userBox,
      boxkey: DataBoxKey.userDataKey,
    );
    return user != null;
  }

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _mobileNumber;
  String? get mobileNumber => _mobileNumber;

  void setMobileNumber(String number) {
    _mobileNumber = number;
    notifyListeners();
  }

  void setLoading(bool val) {
    _isLoading = val;
    notifyListeners();
  }

  Future<bool> sendOtp(String text) async {
    if (_mobileNumber == null || _mobileNumber!.isEmpty) return false;

    try {
      setLoading(true);
      _otpResponse = await _apiRepository.sendOtpApi(text);
      setLoading(false);

      return _otpResponse?.result == 1;
    } catch (e) {
      setLoading(false);
      rethrow;
    }
  }

  Future<bool> verifyOtp(String otp) async {
    if (otp.length != 4 || _mobileNumber == null) return false;

    try {
      setLoading(true);
      final response = await _apiRepository.verifyOtpApi(_mobileNumber!, otp);

      if (response != null &&
          response.result == 1 &&
          response.tradeMarketingDetails != null &&
          response.tradeMarketingDetails!.isNotEmpty) {
        final details = response.tradeMarketingDetails!.first;

        final realUser = UserData(
          userID: details.tradeMarketingUserId?.toString(),
          userName: details.tradeMarketingUserName,
          mobileNo: details.mobileNo,
          address: details.userAddress,
          emailID: details.email,
          userRole: details.userRole,
          attribute1: details.atrributes1,
          attribute2: details.atrributes2,
          attribute3: details.atrributes3,
        );

        _dbClient.saveData(
          data: realUser,
          boxName: DataBoxes.userBox,
          boxkey: DataBoxKey.userDataKey,
        );

        setLoading(false);
        // notifyListeners();
        return true;
      }

      setLoading(false);
      return false;
    } catch (e) {
      setLoading(false);
      rethrow;
    }
  }

  Future<void> logout() async {
    await _dbClient.clearDataFromBox(boxName: DataBoxes.userBox);
    _mobileNumber = null;
    notifyListeners();
  }
}

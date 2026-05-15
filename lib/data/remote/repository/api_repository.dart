import 'package:trade_activity/data/remote/network/api_end_points.dart';
import 'package:trade_activity/data/remote/network/base_api_service.dart';
import 'package:trade_activity/data/remote/network/network_api_service.dart';
import 'package:trade_activity/model/popup_response.dart';
import 'package:trade_activity/model/get_all_activity_response_model.dart';
import 'package:trade_activity/model/send_otp_response_model.dart';
import 'package:trade_activity/model/user_data/user_data.dart';
import 'package:trade_activity/model/verify_otp_response_model.dart';

import '../../local/db/data_box_key.dart';
import '../../local/db/data_boxes.dart';
import '../../local/db/db_client.dart';

class ApiRepository {
  final BaseApiService _apiService = NetworkApiService();
  DbClient dbClient;

  UserData get userData => dbClient.getData(
    boxName: DataBoxes.userBox,
    boxkey: DataBoxKey.userDataKey,
  );

  ApiRepository({required this.dbClient});

  Future<SendOtpResponseModel?> sendOtpApi(String mobileNumber) async {
    try {
      final response = await _apiService.getPostApiResponse(
        ApiEndPoints.sendOtp,
        {'MobileNo': mobileNumber},
      );
      // print("OTP API Response: $response");
      return SendOtpResponseModel.fromJson(response);
    } catch (e) {
      rethrow;
    }
  }

  Future<VerifyOtpResponseModel?> verifyOtpApi(
    String mobileNumber,
    String otp,
  ) async {
    try {
      final response = await _apiService.getPostApiResponse(
        ApiEndPoints.verifyOtp,
        {'MobileNo': mobileNumber, 'OTP': otp},
      );
      // print("Verify OTP Response: $response");
      return VerifyOtpResponseModel.fromJson(response);
    } catch (e) {
      rethrow;
    }
  }

  Future<PopupResponse> fetchPopupData({
    // required String userId,
    required String endpoint,
    required String popupTag,
    required String zoneIds,
    required String stateIds,
  }) async {
    try {
      final response = await _apiService.getPostApiResponse(endpoint, {
        "Tag": popupTag, //zones,states,depos
        "ZoneId": zoneIds,
        "StateId": stateIds,
        "UserId": userData.userID,
        "Field1": "",
        "Field2": "",
        "Field3": "",
      });
      return PopupResponse.fromMap(response);
    } catch (e) {
      rethrow;
    }
  }

  Future<PopupResponse> createActivity({
    // required String userId,
    required String endpoint,
    required Map<String, dynamic>? map,
  }) async {
    try {
      final response = await _apiService.getPostApiResponse(endpoint, {
        "userId": userData.userID,
        ...?map,
      });
      return PopupResponse.fromMap(response);
    } catch (e) {
      rethrow;
    }
  }

  Future<GetAllActivityResponseModel> getActivities({
    required String endpoint,
    int activityId = 0,
    String activityType = "",
  }) async {
    try {
      final response = await _apiService.getPostApiResponse(endpoint, {
        "userId": userData.userID,
        "activityId": activityId,
        "activityType": activityType,
      });
      return GetAllActivityResponseModel.fromJson(response);
    } catch (e) {
      rethrow;
    }
  }

  Future<GetAllActivityResponseModel> fetchGetAllActivities({
    int activityId = 0,
    String activityType = "",
  }) async {
    try {
      final response = await _apiService
          .getPostApiResponse(ApiEndPoints.getActivityEndPoint, {
            "UserId": userData.userID,
            "activityId": activityId,
            "activityType": activityType,
          });
      return GetAllActivityResponseModel.fromJson(response);
    } catch (e) {
      rethrow;
    }
  }

  Future<PopupResponse> approveActivity({
    required int activityId,
    required String action,
    required String remarks,
  }) async {
    try {
      final response = await _apiService
          .getPostApiResponse(ApiEndPoints.approveActivityEndPoint, {
            "activityId": activityId,
            "userId": userData.userID,
            "action": action,
            "remarks": remarks,
          });
      return PopupResponse.fromMap(response);
    } catch (e) {
      rethrow;
    }
  }
}

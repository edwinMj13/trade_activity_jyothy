import 'package:trade_activity/data/remote/network/api_end_points.dart';
import 'package:trade_activity/data/remote/network/base_api_service.dart';
import 'package:trade_activity/data/remote/network/network_api_service.dart';
import 'package:trade_activity/model/popup_response.dart';
import 'package:trade_activity/model/get_all_activity_response_model.dart';
import 'package:trade_activity/model/send_otp_response_model.dart';

class ApiRepository {
  final BaseApiService _apiService = NetworkApiService();
  final String? userId;

  ApiRepository({this.userId});

  Future<SendOtpResponseModel?> sendOtpApi(String mobileNumber) async {
    try {
      final response = await _apiService.getPostApiResponse(
        ApiEndPoints.sendOtp,
        {'MobileNo': mobileNumber},
      );
      print("OTP API Response: $response");
      return SendOtpResponseModel.fromJson(response);
    } catch (e) {
      rethrow;
    }
  }

  Future<bool> verifyOtpApi(String mobileNumber, String otp) async {
    try {
      final response = await _apiService.getPostApiResponse(
        ApiEndPoints.verifyOtp,
        {'MobileNo': mobileNumber, 'OTP': otp},
      );
      print("Verify OTP Response: $response");
      // Adjust this logic once the real response structure is known
      return response['Result'] == 1 || response['status'] == 200;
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
  } ) async {
    try {
      final response = await _apiService.getPostApiResponse(endpoint, {
        "Tag": popupTag,  //zones,states,depos
        "ZoneId": zoneIds,
        "StateId": stateIds,
        "UserId": userId,
        "Field1": "",
        "Field2": "",
        "Field3": ""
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
  } ) async {
    try {
      final response = await _apiService.getPostApiResponse(endpoint, {
        "UserId": userId,
        "activityDetails": map?["activityDetails"],
        "itemList": map?["itemList"],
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
  } ) async {
    try {
      final response = await _apiService.getPostApiResponse(endpoint,
          {
            "userId": userId,
            "activityId":activityId,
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
      final response = await _apiService.getPostApiResponse(
        ApiEndPoints.getActivityEndPoint,
        {
          "UserId": userId,
          "activityId": activityId,
          "activityType": activityType,
        },
      );
      return GetAllActivityResponseModel.fromJson(response);
    } catch (e) {
      rethrow;
    }
  }
}

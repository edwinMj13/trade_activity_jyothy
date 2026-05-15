import 'package:flutter/cupertino.dart';
import 'package:trade_activity/data/remote/repository/api_repository.dart';
import 'package:trade_activity/data/remote/response/api_response.dart';
import 'package:trade_activity/model/popup_response.dart';

class PendingActivitiesViewModel extends ChangeNotifier {
  final ApiRepository apiRepository;

  PendingActivitiesViewModel(this.apiRepository);

  ApiResponse<PopupResponse> approveResponse = ApiResponse.loading();

  void setApproveResponse(ApiResponse<PopupResponse> response) {
    approveResponse = response;
    notifyListeners();
  }

  Future<void> approveActivity({
    required int activityId,
    String action = "APPROVE",
    String remarks = "Approved by consolidator",
    required Function() onSuccess,
    required Function(String errorMessage) onError,
  }) async {
    setApproveResponse(ApiResponse.loading());
    try {
      final response = await apiRepository.approveActivity(
        activityId: activityId,
        action: action,
        remarks: remarks,
      );
      if (response.result == 1) {
        setApproveResponse(ApiResponse.completed(response));
        onSuccess();
      } else {
        final errorMsg = response.remarks ?? "Operation failed";
        setApproveResponse(ApiResponse.error(errorMsg));
        onError(errorMsg);
      }
    } catch (e) {
      final errorMsg = e.toString();
      setApproveResponse(ApiResponse.error(errorMsg));
      onError(errorMsg);
    }
  }

  Future<void> rejectActivity({
    required int activityId,
    String remarks = "Rejected by consolidator",
    required Function() onSuccess,
    required Function(String errorMessage) onError,
  }) async {
    await approveActivity(
      activityId: activityId,
      action: "Reject",
      remarks: remarks,
      onSuccess: onSuccess,
      onError: onError,
    );
  }
}

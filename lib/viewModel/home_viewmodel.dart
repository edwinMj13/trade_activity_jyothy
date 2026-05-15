import 'package:flutter/cupertino.dart';
import 'package:trade_activity/data/remote/repository/api_repository.dart';

import '../data/remote/network/api_end_points.dart';
import '../data/remote/response/api_response.dart';
import '../model/get_all_activity_response_model.dart';

class HomeViewModel extends ChangeNotifier{
  ApiRepository apiRepository;
  HomeViewModel({required this.apiRepository});

  ApiResponse<GetAllActivityResponseModel> activityResponse = ApiResponse.loading();

  setActivityResponse(
      ApiResponse<GetAllActivityResponseModel> response, {
        bool needRefresh = true,
      }) {
    activityResponse = response;
    if (needRefresh) notifyListeners();
  }

  Future<void> callAddActData({int activityId=0}) async {
    setActivityResponse(ApiResponse.loading());
    try {
      final response = await apiRepository.fetchGetAllActivities(
        activityType:"",
        activityId: activityId,
      );
      if(response.result==1){
        setActivityResponse(ApiResponse.completed(myActivities));
      }else{
        setActivityResponse(ApiResponse.error(response.remarks));
      }
    } catch (e) {
      setActivityResponse(ApiResponse.error(e.toString()));
    }
  }
}
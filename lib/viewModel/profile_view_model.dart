import 'package:flutter/material.dart';
import 'package:trade_activity/data/local/db/db_client.dart';
import 'package:trade_activity/data/local/db/data_boxes.dart';
import 'package:trade_activity/data/local/db/data_box_key.dart';
import 'package:trade_activity/model/user_data/user_data.dart';

class ProfileViewModel extends ChangeNotifier {
  final DbClient _dbClient;

  ProfileViewModel({required DbClient dbClient}) : _dbClient = dbClient;

  UserData? _userData;
  UserData? get userData => _userData;

  refreshWidget(){
    notifyListeners();
  }

  void getUserData() {
    _userData = _dbClient.getData(
      boxName: DataBoxes.userBox,
      boxkey: DataBoxKey.userDataKey,
    );
    refreshWidget();
  }
}

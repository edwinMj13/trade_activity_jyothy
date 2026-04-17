import 'package:hive_flutter/hive_flutter.dart';

class DbClient {
  Box getBox(String boxType) {
    return Hive.box(boxType);
  }

  void saveData({
    required dynamic data,
    required String boxName,
    required String boxkey,
  }) =>
      getBox(boxName).put(boxkey, data);

  dynamic getData({
    required String boxName,
    required String boxkey,
  }) =>
      getBox(boxName).get(boxkey);

  Future<void> deleteData({
    required String boxName,
    required String boxkey,
  }) =>
      getBox(boxName).delete(boxkey);

  Future<int> clearDataFromBox({
    required String boxName,
  }) =>
      getBox(boxName).clear();
}

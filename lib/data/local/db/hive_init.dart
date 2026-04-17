import 'package:hive_flutter/hive_flutter.dart';

import '../../../model/user_data/user_data.dart';
import 'data_boxes.dart';

Future<void> hiveInit() async {
  await Hive.initFlutter();
  Hive.registerAdapter(UserDataAdapter());
  await Hive.openBox(DataBoxes.themeDataBox);
  await Hive.openBox(DataBoxes.userBox);
}

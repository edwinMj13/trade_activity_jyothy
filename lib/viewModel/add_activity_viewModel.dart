import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:trade_activity/data/local/db/db_client.dart';
import 'package:trade_activity/data/remote/repository/api_repository.dart';

class AddActivityViewModel extends ChangeNotifier {
  final ApiRepository apiRepository;
  final DbClient dbClient;

  AddActivityViewModel({
    required this.apiRepository,
    required this.dbClient,
  });

  // refreshWidget()=>notifyListeners();
  //
  // PlatformFile? _platformFile;
  //
  // PlatformFile? get platformFile => _platformFile;
  //
  // void setPlatformFile(PlatformFile? file) {
  //   _platformFile = file;
  //   refreshWidget();
  // }
  //
  // void clearFile() {
  //   _platformFile = null;
  //   refreshWidget();
  // }
}

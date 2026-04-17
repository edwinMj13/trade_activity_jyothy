import 'package:hive/hive.dart';

part 'user_data.g.dart';

@HiveType(typeId: 1)
class UserData {
  @HiveField(0)
  final String? userID;

  @HiveField(1)
  String? userName;

  @HiveField(2)
  String? mobileNo;

  @HiveField(3)
  String? address;

  @HiveField(4)
  String? signupReferalCode;

  @HiveField(5)
  String? emailID;

  @HiveField(6)
  String? userRole;

  @HiveField(7)
  String? attribute1;

  @HiveField(8)
  String? attribute2;

  @HiveField(9)
  String? attribute3;

  UserData({
    this.userRole,
    this.userID,
    this.userName,
    this.mobileNo,
    this.address,
    this.signupReferalCode,
    this.emailID,
    this.attribute1,
    this.attribute2,
    this.attribute3,
  });
}

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_data.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class UserDataAdapter extends TypeAdapter<UserData> {
  @override
  final int typeId = 1;

  @override
  UserData read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return UserData(
      userRole: fields[6] as String?,
      userID: fields[0] as String?,
      userName: fields[1] as String?,
      mobileNo: fields[2] as String?,
      address: fields[3] as String?,
      signupReferalCode: fields[4] as String?,
      emailID: fields[5] as String?,
      attribute1: fields[7] as String?,
      attribute2: fields[8] as String?,
      attribute3: fields[9] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, UserData obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.userID)
      ..writeByte(1)
      ..write(obj.userName)
      ..writeByte(2)
      ..write(obj.mobileNo)
      ..writeByte(3)
      ..write(obj.address)
      ..writeByte(4)
      ..write(obj.signupReferalCode)
      ..writeByte(5)
      ..write(obj.emailID)
      ..writeByte(6)
      ..write(obj.userRole)
      ..writeByte(7)
      ..write(obj.attribute1)
      ..writeByte(8)
      ..write(obj.attribute2)
      ..writeByte(9)
      ..write(obj.attribute3);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserDataAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

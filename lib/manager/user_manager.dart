import 'package:auth_demo/helper/hive_helper.dart';
import 'package:get/get.dart';
import 'package:uuid/uuid.dart';

class UserManager {
  RxnString userId = RxnString();

  Future<void> init() async {
    final currentUserId =
        HiveHelper.instance.get<String>(HiveStorageKey.userId) ?? Uuid().v4();
    userId.value = currentUserId;

    await HiveHelper.instance.save<String>(
      HiveStorageKey.userId,
      currentUserId,
    );
  }

  static UserManager? _instance;

  static UserManager get instance => _getInstance();

  UserManager._();

  static UserManager _getInstance() {
    _instance ??= UserManager._();
    return _instance!;
  }
}

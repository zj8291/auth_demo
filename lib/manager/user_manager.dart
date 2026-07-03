import 'package:auth_demo/helper/hive_helper.dart';
import 'package:get/get.dart';
import 'package:uuid/uuid.dart';

class UserManager {
  RxnString userId = RxnString();

  void init() {
    userId.value =
        HiveHelper.instance.get(HiveStorageKey.userId) ?? Uuid().v4();
    HiveHelper.instance.save(HiveStorageKey.userId, userId.value);
  }

  static UserManager? _instance;

  static UserManager get instance => _getInstance();

  UserManager._();

  static UserManager _getInstance() {
    _instance ??= UserManager._();
    return _instance!;
  }
}

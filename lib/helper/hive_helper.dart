import 'dart:io';

import 'package:auth_demo/manager/user_manager.dart';
import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';

enum HiveStorageKey {
  userId(bindUser: false),
  totpSecret(bindUser: true);

  String get key => name;

  final bool bindUser;

  const HiveStorageKey({required this.bindUser});
}

class HiveHelper {
  static const String _defaultBoxName = 'auth_demo';

  static final HiveHelper instance = HiveHelper._();

  HiveHelper._();

  bool _initialized = false;
  String _boxName = _defaultBoxName;
  Box<dynamic>? _box;
  Future<Box<dynamic>>? _boxFuture;

  Future<void> init({String? path, String boxName = _defaultBoxName}) async {
    if (_initialized && _boxName == boxName && _box?.isOpen == true) {
      return;
    }

    _boxName = boxName;
    await _initHive(path);
    await _openBox();
  }

  Future<void> save<T>(HiveStorageKey key, T value) async {
    final box = await _openBox();

    String keyStr = key.key;
    if (key.bindUser) {
      keyStr = "${keyStr}_${UserManager.instance.userId.value}";
    }

    await box.put(keyStr, value);
  }

  T? get<T>(HiveStorageKey key, {T? defaultValue}) {
    if (_box?.isOpen != true && Hive.isBoxOpen(_boxName)) {
      _box = Hive.box<dynamic>(_boxName);
    }

    String keyStr = key.key;
    if (key.bindUser) {
      keyStr = "${keyStr}_${UserManager.instance.userId.value}";
    }

    return _box?.get(keyStr, defaultValue: defaultValue) as T?;
  }

  Future<void> delete(HiveStorageKey key) async {
    final box = await _openBox();

    String keyStr = key.key;
    if (key.bindUser) {
      keyStr = "${keyStr}_${UserManager.instance.userId.value}";
    }

    await box.delete(keyStr);
  }

  Future<Box<dynamic>> _openBox() async {
    await _initHive();
    final cachedBox = _box;
    if (cachedBox != null && cachedBox.isOpen) {
      return Future.value(cachedBox);
    }

    if (Hive.isBoxOpen(_boxName)) {
      final openedBox = Hive.box<dynamic>(_boxName);
      _box = openedBox;
      return Future.value(openedBox);
    }

    final cachedOpeningBox = _boxFuture;
    if (cachedOpeningBox != null) {
      return cachedOpeningBox;
    }

    final openingBox = Hive.openBox<dynamic>(_boxName);
    _boxFuture = openingBox;

    return openingBox
        .then((box) {
          _box = box;
          return box;
        })
        .whenComplete(() {
          _boxFuture = null;
        });
  }

  Future<void> _initHive([String? path]) async {
    if (_initialized) {
      return;
    }

    Hive.init(path ?? (await _defaultHivePath));
    _initialized = true;
  }

  Future<String> get _defaultHivePath async {
    String pathStr = (await getApplicationDocumentsDirectory()).path;
    return '$pathStr${Platform.pathSeparator}.dart_tool'
        '${Platform.pathSeparator}hive';
  }
}

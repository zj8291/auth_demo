import 'dart:async';

import 'package:auth_demo/helper/hive_helper.dart';
import 'package:auth_demo/manager/user_manager.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../helper/secret_helper.dart';
import 'home_state.dart';

class HomeLogic extends GetxController {
  final HomeState state = HomeState();

  /// 在这个方法中模拟用户登陆初始化的过程
  @override
  void onInit() {
    super.onInit();
    unawaited(_init());
  }

  Future<void> _init() async {
    await UserManager.instance.init();
    initTOTPSecret();
  }

  void initTOTPSecret() {
    state.totpSecretStr.value =
        HiveHelper.instance.get<String>(HiveStorageKey.totpSecret) ?? '';
  }

  Future<void> onGenerateTOTPSecret() async {
    state.totpSecretStr.value = SecretHelper.instance.generateTOTPSecret();
    await HiveHelper.instance.save<String>(
      HiveStorageKey.totpSecret,
      state.totpSecretStr.value,
    );
  }

  Future<void> onClickAddTOTP() async {
    try {
      if (state.totpSecretStr.value.isEmpty) {
        await onGenerateTOTPSecret();
      }

      final totpUri = buildTOTPAuthUri(state.totpSecretStr.value);
      debugPrint("totpUri: $totpUri");
      final launched = await launchUrl(
        totpUri,
        mode: LaunchMode.externalApplication,
      );

      if (!launched) {
        _showTOTPLaunchFailed();
      }
    } catch (_) {
      _showTOTPLaunchFailed();
    }
  }

  Uri buildTOTPAuthUri(String secret) {
    const issuer = 'auth_demo';
    final userId = UserManager.instance.userId.value ?? 'unknown_user';

    return Uri(
      scheme: 'otpauth',
      host: 'totp',
      path: '/$issuer:$userId',
      queryParameters: {
        'secret': secret,
        'issuer': issuer,
        'algorithm': 'SHA1',
        'digits': '6',
        'period': '30',
      },
    );
  }

  void _showTOTPLaunchFailed() {
    Get.snackbar('跳转失败', '未找到可添加 TOTP 的认证器应用');
  }

  void onTapVerify() {
    state.verifySuccess.value = SecretHelper.instance.verifyTOTPCode(
      secret: state.totpSecretStr.value,
      code: state.inputCode.value,
    );
    state.codeController.clear();
    state.inputCode.value = '';
  }

  @override
  void onClose() {
    super.onClose();
    state.codeController.dispose();
  }
}

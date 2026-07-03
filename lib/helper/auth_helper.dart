import 'package:flutter/foundation.dart';
import 'package:local_auth/local_auth.dart';

class AuthVerifyResult {
  const AuthVerifyResult({required this.success, required this.message});

  final bool success;
  final String message;
}

class AuthHelper {
  AuthHelper._();

  static final AuthHelper instance = AuthHelper._();

  final LocalAuthentication _auth = LocalAuthentication();

  Future<AuthVerifyResult> verifyFace() {
    return _verifyBiometric(
      biometricType: BiometricType.face,
      localizedReason: '请完成人脸识别验证',
      missingMessage: '当前设备未录入或不支持人脸识别',
      successMessage: '人脸识别验证成功',
      failedMessage: '人脸识别验证失败',
    );
  }

  Future<AuthVerifyResult> verifyFingerprint() {
    return _verifyBiometric(
      biometricType: BiometricType.fingerprint,
      localizedReason: '请完成指纹验证',
      missingMessage: '当前设备未录入或不支持指纹验证',
      successMessage: '指纹验证成功',
      failedMessage: '指纹验证失败',
    );
  }

  Future<AuthVerifyResult> _verifyBiometric({
    required BiometricType biometricType,
    required String localizedReason,
    required String missingMessage,
    required String successMessage,
    required String failedMessage,
  }) async {
    try {
      final isSupported = await _auth.isDeviceSupported();
      if (!isSupported) {
        return const AuthVerifyResult(success: false, message: '当前设备不支持本地认证');
      }

      final canCheckBiometrics = await _auth.canCheckBiometrics;
      if (!canCheckBiometrics) {
        return const AuthVerifyResult(success: false, message: '当前设备不支持生物识别');
      }

      final availableBiometrics = await _auth.getAvailableBiometrics();
      if (!_containsBiometricType(availableBiometrics, biometricType)) {
        return AuthVerifyResult(success: false, message: missingMessage);
      }

      final isAuthenticated = await _auth.authenticate(
        localizedReason: localizedReason,
        biometricOnly: true,
        persistAcrossBackgrounding: true,
      );

      return AuthVerifyResult(
        success: isAuthenticated,
        message: isAuthenticated ? successMessage : failedMessage,
      );
    } on LocalAuthException catch (error) {
      return AuthVerifyResult(
        success: false,
        message: _messageFromException(error, failedMessage),
      );
    } catch (_) {
      return AuthVerifyResult(success: false, message: failedMessage);
    }
  }

  bool _containsBiometricType(
    List<BiometricType> availableBiometrics,
    BiometricType biometricType,
  ) {
    if (availableBiometrics.contains(biometricType)) {
      return true;
    }

    if (defaultTargetPlatform == TargetPlatform.android) {
      return availableBiometrics.contains(BiometricType.strong) ||
          availableBiometrics.contains(BiometricType.weak);
    }

    return false;
  }

  String _messageFromException(
    LocalAuthException error,
    String fallbackMessage,
  ) {
    switch (error.code) {
      case LocalAuthExceptionCode.authInProgress:
        return '已有验证正在进行';
      case LocalAuthExceptionCode.uiUnavailable:
        return '当前无法显示系统验证界面';
      case LocalAuthExceptionCode.userCanceled:
        return '已取消验证';
      case LocalAuthExceptionCode.timeout:
        return '验证超时';
      case LocalAuthExceptionCode.systemCanceled:
        return '系统已取消验证';
      case LocalAuthExceptionCode.noCredentialsSet:
        return '当前设备未设置锁屏密码或生物识别';
      case LocalAuthExceptionCode.noBiometricsEnrolled:
        return '当前设备未录入生物识别信息';
      case LocalAuthExceptionCode.noBiometricHardware:
        return '当前设备没有生物识别硬件';
      case LocalAuthExceptionCode.biometricHardwareTemporarilyUnavailable:
        return '生物识别硬件暂不可用';
      case LocalAuthExceptionCode.temporaryLockout:
      case LocalAuthExceptionCode.biometricLockout:
        return '失败次数过多，生物识别已被锁定';
      case LocalAuthExceptionCode.userRequestedFallback:
        return '用户选择了备用验证方式';
      case LocalAuthExceptionCode.deviceError:
      case LocalAuthExceptionCode.unknownError:
        return error.description ?? fallbackMessage;
    }
  }
}

import 'package:flutter/cupertino.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';

class HomeState {
  RxString totpSecretStr = ''.obs;

  RxnBool verifySuccess = RxnBool();

  RxString inputCode = "".obs;
  TextEditingController codeController = TextEditingController();

  RxnBool faceVerifySuccess = RxnBool();
  RxString faceVerifyMessage = ''.obs;
  RxBool isFaceAuthenticating = false.obs;

  RxnBool fingerprintVerifySuccess = RxnBool();
  RxString fingerprintVerifyMessage = ''.obs;
  RxBool isFingerprintAuthenticating = false.obs;

  HomeState() {
    ///Initialize variables
  }
}

import 'package:flutter/cupertino.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';

class HomeState {
  RxString totpSecretStr = ''.obs;

  RxnBool verifySuccess = RxnBool();

  RxString inputCode = "".obs;
  TextEditingController codeController = TextEditingController();

  HomeState() {
    ///Initialize variables
  }
}

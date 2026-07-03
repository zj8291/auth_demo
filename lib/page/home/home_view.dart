import 'package:auth_demo/manager/user_manager.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:qr_flutter/qr_flutter.dart';

import 'home_logic.dart';
import 'home_state.dart';

class HomePage extends StatelessWidget {
  HomePage({super.key});

  final HomeLogic logic = Get.put(HomeLogic());
  final HomeState state = Get.find<HomeLogic>().state;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('HomePage')),
      body: SafeArea(
        child: Container(
          margin: const EdgeInsets.all(8.0),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.4),
                blurRadius: 8,
                offset: Offset(2, 2),
              ),
            ],
          ),
          width: double.infinity,
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: pageContent(),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget pageContent() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Obx(() {
          return Text("UserId: ${UserManager.instance.userId.value}");
        }),
        SizedBox(height: 10),
        Obx(() {
          return Visibility(
            visible: state.totpSecretStr.value.isEmpty,
            replacement: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Obx(() {
                return Text(
                  "TOTP Secret:\n${state.totpSecretStr.value}",
                  textAlign: TextAlign.center,
                );
              }),
            ),
            child: Row(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Obx(() {
                      return Text(state.totpSecretStr.value);
                    }),
                  ),
                ),
                SizedBox(width: 8),
                TextButton(
                  onPressed: logic.onGenerateTOTPSecret,
                  child: Text("生成TOTP随机密钥"),
                ),
              ],
            ),
          );
        }),
        SizedBox(height: 10),
        Obx(() {
          final secret = state.totpSecretStr.value;
          if (secret.isEmpty) {
            return const SizedBox.shrink();
          }

          final totpUri = logic.buildTOTPAuthUri(secret).toString();
          return Container(
            padding: const EdgeInsets.all(12),
            color: Colors.white,
            child: QrImageView(
              data: totpUri,
              version: QrVersions.auto,
              size: 200,
              backgroundColor: Colors.white,
            ),
          );
        }),
        SizedBox(height: 10),
        TextButton(
          onPressed: logic.onClickAddTOTP,
          style: ButtonStyle(
            backgroundColor: WidgetStateColor.resolveWith(
              (states) => Color.fromRGBO(92, 220, 250, 1.0),
            ),
          ),
          child: Text("跳转添加"),
        ),
        Divider(),
        SizedBox(height: 20),
        Text("内容验证"),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12.0),
          child: TextField(
            controller: state.codeController,
            textAlign: TextAlign.center,
            autocorrect: false,
            enableSuggestions: false,
            onChanged: (value) {
              state.inputCode.value = value;
            },
            decoration: InputDecoration(
              floatingLabelAlignment: FloatingLabelAlignment.center,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(40),
              ),
            ),
          ),
        ),
        TextButton(
          onPressed: logic.onTapVerify,
          style: ButtonStyle(
            backgroundColor: WidgetStateColor.resolveWith(
              (states) => Color.fromRGBO(92, 220, 250, 1.0),
            ),
          ),
          child: Text("验证"),
        ),
        SizedBox(height: 20),
        Obx(() {
          if (state.verifySuccess.value == true) {
            return Text("验证成功", style: TextStyle(color: Colors.green));
          } else if (state.verifySuccess.value == false) {
            return Text("验证失败", style: TextStyle(color: Colors.red));
          }
          return Text("还未验证", style: TextStyle(color: Colors.grey));
        }),
      ],
    );
  }
}

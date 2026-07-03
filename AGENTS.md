# 项目说明

这是一个 Flutter 应用项目，包名为 `auth_demo`。当前主要代码位于 `lib/`，入口是 `lib/main.dart`，应用使用 `GetMaterialApp` 启动，并通过 GetX 组织页面逻辑。

## 技术栈

- Flutter / Dart，SDK 约束见 `pubspec.yaml`。
- 状态管理与路由基础设施：`get`。
- 网络请求依赖：`dio`。
- 静态检查：`flutter_lints`，配置见 `analysis_options.yaml`。

## 当前结构

- `lib/main.dart`：应用入口，创建 `MyApp` 并展示 `HomePage`。
- `lib/page/home/`：Home 页面相关代码，按 `view`、`logic`、`state` 拆分。
- `lib/helper/secret_helper.dart`：密钥相关工具类，当前 `generateTOTPSecret` 仍未实现。
- `test/widget_test.dart`：Flutter 模板测试，目前仍是计数器示例，和当前页面实现不匹配。

## 常用命令

- 获取依赖：`flutter pub get`
- 静态检查：`flutter analyze`
- 运行测试：`flutter test`
- 运行应用：`flutter run`
- 格式化代码：`dart format .`

## 开发约定

- 优先遵循现有 Flutter + GetX 的文件组织方式：页面视图放在 `*_view.dart`，控制器放在 `*_logic.dart`，状态放在 `*_state.dart`。
- 修改 UI 或状态逻辑时，先检查现有页面目录中的拆分方式，避免引入不一致的架构。
- 新增依赖前先确认标准库、Flutter SDK 或现有依赖是否已经满足需求。
- 不要提交生成目录或本地缓存，例如 `build/`、`.dart_tool/`。
- 代码改动后，根据影响范围运行 `dart format .`、`flutter analyze` 或 `flutter test`。

## 协作要求

- 默认使用中文交流。
- 工作区可能包含用户尚未提交的改动；不要回滚、覆盖或清理非本次任务产生的文件变更。
- 除非用户明确指定，或者当前会话正处于 superpowers 工作流中，否则不要使用 superpowers 插件相关内容。

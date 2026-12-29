# Agenda Android 开发版

首页输入框会将任务安排到今天。底部快速添加默认存入总任务，日历点时间格即可排期。更多菜单可进入列表、设置、备份和提醒。

编辑排期时，点日期图标修改日期，点时间图标修改时刻。移动开始时间会保留原时长，也可选择 15、30、60 或 90 分钟，或单独修改结束时间。

备份通过系统文件选择器保存，未加密。恢复前请核对文件名和预览中的记录数。导入 ICS 时以系统文档 URI 和事件 UID 识别同来源日程。复制文件、更换文件提供方或从旧版临时路径首次切换到文档 URI 时，应用可能将其视作新来源。

在设置中打开本机离线提醒后允许通知。Android 采用非精确闹钟，系统省电策略可能延迟投递。强制停止应用后需重新打开。

在 agenda_app 目录运行以下命令，设备编号以 `flutter devices` 为准。集成测试会重新部署测试应用，只在无个人数据的测试设备上执行。测试后重新构建普通应用。

```powershell
flutter pub get --enforce-lockfile
flutter emulators --launch Agenda_API_36
flutter devices
flutter test -d emulator-5580 integration_test/mobile_test.dart -r expanded
flutter run -d emulator-5580
flutter build apk --release --target-platform android-arm64 --split-per-abi
```

当前包名为 `local.agenda.agenda`，仅供开发测试，尚未配置发布签名。Windows 工程和 Pub 缓存在不同盘符时遇到 Kotlin 增量缓存错误，已在 android/gradle.properties 中关闭 Kotlin 增量编译。

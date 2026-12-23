# Agenda · Windows 本地收件箱

P01 支持仅输入标题并按 Enter 或点击「添加」。新任务排在前面，提交失败时保留输入，可直接重试。除收件箱以外的导航暂未开放。当前没有编辑、完成、删除、备份或联网同步功能。

## 直接运行

在 Windows x64 上双击 `build\windows\x64\runner\Release\agenda.exe`。移动程序时保留整个 Release 目录，包括 DLL 和 data 子目录。目标机需要兼容的 Microsoft Visual C++ x64 运行库。已构建的程序首次打开无需 Flutter、Python、账户或网络。

默认数据库位于 `%APPDATA%\local.agenda\Agenda\agenda.sqlite`，目录由 path_provider 根据 Windows 版本资源中的公司名和产品名生成。开发和发布程序默认共用此位置。做隔离验证时，可在单独的 PowerShell 会话中把 `$env:AGENDA_DATA_DIR` 设为专用空目录的绝对路径，退出该会话即可恢复默认。验收脚本自动隔离数据。

## 开发环境

在 Windows x64 安装 Git、Flutter stable 3.50.4（含 Dart 3.14.4），将 Flutter 的 bin 加入 PATH。通过 Visual Studio Installer 安装 Visual Studio 2026 Community 的「使用 C++ 的桌面开发」、MSVC x64、CMake 和 Windows SDK。本机使用 VS 18.13.2、SDK 10.0.26100.0。插件链接需要 Windows 开发人员模式或相应的符号链接权限。参见 [Flutter 安装](https://docs.flutter.dev/install/manual) 和 [Windows 桌面准备](https://docs.flutter.dev/platform-integration/windows/setup)。

以下 PowerShell 命令从项目根目录开始。已包含正式工程，不必再次运行 flutter create。首次获取依赖、构建工具和 SQLite 原生库可能需要联网。

```powershell
Set-Location .\agenda_app
# 仅旧终端需要按实际安装路径补充 PATH
$env:Path = "D:\flutter\bin;" + $env:Path
flutter --version
dart --version
flutter doctor -v
flutter devices
flutter pub get --enforce-lockfile
dart run build_runner build
flutter run -d windows --no-pub
# 退出调试后
flutter analyze --no-pub
flutter test --no-pub
flutter build windows --release --no-pub
.\build\windows\x64\runner\Release\agenda.exe
```

本机缓存齐全时依赖命令可改为 `flutter pub get --offline --enforce-lockfile`。保留 pubspec.lock 和生成文件 lib/storage/database.g.dart，修改表定义后重新生成。Flutter 与 Dart 仅生成了 Windows 入口。Android 和 iOS 的构建、设备行为均未验证。

## 代码与数据库

- `lib/domain` 定义标题规则、收件箱接口和时钟、时间转换、ID 生成接口。空白标题被拒绝，仅去除首尾空白。
- `lib/platform` 选择应用支持目录或隔离目录，通过 drift_flutter 在后台连接 SQLite，提供设备本地时间转换和 UUID。当前只展示创建时间，命名时区与计划、截止日期留到后续阶段。
- `lib/storage` 定义 Drift v1。local_metadata 仅保存单台设备标识，task_lists 的唯一 system_key 标识 inbox，tasks 通过外键归属列表。创建列表、任务时在各自事务中写入 changes，新增基线和前值为空，后值用 JSON 对象保存，键名即变更字段。实体时间为 UTC 纪元微秒，初始版本为 1，保留修改设备和删除标记。
- 空库通过 onCreate 建表，同版本启动重复检查设备与收件箱。未知版本拒绝打开，避免重建覆盖。下一次改表须增加 schemaVersion、显式迁移步骤及旧文件升级测试。
- `lib/main.dart` 装配 Riverpod，`lib/ui` 订阅已提交数据。窗口较窄时左栏收起为抽屉。当前界面只展示收件箱内容。

## 重复验收

`flutter test --no-pub` 包括独立临时 SQLite 文件测试和界面测试。测试在 tasks 与 changes 上分别设置临时 AFTER INSERT 触发器，用 RAISE(FAIL) 在提交前抛错，检查两表完整内容与重试结果。初始化失败也要回滚设备和列表。测试不使用个人数据库。

发布版离线验收另需 64 位 Python 3.12、pywin32 和 Pillow。仅在缺包时执行安装命令。

```powershell
python -m pip install pywin32 Pillow
python .\tool\windows_smoke.py
```

脚本将完整 Release 复制到唯一的临时 Windows AppContainer 目录，使用全新的数据目录。两次启动均核对进程令牌在 AppContainer 内且能力数为 0，未授予互联网或局域网能力。主机网络设置保持原状。Windows 会限制此容器中 Flutter 的目录路径解析，脚本临时使用空闲盘符指向副本自带的 data/flutter_assets 供引擎读取，退出时撤销映射并清理容器和测试库。普通运行不需要映射。

脚本只向测试窗口输入「整理实习材料」并点击添加，关闭进程后重开，对比四表数据并执行 SQLite 完整性检查。成功输出 PASS 及临时任务和设备 ID。检查 build 目录中的 smoke-empty.png、smoke-added.png 和 smoke-reopened.png，确认界面从空列表变为一条中文任务，重开仍只显示这一条。截图仅供验收，重新构建或清理 build 后可重新生成。

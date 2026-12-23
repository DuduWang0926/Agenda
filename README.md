# Agenda · Windows 任务树、列表与历史

## 使用 P02

- **收件箱与任务**　输入标题按 Enter 或点击「添加」。收件箱和普通列表各自接收新任务，「任务」汇总活动项，在此快速添加会存入收件箱。提交失败会保留标题。
- **我的列表**　用左栏的加号创建普通列表。列表右侧菜单可改名、上下排序和归档。系统收件箱固定保留。归档的普通列表进入「历史项目」，列表内各项的完成、存档和删除状态保持原样。
- **树与详情**　点击行查看详情，用箭头折叠。点行尾菜单可添加子任务、移动整棵子树、调整同级顺序或打开独立详情。移动时先选目标列表，再选顶层或目标父项。禁止移到自身或任一后代。窄窗口使用独立详情及抽屉导航。层级不限，较深时采用有限缩进并在详情中给出完整路径。
- **编辑与查找**　每层都可编辑标题、计划、截止、优先级、重要、预计分钟、标签、Markdown 备注及多行 HTTP/HTTPS 链接。只在显式点击时打开网页，备注中的远程图片不自动下载。顶栏可按标题、备注、标签搜索，搜索结果平铺。树内可按计划日期、截止日期、优先级或手动顺序排列同级任务。
- **日期**　计划和全天截止按 YYYY-MM-DD 保存。具体截止时刻采用 HH:mm，支持 Asia/Shanghai 等 IANA 地区名或 UTC 偏移量。时区留空会固定为截止日期对应的本机偏移，跨夏令时安排建议选地区名。冲突仅提示，调整计划不会自动改变截止。编辑中的「加入今天」「清空计划」在保存后生效。
- **归档中心**　已完成可撤销，未完成存档可恢复并重选计划，历史项目可查看及恢复列表，回收站可还原删除的子树。完成不级联。单独存档或完成父项时，其活动子项仍显示并保留原路径。存档可选择一起处理未完成子项。恢复子树只恢复同批处理的记录。回收站中父项也被删除时先恢复父项。详情中的「变更历史」显示版本、时间与字段变化。

当前尚未开放我的一天、日历、倒数日、统计和设置。未实现网络同步、自动提醒、备份恢复、工时与附件。移动端未验证。

## 直接运行

在 Windows x64 上双击 `build\windows\x64\runner\Release\agenda.exe`。移动程序时保留整个 Release 目录，包括 DLL 和 data 子目录。目标机需要兼容的 Microsoft Visual C++ x64 运行库。已构建的程序首次打开无需 Flutter、Python、账户或网络。

**升级前建议在退出程序后复制数据目录留底。** 首次打开 P01 文件库自动迁移到 v2，旧程序不能直接降级打开。默认数据库位于 `%APPDATA%\local.agenda\Agenda\agenda.sqlite`，目录由 path_provider 根据 Windows 版本资源中的公司名和产品名生成。开发和发布程序默认共用此位置。做隔离验证时，可在单独的 PowerShell 会话中把 `$env:AGENDA_DATA_DIR` 设为专用空目录的绝对路径，退出该会话即可恢复默认。验收脚本自动隔离数据。

## 开发环境

在 Windows x64 安装 Git、Flutter stable 3.50.4（含 Dart 3.14.4），将 Flutter 的 bin 加入 PATH。通过 Visual Studio Installer 安装 Visual Studio 2026 Community 的「使用 C++ 的桌面开发」、MSVC x64、CMake 和 Windows SDK。本机使用 VS 18.13.2、SDK 10.0.26100.0。插件链接需要 Windows 开发人员模式或相应的符号链接权限。参见 [Flutter 安装](https://docs.flutter.dev/install/manual) 和 [Windows 桌面准备](https://docs.flutter.dev/platform-integration/windows/setup)。

以下 PowerShell 命令从本仓库根目录开始。已包含正式工程，不必再次运行 flutter create。首次获取依赖、构建工具和 SQLite 原生库可能需要联网。

```powershell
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

- `lib/domain` 提供树遍历、防环、进度、日期和筛选排序规则。有效叶子的进度按完成数除以总数计算，忽略已删除和已存档的叶子，分母为零隐藏进度。
- `lib/platform` 通过 drift_flutter 在后台连接 SQLite，提供文件位置、时钟、时间转换和 UUID。`lib/main.dart` 初始化随包时区数据与 Riverpod，`lib/ui` 订阅提交后的数据。
- `lib/storage` 保留 local_metadata、task_lists、tasks、changes 四表。v1 → v2 在事务中加列，按旧版创建时间逆序初始化手动顺序，保留 ID、版本、设备及历史日志。新库直接建 v2，遇到未知版本拒绝打开。后续升级要增加显式步骤和旧库测试。
- 业务写入与日志一并提交。更新日志保留基线版本和变更字段的前后值，创建时基线为空。状态由完成、存档时间及删除标记表达，时间戳为 UTC 纪元微秒。批次标识用于区分独立存档和删除。折叠状态、搜索和排序视图为临时界面状态，手动顺序持久化。

## 重复验收

`flutter test --no-pub` 包括独立临时 SQLite 文件测试和界面测试。测试在 tasks 与 changes 上分别设置临时 AFTER INSERT 触发器，用 RAISE(FAIL) 在提交前抛错，检查两表完整内容与重试结果。初始化失败也要回滚设备和列表。测试不使用个人数据库。

P02 专项测试可运行 `flutter test --no-pub test/tree_test.dart test/workspace_test.dart test/desktop_test.dart`。使用 P01 导出的 test/schema_v1.sql 构造临时旧库，覆盖迁移、四层子树跨列表移动、防环、叶子进度 1/2 → 1/3、重启和失败回滚。组件测试通过真实内存数据库操作三栏界面。

发布版离线验收另需 64 位 Python 3.12、pywin32 和 Pillow。仅在缺包时执行安装命令。

```powershell
python -m pip install pywin32 Pillow
python .\tool\windows_smoke.py
```

脚本将完整 Release 复制到唯一的临时 Windows AppContainer 目录，使用全新的数据目录。两次启动均核对进程令牌在 AppContainer 内且能力数为 0，未授予互联网或局域网能力。主机网络设置保持原状。Windows 会限制此容器中 Flutter 的目录路径解析，脚本临时使用空闲盘符指向副本自带的 data/flutter_assets 供引擎读取，退出时撤销映射并清理容器和测试库。普通运行不需要映射。

脚本只向测试窗口输入「整理实习材料」并点击添加，关闭进程后重开，对比四表数据并执行 SQLite 完整性检查。成功输出 PASS 及临时任务和设备 ID。检查 build 目录中的 smoke-empty.png、smoke-added.png 和 smoke-reopened.png，确认界面从空列表变为一条中文任务，重开仍只显示这一条。截图仅供验收，重新构建或清理 build 后可重新生成。

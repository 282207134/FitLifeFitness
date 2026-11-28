# FitLife Fitness · Flutter 健身 App

基于 Pixso《FitLife Fitness App》的 Android 界面项目。设计稿中的 **Main App** 和 **Fitlife Light Version** 各有 51 个移动端画板，应用内可切换两套设计来源。默认使用 Main App。

## 主要界面

| 首页 · 训练发现 | 教练 · 个人主页 | 课程 · 训练详情 |
| --- | --- | --- |
| ![训练首页](docs/screenshots/main/home.png) | ![教练个人主页](docs/screenshots/main/trainer-profile.png) | ![课程训练详情](docs/screenshots/main/detail-class.png) |

| 预约 · 健身房排课 | 聊天 · 教练会话 | 个人中心 · 训练统计 |
| --- | --- | --- |
| ![健身房排课](docs/screenshots/main/schedule.png) | ![教练会话](docs/screenshots/main/chat-with-friend.png) | ![训练统计](docs/screenshots/main/profile-statistic.png) |

[查看全部 102 张运行截图及 Pixso 节点编号](docs/SCREENS.md)

## 功能

| 模块 | 可操作内容 |
| --- | --- |
| 引导与账号 | 滑动引导、邮箱表单、密码显示、演示验证码、身份选择和 PIN |
| 健身资料 | 头像选项、生日、性别、身高、体重、每周训练天数和目标 |
| 训练与教练 | 发现、训练分类、本地搜索、课程预览、教练关注和评论 |
| 聊天与预约 | 本地发消息、选择示例照片、来电界面、日期和课程选择、演示支付确认 |
| 个人中心 | 活动、静态统计图、资料编辑、语言选项、显示模式、FAQ 和文章 |

表单、聊天、评论、预约和设置使用内存中的演示状态，重启会恢复示例。视频页提供封面和播放状态预览。账号、电话、照片发送、支付和健康数据同步均为本地演示。语言选择会更新设置界面的选项值。

## 项目结构与架构

```text
FitLifeFitness/
├─ lib/
│  ├─ main.dart                  # 资源初始化和 Android 全屏
│  ├─ app.dart                   # 应用入口、路由历史、会话状态和流程
│  ├─ design/board.dart          # 画板读取、Flutter 文字与图层渲染
│  └─ flow/
│     ├─ controls.dart          # 页面路由、点击区域和表单字段配置
│     └─ screen.dart            # 布局容器、输入、搜索结果和动态状态
├─ assets/
│  ├─ design/boards.json        # 两套外观共用的画板目录
│  ├─ images/                   # 独立图层素材
│  └─ fonts/                    # 本地字体与许可文件
├─ android/                      # Android 工程
├─ test/app_test.dart            # 目录完整性和用户操作回归
├─ integration_test/            # Android 逐页运行和截图验证
├─ test_driver/capture.dart       # 将测试截图写入项目文档目录
├─ tool/capture.ps1              # 从现有 Android 设备取回截图
└─ docs/
   ├─ ARCHITECTURE.md            # 设计来源、渲染边界和状态流
   ├─ SCREENS.md                 # 按功能归类的截图索引
   ├─ design_manifest.json       # Pixso 页面和画板节点
   └─ screenshots/              # Main App 和 Light Version 截图
```

应用以同一套路由和会话状态驱动两套画板。目录保存文字、颜色、几何和素材引用。Flutter 绘制图层，并挂载输入、导航、搜索和选择操作。[查看架构说明](docs/ARCHITECTURE.md)

## 运行与验证

本项目使用 Flutter 3.47.7 和 Dart 3.13.5 开发。可直接运行在已有 Android 设备。

```powershell
flutter pub get
flutter devices
flutter run -d emulator-5554
```

首次进入引导页，点 **Skip** 打开登录。输入格式有效的邮箱与至少 6 位密码，即可走本地演示流程。注册或重置密码时可以输入任意 4 位演示验证码。身份验证后的新 PIN 使用 5 位数字。首页右上方的菜单可进入健身房、聊天和显示模式。进入 **Display mode → Design source** 可切换参考画板。

```powershell
flutter analyze
flutter test --concurrency=1
powershell -ExecutionPolicy Bypass -File tool/capture.ps1 -Device emulator-5554
```

截图脚本使用指定的已连接 Android 设备并保持设备显示尺寸。图片表格排版参考 [Streamero 的项目说明](https://github.com/282207134/StreameroStreaming/blob/main/README.md)。

在 Android 11 x64 模拟器上验证了预约确认流程及全部 102 个画板状态。Flutter 静态分析和登录、首页导航组件测试均已通过。

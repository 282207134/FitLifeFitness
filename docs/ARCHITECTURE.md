# FitLife 架构说明

## 设计来源

| Pixso 页面 | 节点 | 用途 |
| --- | --- | --- |
| Main App | `35:1128` | 默认外观，51 个移动端画板 |
| Fitlife Light Version | `0:1` | 第二套外观，51 个同名移动端画板 |
| Thumbnail | `41:4345` | UI Kit 封面，节点 `41:5631` |

两套移动端画板以同名路由配对。MCP 读出画板坐标、可见图层、文字范围样式和剪裁区域。相同的画板布局与图层素材共用一份数据。Flutter 负责文字、简单几何、控件、状态和导航。照片、复杂矢量、渐变和蒙版按独立图层导出。个别组合图层通过画板预览裁取单独的图标或照片区域。两套来源共用 64 份布局记录。

## 页面如何运行

```mermaid
flowchart LR
    A[main.dart 初始化] --> B[BoardCatalog]
    B --> C[按路由和设计来源选择画板]
    D[FitLifeApp 会话和导航] --> C
    C --> E[FitLifeScreen 渲染]
    F[页面控件和表单] --> E
    E -->|点击和输入| D
```

1. `main.dart` 初始化全屏和 `BoardCatalog`。目录只在启动时读取。
2. `app.dart` 管理当前路由、返回栈、设计来源和会话。页面行为经统一的动作入口更新状态。
3. `flow/controls.dart` 按路由声明命中区域和文本输入框。UI 在原始设计坐标内布局，并等比适配窗口。主内容较长的页面可以滚动，首页与个人中心的底部导航及个人编辑页的保存按钮固定。
4. `design/board.dart` 将图层转换成 Flutter 文字、图形和图片组件。`flow/screen.dart` 在画板上组合原生输入、搜索、选择和导航。
5. Android 截图测试加载两个来源的全部路由，预读当前页面的素材，等待绘制稳定后将实际渲染结果存为 PNG。

## 会话和交付范围

应用使用 Flutter SDK 作为运行时依赖。表单选择、个人数据、消息和预约存放在当前会话。密码完成验证后清除，PIN 随会话释放。预约费、健身历史和教练信息来自示例画板。支付确认、照片选择、播放和呼叫用于展示 UI 流程。

显示模式与画板来源分别切换。深色是 Flutter 运行时对可重绘图层应用的颜色模式。两套 Pixso 截图使用其各自的原始配色。

Android 构建使用本机已验证的 Gradle 8.14、AGP 8.11.1 和 Kotlin 2.2.20 组合。测试使用已连接的 Android 11 x64 模拟器 `emulator-5554`。画板截图以原图纵横比单独保存，避免设备外框和系统栏影响比较。

## 素材与字体

图像来自用户提供的 Pixso UI Kit。项目内保留 Fontshare Satoshi 的 FFL 文本，以及 Poppins、Inter、Manrope 和 Montserrat 的 OFL 文本。字体随本地项目构建嵌入。Satoshi 的原始字体文件用于本地应用开发，公开分发字体文件应按 FFL 条款处理。[Fontshare Satoshi](https://www.fontshare.com/fonts/satoshi)

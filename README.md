# ChirpchumpsBookkeeping 记账APP

一个使用 Flutter 构建的、功能完善的本地记账应用。本项目严格遵循清晰架构 (Clean Architecture)，旨在展示如何在 Flutter 中构建一个可扩展、可维护、可测试的应用程序。

## ✨ 功能亮点 (Features)

- **完整的 CRUD 操作**: 对每一笔交易进行轻松的添加、查看、编辑和删除。
- **分类管理**: 自定义收入和支出分类，让账目井井有条。
- **数据可视化报表**: 通过交互式饼图清晰地分析各项支出的占比。
- **本地持久化存储**: 所有数据安全地存储在设备本地的 SQLite 数据库中，无需联网即可使用。
- **响应式与流畅的 UI**: 简洁明了的界面设计，配合流畅的动画效果，提供出色的用户体验。
- **跨平台支持**: 基于 Flutter 构建，可轻松编译运行于 Android, iOS, Windows, macOS, 和 Linux。

## 🏛️ 架构设计 (Architecture)

本应用遵循**清晰架构 (Clean Architecture)** 的思想，将代码严格分为四个独立的层次，确保了业务逻辑与 UI 和数据源的完全解耦。

```
┌──────────────────────────┐
│        Presentation      │  (UI Layer - Flutter Widgets)
└───────────▲──────────────┘
            │ 状态管理 (Riverpod)
            ▼
┌──────────────────────────┐
│        Application       │  (Business Logic Layer - Services, Controllers)
└───────────▲──────────────┘
            │ 数据抽象 (Repositories)
            ▼
┌──────────────────────────┐
│          Data            │  (Data Access Layer - SQLite, DataSources)
└───────────▲──────────────┘
            │ 数据模型
            ▼
┌──────────────────────────┐
│        Domain            │  (Core Layer - Models, Entities)
└──────────────────────────┘
```

- **Domain Layer**: 应用的核心，定义了最基本的数据模型（如 `Transaction`, `Category`），不依赖任何其他层。
- **Data Layer**: 负责数据的持久化和获取。通过 `Repository` 模式将数据源（`SQLite`）与应用层解耦。
- **Application Layer**: 包含应用的业务逻辑。`Services` 封装核心功能，`Providers` (Riverpod) 负责状态管理和依赖注入。
- **Presentation Layer**: 用户界面层，由 Flutter Widgets 构成，负责展示数据和响应用户输入。

## 📷 页面展示 (Screenshots)

### **首页**
<img width="337" height="755" alt="dashboard" src="https://github.com/user-attachments/assets/fa29decb-ac04-40b9-b0d2-f03d92a4e11c" />

### **添加/编辑页面**
<img width="337" height="755" alt="add-edit" src="https://github.com/user-attachments/assets/abe1a590-d97d-4c47-b0b7-c1b3dc0b767f" />

### **分类页面**
<img width="337" height="755" alt="category" src="https://github.com/user-attachments/assets/640dba25-2fce-4038-9515-45fd2b87777b" />

### **报表页面**
<img width="337" height="755" alt="report" src="https://github.com/user-attachments/assets/d13caa48-cbbb-41d3-b444-93480f2013c1" />


## 🛠️ 技术栈与工具 (Tech Stack & Tools)

- **框架 (Framework)**: [Flutter](https://flutter.dev/)
- **语言 (Language)**: [Dart](https://dart.dev/)
- **架构 (Architecture)**: 清晰架构 (Clean Architecture)
- **状态管理 (State Management)**: [Riverpod](https://riverpod.dev/)
- **本地数据库 (Database)**: [sqflite](https://pub.dev/packages/sqflite) (配合 `sqflite_common_ffi` 实现桌面端支持)
- **图表库 (Charting)**: [fl_chart](https://pub.dev/packages/fl_chart)
- **依赖注入 (Dependency Injection)**: [Riverpod](https://riverpod.dev/)

## 🚀 运行项目 (Getting Started)

在运行此项目之前，请确保您已经安装并配置好了 Flutter 开发环境。

### 1. 克隆仓库

```bash
git clone https://github.com/<您的用户名>/<您的仓库名>.git
cd <您的仓库名>
```

### 2. 安装依赖

```bash
flutter pub get
```

### 3. 环境配置 (桌面端)

本项目使用了 `sqflite` 进行本地数据存储。为了在 **Windows/macOS/Linux** 上运行，需要 C++ 编译工具链。

- **Windows**: 请确保已安装 [Visual Studio](https://visualstudio.microsoft.com/) 并勾选了 **"Desktop development with C++"** 工作负载。
- **macOS/Linux**: 请参考 Flutter 官方文档配置桌面开发环境。

安装完所需工具后，请运行 `flutter doctor` 确保没有环境问题。

### 4. 运行应用

在 VS Code 或 Android Studio 中选择一个目标设备（如 Windows, Android Emulator 等），然后按 `F5` 启动，或在终端中运行：

```bash
flutter run
```

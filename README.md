# 🍳 Skillet

> Turn the groceries you *already have* into breakfast, lunch, and dinner.

Skillet is an iOS app that flips the usual cooking flow around. Instead of picking a recipe and then shopping for ingredients, Skillet starts from what's already in your kitchen — scan a grocery receipt, and it builds a personalized daily menu from your pantry.

Built with SwiftUI for **CS330** as a high-fidelity prototype, themed in Northwestern purple (`#4E2A84`).

English | [中文](#-skillet-中文)

---

## 💡 The Idea

Most recipe apps assume you'll go buy whatever a recipe needs. That wastes time, money, and food. Skillet uses a **"reverse recipe"** approach (SCAMPER → *Reverse*):

```
Scan / Add groceries  →  Pantry  →  Preferences  →  Generate 3 meals  →  Cook  →  Pantry updates
```

You cook with what you have, waste less, and never stare at a full fridge wondering what to make.

---

## ✨ Features

### 📷 Receipt Scanning (real OCR)
- **Scan with Camera** — VisionKit document scanner on device.
- **Choose Photo** — pick a receipt from your photo library.
- **Try Sample Receipt** — a built-in demo receipt for testing, runs the *same* real OCR pipeline.
- On-device text recognition via Apple's **Vision** framework (free, offline, no API key).
- Recognized text is parsed against an ingredient dictionary and categorized into pantry items.

### 🥫 Pantry
- Visual grid of ingredients with **real food photos**.
- Add items manually (search, suggestions, batch add with quantity steppers).
- Remove items via long-press.
- Empty-state guidance when the pantry is empty.

### ✨ Recipe Generation
- Builds **today's menu** with the best-matching recipes for breakfast, lunch, and dinner.
- Ranks recipes by how many pantry ingredients they use (+ cuisine-preference bonus).
- Animated "AI generating" screen.

### 🍽️ Recipes & Cooking
- Recipe cards with **real dish photos**, points, time, and calories.
- Filter by **All / Breakfast / Lunch / Dinner** (instant local filtering).
- Detail page: ingredients split into **"In pantry"** vs **"Need to buy"**.
- Tap **Start Cooking** → a dedicated step-by-step cooking screen with detailed instructions.
- **Mark as Cooked** consumes the matched pantry ingredients and updates your stats.

### 💜 Save & History
- Save recipes (heart) and view them in a **Saved Recipes** screen.
- **Cooking History** logs everything you've cooked, most recent first.
- Tap the **Cooked** / **Saved** stats on the home screen to open each list.

### 👤 Profile & Preferences
- Favorite cuisines (chips), spice level (slider), meal schedule (toggles).
- Streak / cooked / saved stat rings.

### 💾 Persistence
- Pantry, saved recipes, cooking history, stats, and preferences are saved locally (Codable + UserDefaults) and survive app restarts.

### 🎨 Design
- Bright, consistent Northwestern-purple theme across every screen.
- Clean SF Symbols line icons (no emoji), real food photography, custom tab bar with an active-state highlight.

---

## 🛠️ Tech Stack

| Area | Technology |
|------|-----------|
| UI | SwiftUI |
| State | `ObservableObject` + `@Published` (`@MainActor`) |
| OCR | Apple **Vision** (`VNRecognizeTextRequest`) |
| Camera scan | **VisionKit** (`VNDocumentCameraViewController`) |
| Photo picking | **PhotosUI** (`PhotosPicker`) |
| Images | `AsyncImage` + [TheMealDB](https://www.themealdb.com) artwork, with graceful icon fallbacks |
| Persistence | `Codable` + `UserDefaults` |
| Platforms | iOS (primary), also compiles for macOS |

---

## ✅ What's Done

- [x] Full 4-tab app: **Home · Scan · Recipes · Profile**
- [x] Real on-device receipt OCR (camera / photo / sample)
- [x] Ingredient parsing & categorization
- [x] Pantry management (add / batch add / remove)
- [x] Recipe generation across all meal types
- [x] Recipe filtering (All / Breakfast / Lunch / Dinner)
- [x] Recipe detail + dedicated cooking-steps screen with detailed instructions
- [x] Cook loop (consumes pantry ingredients, updates stats)
- [x] Save recipes + Saved list
- [x] Cooking history
- [x] Preferences (cuisines / spice / meal schedule)
- [x] Local persistence across launches
- [x] Real food photos for dishes and ingredients
- [x] Consistent bright UI with SF Symbols icon system

---

## 🚀 Roadmap

- [ ] **Real LLM recipe generation** — create recipes from *any* combination of ingredients (currently a curated catalog with smart matching).
- [ ] **Quantity parsing from receipts** — read "x2", weights, and prices, not just item names.
- [ ] **Freshness & expiry tracking** — remind users before ingredients go bad.
- [ ] **Editable pantry quantities** — adjust amounts, not just add/remove.
- [ ] **Auto shopping list** — from "Need to buy" ingredients across saved recipes.
- [ ] **Nutrition details** — macros and dietary tags.
- [ ] **Backend sync & accounts** — multi-device, cloud storage.
- [ ] **Larger recipe database** — more cuisines and dietary options.

---

## ▶️ Getting Started

1. Open `CS330.xcodeproj` in Xcode.
2. Select the **iPhone 17 Pro Max** simulator (or any iOS device).
3. Press **Run** (⌘R).

> An internet connection is needed to load food photos; without it, the app gracefully falls back to icons.

---

## 📝 Attribution

- Food & ingredient artwork: [TheMealDB](https://www.themealdb.com) (free for development / educational use).
- Icons: Apple **SF Symbols**.

This is a course project (CS330) and is not intended for commercial distribution.

---
---

# 🍳 Skillet （中文）

> 把你**已经有的**食材，变成今天的早餐、午餐和晚餐。

Skillet 是一款 iOS 应用，把常见的做饭流程反过来。与其先选菜谱再去买料，Skillet 从你厨房里**已有的东西**出发——扫一张购物小票，它就能用你的食材生成一份个性化的今日菜单。

使用 SwiftUI 为 **CS330** 课程开发的高保真原型，采用西北大学紫色主题（`#4E2A84`）。

[English](#-skillet) | 中文

---

## 💡 核心理念

大多数菜谱 App 都默认你会按菜谱去采购，这浪费时间、金钱和食物。Skillet 采用**「反向菜谱」**思路（SCAMPER 中的 *Reverse*）：

```
扫描 / 添加食材  →  食材库  →  偏好设置  →  生成三餐  →  烹饪  →  食材库更新
```

用现有食材做饭，减少浪费，再也不用对着满冰箱发愁吃什么。

---

## ✨ 功能

### 📷 小票扫描（真实 OCR）
- **相机扫描** —— 设备端 VisionKit 文档扫描。
- **选择照片** —— 从相册选择小票照片。
- **试用样例小票** —— 内置演示小票，跑的是**同一套**真实 OCR 流程。
- 基于苹果 **Vision** 框架的端上文字识别（免费、离线、无需 API key）。
- 识别文字会与食材字典匹配，自动归类为食材。

### 🥫 食材库
- 带**真实食物照片**的食材网格。
- 手动添加（搜索、建议、批量加并可调数量）。
- 长按删除。
- 食材为空时有引导提示。

### ✨ 菜谱生成
- 为早/午/晚餐分别挑出**最匹配**的菜谱组成今日菜单。
- 按使用了多少现有食材排序（再加上菜系偏好加成）。
- 带「AI 生成中」动画。

### 🍽️ 菜谱与烹饪
- 菜谱卡片配**真实菜品照片**，显示积分、时间、卡路里。
- 支持 **全部 / 早餐 / 午餐 / 晚餐** 即时筛选。
- 详情页把食材分成 **「已有」** 和 **「需购买」**。
- 点 **Start Cooking** → 进入独立的分步烹饪页面，步骤说明详细。
- **标记为已做** 会扣除用到的食材并更新统计。

### 💜 收藏与历史
- 收藏菜谱（爱心），在**收藏列表**查看。
- **烹饪历史**按时间倒序记录你做过的每道菜。
- 点首页的 **Cooked / Saved** 统计即可打开对应列表。

### 👤 个人偏好
- 喜爱菜系（标签）、辣度（滑块）、用餐时间表（开关）。
- 连胜 / 已做 / 收藏 的环形统计。

### 💾 数据持久化
- 食材库、收藏、烹饪历史、统计和偏好都本地保存（Codable + UserDefaults），重启后依然在。

### 🎨 设计
- 全局统一的明亮西北大学紫主题。
- 简洁的 SF Symbols 线性图标（无 emoji）、真实食物摄影、带选中高亮的自定义底部 Tab。

---

## 🛠️ 技术栈

| 模块 | 技术 |
|------|-----------|
| 界面 | SwiftUI |
| 状态 | `ObservableObject` + `@Published`（`@MainActor`） |
| OCR | 苹果 **Vision**（`VNRecognizeTextRequest`） |
| 相机扫描 | **VisionKit**（`VNDocumentCameraViewController`） |
| 选取照片 | **PhotosUI**（`PhotosPicker`） |
| 图片 | `AsyncImage` + [TheMealDB](https://www.themealdb.com) 素材，失败时优雅回退为图标 |
| 持久化 | `Codable` + `UserDefaults` |
| 平台 | iOS（主），同时可编译 macOS |

---

## ✅ 已完成

- [x] 完整的四个 Tab：**首页 · 扫描 · 菜谱 · 我的**
- [x] 端上真实小票 OCR（相机 / 相册 / 样例）
- [x] 食材解析与归类
- [x] 食材库管理（添加 / 批量添加 / 删除）
- [x] 覆盖全餐次的菜谱生成
- [x] 菜谱筛选（全部 / 早 / 午 / 晚）
- [x] 菜谱详情 + 独立的详细分步烹饪页
- [x] 烹饪闭环（扣除食材、更新统计）
- [x] 收藏菜谱 + 收藏列表
- [x] 烹饪历史
- [x] 偏好设置（菜系 / 辣度 / 用餐时间）
- [x] 跨启动的本地持久化
- [x] 菜品与食材的真实照片
- [x] 统一明亮 UI 与 SF Symbols 图标体系

---

## 🚀 未来迭代

- [ ] **真正的 LLM 菜谱生成** —— 用**任意**食材组合即兴生成菜谱（目前是精选菜谱库 + 智能匹配）。
- [ ] **小票数量解析** —— 读取「x2」、重量、价格，而不只是品名。
- [ ] **保鲜期与过期提醒** —— 在食材变质前提醒。
- [ ] **可编辑食材数量** —— 不只是增删，还能调整数量。
- [ ] **自动购物清单** —— 汇总收藏菜谱中「需购买」的食材。
- [ ] **营养信息** —— 营养成分与饮食标签。
- [ ] **后端同步与账号** —— 多设备、云端存储。
- [ ] **更大的菜谱库** —— 更多菜系与饮食选项。

---

## ▶️ 运行方式

1. 用 Xcode 打开 `CS330.xcodeproj`。
2. 选择 **iPhone 17 Pro Max** 模拟器（或任意 iOS 设备）。
3. 按 **运行**（⌘R）。

> 加载食物图片需要联网；无网络时会优雅回退为图标。

---

## 📝 致谢

- 食物与食材图片：[TheMealDB](https://www.themealdb.com)（开发 / 教育用途免费）。
- 图标：苹果 **SF Symbols**。

本项目为课程作业（CS330），不用于商业发布。

# Backpack Battles Remake (Prototype)

一个基于离线资料与提取资源的玩法复现原型，目标是逐步接近原作规则。

## 运行环境
- Godot 4.5.1 (Steam 版)
- 项目目录: `D:\AI\codex\remake_backpack_battles`

## 启动 (GUI)
在 PowerShell 执行:
```powershell
& "E:\SteamLibrary\steamapps\common\Godot Engine\godot.windows.opt.tools.64.exe" --path D:\AI\codex\remake_backpack_battles
```

## 无头测试
```powershell
$env:M1_TESTS='1'; & "E:\SteamLibrary\steamapps\common\Godot Engine\godot.windows.opt.tools.64.exe" --headless --path D:\AI\codex\remake_backpack_battles --quit
$env:M2_TESTS='1'; & "E:\SteamLibrary\steamapps\common\Godot Engine\godot.windows.opt.tools.64.exe" --headless --path D:\AI\codex\remake_backpack_battles --quit
$env:M3_TESTS='1'; & "E:\SteamLibrary\steamapps\common\Godot Engine\godot.windows.opt.tools.64.exe" --headless --path D:\AI\codex\remake_backpack_battles --quit
$env:M4_TESTS='1'; & "E:\SteamLibrary\steamapps\common\Godot Engine\godot.windows.opt.tools.64.exe" --headless --path D:\AI\codex\remake_backpack_battles --quit
```

## 当前功能概览
- 背包基础区为 4x4，可通过“背包类物品”扩展到外部空地
- 购买先入仓库，玩家从仓库选择物品再放入背包
- 功能格 `* / D / T` 仅在悬停物品时显示来源
- 商店稀有度权重、特殊回合保底、折扣与背包保底
- 宝藏出现规则（进店出现，刷新不出现）
- 交易系统（基于背包内加成物品的概率）
- 战斗原型（冷却/耐力/命中/暴击/护盾等简化逻辑）
- 调试面板显示宝藏/交易概率与触发来源

## 数据与资源
- CSV 数据: `docs/` (物品/配方/规则/回合等)
- 提取资源: `extracted_pck/`
- 图标映射:
  - 缺失列表: `docs/icon_missing_list.md`
  - 手动映射: `docs/icon_manual_map.csv`

## 操作说明 (简版)
- 购买物品: 进入仓库
- 从仓库取出: 点击仓库条目，进入“待放置”
- 放入背包: 点击背包格子放置
- 从背包取下: 自动回仓库
- “Store Held”: 将待放置物品送回仓库

## 调试面板
商店栏底部显示:
- 宝藏概率（徽章/其他）与本回合命中类型
- 交易概率与触发来源
- 当前交易条目（若生成）
- 子职业联动列表

## 备注
- `#` 表示占位，`* / D / T` 表示功能格（可越界）
- 多格物品显示全部占用格的图标/简称
- “一袋石头”可使投掷类物品重复触发（原型规则）

# Kindle 数独（越狱版 KUAL 扩展）

一个为电子墨水屏设计的数独游戏：纯黑白界面、无动画、只重绘发生变化的格子，自带 500 道分级题目，完全离线。

## 五档难度

| 难度 | 提示数 | 需要的技巧 |
|---|---|---|
| 入门 | 40–45 | 基础排除（唯一数） |
| 简单 | 32–36 | 显性/隐性唯一数 |
| 中等 | 24–32 | 区块排除、显性数对 |
| 困难 | 24–31 | 隐性数对、三数组、四数组、X-Wing、剑鱼、XY-Wing |
| 专家 | 23–32 | 以上技巧都解不开，需要链式推理或试数 |

每档 100 题，每题都只有唯一解，难度由逻辑求解器按「解题所需的最难技巧」判定。每次开局还会对题目做随机的数字置换、行列交换和转置，所以实际上几乎不会遇到重复盘面。

## 功能

- 点格子 → 点数字填入；数字键下方显示该数字还剩几个
- 笔记（候选数）模式，填数后自动清掉同行/列/宫的相关笔记
- 撤销、擦除、提示、检查错误
- 「即时查错」开关：开启时填错立即划线并计数
- 自动保存进度，随时退出后可「继续游戏」
- 各难度的胜局数与最佳用时
- 中文 / English 界面切换
- 计时按分钟刷新（避免墨水屏频繁闪烁），休眠时间不计入

## 安装

[下载 Kindle 安装包（kindle-sudoku-kual.zip）](https://github.com/hadronliu/kindle-sudoku/releases/latest/download/kindle-sudoku-kual.zip)

前提：Kindle 已越狱，并已安装 **KUAL**（Kindle Unified Application Launcher）。

1. 用 USB 把 Kindle 连接到电脑。
2. 解压 `kindle-sudoku-kual.zip`，把里面的 `extensions/sudoku` 文件夹复制到 Kindle 根目录的 `extensions/` 里，最终路径应为 `extensions/sudoku/config.xml`。
3. 弹出 Kindle，打开 KUAL → **Sudoku** → **Play Sudoku**。

## 菜单项

| 菜单 | 作用 |
|---|---|
| Play Sudoku | 自动选择：优先全屏应用模式，不可用时改用浏览器 |
| Play (full-screen app mode) | 通过系统的 WAF 容器（`mesquite`）全屏运行 |
| Play (in the Kindle browser) | 在本机 `127.0.0.1:8384` 起一个小服务（busybox httpd），用 Kindle 自带浏览器打开 |
| Stop / clean up | 关闭本地服务并移除应用注册 |

## 兼容性与排错

- **全屏应用模式**依赖 `/usr/bin/mesquite`，旧一些的固件（大致 5.16.3 之前）有；新固件把它换掉了，此时会自动改走浏览器模式。
- **浏览器模式**需要系统里有带 `httpd` 的 busybox；没有时会退回 `file://` 地址，部分固件的浏览器会拒绝打开本地文件。
- 启动不了时，看 `extensions/sudoku/sudoku.log`，里面记录了每一步做了什么、哪一步失败。
- 退出：主菜单里的「退出游戏」；如果没有反应，点屏幕顶部呼出工具栏后按主页键。
- 游戏本体是单个文件 `extensions/sudoku/app/index.html`，也可以直接在电脑或手机浏览器里打开玩。

## 卸载

先在 KUAL 里点一次 **Stop / clean up**，再删除 `extensions/sudoku` 文件夹。

## 游戏截图

![数独棋盘](screenshot-game.png)

![难度菜单](screenshot-menu.png)

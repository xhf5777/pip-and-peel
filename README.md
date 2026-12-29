# Pip & Peel　果市木刻铺

一间印铺，八块果版，三张等着交货的海报。先试工单 0412。按 Enter 开门，按 3、Enter 印无花果。还剩一份墨。按 4 选梨，预览从 7 变到 12。梨的 3 印加上换果种的 2 印，合计 5 印。再按 Enter 才扣墨。

## 启动

请用 Godot 4.5.1 Standard（构建 f62fdbde1，GL Compatibility）。解压到可写目录，在项目管理器导入 starter/project.godot 或 reference/project.godot，打开后按 F5。也可从本文件所在目录运行以下命令。将 godot 换成本机的引擎名或绝对路径。两个工程彼此独立，不需要插件、网络、账号或额外字体。

    godot --path starter
    godot --path reference

给解题者《委托书.md》和 starter 即可。起点工程只展示工单与初始手牌。用左右键或加减按钮切换编号，用数字 1 到 4 或点击选牌。切号时选择会清空。完整玩法、对照答案和测试在其余文件中，供评测方保留。

## 参考版操作

- 封面用方向键选工单。Enter 或 Start printing 开始。
- 用数字 1 至 4 或方向键选版，按 Enter 或空格印刷。鼠标或触控先选版，再按 Print。手指移出原按钮即取消本次按压。印数预览已包括换果奖励。
- U 撤销本班上一步，E 换班。还有可打的牌时须确认，第四班结束时按当前成绩结算。R 请求重开，Esc 取消或返回。D 看牌库，H 看规则，M 切换压印动效。Tab 和 Shift+Tab 移动焦点，Enter 执行焦点操作。
- 达标后先按 1 至 3 选新版并确认，再按 1 至 8 选被替换的位置并确认。换版前可按 Esc 重新选择。完成或失败后按 Enter 重试，按 N 回封面选下一号。
- 桌面默认窗口为 1152 × 720。较窄时窗口会重排，竖屏分两列放置手牌，窄横屏将工单和手牌分列。游戏界面用英文，规则和验收说明用中文。

## 离线复测

前两条只需引擎。最后一条用 Python 标准库独立计算每次操作，和随附的 runs.json 逐字比较。请保留该文件，缺失时 Python 脚本会重建测试输入。

    godot --headless --path reference --script res://tests/run.gd
    godot --headless --path reference --script res://tests/sheets.gd
    python3 -B reference/tests/independent.py

在 macOS 15.5 arm64、Godot 4.5.1、Python 3.9.22 下运行，三条命令都返回 0。run.gd 在 604 局中核对了 14,899 次印刷和 3,585 次回收洗牌，末行为 `groups=7 checks=157515 failed=0`。sheets.gd 对七种尺寸做了 28 次通关回放，末行为 `checks=230276  failed=0`。Python 输出为 `Agreed on 151 books x 4 pairs x 3 orders`。原始输出和图形复现命令见 [运行记录](tests/evidence/运行记录.md)。

## 验收时先看哪里

1. [委托书](委托书.md) 定义 R1 至 R6。[试玩与验收](tests/试玩与验收.md) 给出不用读代码就能复做的完整路线、失败反例和百分制评分。第一局逐手答案在 [0412 工单](tests/工单0412.md)。
2. [实际画面](tests/live/) 来自引擎视口。先看 shop、fig、bonus、pear、dry、reject 和 undo。再看 pick、swap、trade、won 和 lost，分别核对升级、替换、交货与失败。另附竖屏、横屏、窗口转向和起点工程的对照图。
3. [设计与试验记录](设计与试验记录.md) 说明选牌策略、界面修订和试玩范围。[素材来源与使用权](素材来源与使用权.md) 说明制作工具、素材和使用范围。

参考工程中，stock.gd 定义牌表和洗牌，table.gd 管理牌堆与结算，paper.gd 管理窗口和输入，shop.gd 处理选择、操作与对话框，ink.gd 绘图。运行游戏时不读取测试答案。

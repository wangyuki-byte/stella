# 星璃 · 家具

> 当前目录为 **75件** 家具：客栈、茶铺、绸庄三座建筑与其室内、全部门/建筑/楼梯/餐具，以及星币经济已移除；剩余家具共用 `scripts/prefabs/stella_decor_furniture.lua` 一个合并 prefab 文件。下文保留初版 60 件的制作历史，其中“床椅仅装饰”等旧边界已被后续扩展替代。

已完成 60 件独立设计、真实 AI 原图、透明贴图、独立自包含 prefab、placer、库存图标和配方。原版动画参考已拆解，最终动画包包含真实 `build.bin`、`anim.bin`、`atlas-0.tex`，不使用占位图或 PNG 改后缀。

## 分类与游戏入口

| 类别 | 数量 | 示例 |
| --- | ---: | --- |
| 庭院栅栏、门、屏风 | 10 | 桃瓣矮篱、玉兔望月门、折枝海棠屏 |
| 储物、衣柜、收纳柜 | 10 | 莲瓣抱珠柜、海棠圆角衣橱、九格药香柜 |
| 坐卧家具、桌案 | 10 | 海棠扶手椅、合欢纱帐床、曲水流杯案 |
| 灯笼、灯具、挂饰 | 10 | 玉兔莲灯、云阶灯塔、玉珮风铃 |
| 园艺陈设 | 10 | 梅影盆景、葡枝秋千架、竹节滴泉台 |
| 中式装饰建筑与商铺 | 10 | 杏雨客栈、莲风茶亭、桃酥点心铺 |

配方单独放在 **“家具装饰”** 栏，紧邻已有 `STELLA` 栏。现有栏在代码中文名称为“星璃”，使用星源图标，原名称没有改动。新栏使用莲瓣抱珠柜的真实库存图标。

所有配方为星璃角色专属，使用普通原版资源，可直接建造；全部家具可检查、可锤拆，锤拆返还完整原材料。

## 功能及明确边界

- 10 个储物家具使用原版 3×3 九格容器，库存由原版组件保存，拆除掉出全部内容。
- 8 件灯具提供常亮暖光，不需要燃料或周期任务；其余两件挂饰不发光。
- 5 段围栏有碰撞、寻路墙；4 个门可右键切换、同步碰撞并保存开关状态，已检查晚加入客机初始快照和拆除清理。
- 桌椅、床、秋千、客栈、亭子等以装饰为主，不新增人物坐卧动作或可进入的室内场景。
- 视觉开合使用单张完整贴图套原版动画时序与仿射变化，**不是独立门扇/柜盖的分层铰链动画**。需要更细开态美术时可提供 `<prefab>__open.png`；不把本次单图方案宣称为已完成分层动画。

## 预览与素材

- `previews/contact-01.png` 至 `contact-06.png`：各类别的完整艺术接触表，已离线审图。
- `previews/world_contact.png`：从真实编译包解码绘制的统一世界尺度预览；宽画布避免长围栏、低矮店铺被预览裁切。
- `previews/crafting_filter_icons.png`：使用真实 TEX 图标绘制的离线小尺寸可读性预览，非游戏截图。
- `catalog.json` / `prompts.md`：60 件规格、完整提示词和原材料成本。
- `sprites/`：60 张最终透明 sprite。
- `runs/`：真实生图原图及脱敏请求记录；正式素材为 36 件 GPT、24 件 Gemini。
- `source_selections.json`：两张多实例返回图选取一个完整实例的裁切记录，原图保持不变。
- 原版对照清单位于 `../../tools/stella_decor/reference_manifest.json`。

## 本轮尺寸、亮度和交互修正

- 所有配方／库存 TEX 和图标预览均为真实 **64×64**，只从高清原稿缩略一次，保留四像素透明边距。
- 世界贴图重新从保留的 API 原图抠出，保留原生前景像素；不再先缩成 512／768 后在游戏里硬拉大。世界尺寸按原版同类正常姿态重新校准，并写入动画几何坐标，未加统一 `SetScale`。例：椅子 160→280、衣橱 280→520、客栈 320→920（像素世界坐标）。
- 对原稿做保留色相和透明度的柔和高光压缩，暗描边保持清晰；8 个灯移除额外 `SetLightOverride(.15)`，保留真正的暖光 Light。
- 原生成网格的两片三角形绕序为负，与原版正绕序相反。本轮已对每片三角形交换完整顶点及其 UV，对全部 60 包增加正绕序断言。这修正的是资产级鼠标命中风险，不靠补 tag 或强制 BB 选择掩盖。
- 真正的 Lua 动作收集／执行链已回归通过：60 件检查与锤拆、10 个九格柜开关、4 个门重复切换。测试调用安装版组件与动作注册，原生实体／网络／HUD 用模拟原语，**不等于 C++ 鼠标射线已经实机验证**。
- [修复前后同尺度预览](previews/bugfix_comparison.png)。预览读取真实 TEX mipmap，避免高分辨率图在离线小图中产生采样锯齿。

更新后须完全退出客户端并重新启动世界／服务器，让旧纹理与动画缓存重新加载。本轮未删除或修改实际存档。

## 已执行的验证

- 60 套动画 ZIP、60 套库存 TEX/XML 全部生成并通过二进制格式、CRC、clip、方向、图集、mipmap、源像素 hash 和 Lua 交叉检查。
- 61 份新增 Lua（60 prefab + 1 hook）通过 Lua 5.1 语法检查。
- 独立验收：**572 项通过，0 项失败，完整验收通过**；60 个客户端和 60 个服务端构造均通过，包含配方排序、储物、门状态和存档回归。
- 报告：`../../tools/stella_decor/validation_report.json`。
- 以上为离线解析及模拟引擎检查，**尚未进行实际游戏渲染或多人联机实测**。

## 修改后重建

在 mod 根目录运行；这些命令只做本地处理，不调用生图 API：

```powershell
python -I -X utf8 tools/stella_decor/prefab_pipeline.py
python -I -X utf8 tools/stella_decor/animation_pipeline.py build
python -I -X utf8 tools/stella_decor/animation_pipeline.py check
python -I -X utf8 tools/stella_decor/animation_pipeline.py preview
python -I -X utf8 tools/stella_decor/prefab_pipeline.py --check --require-assets --selftest
python -I -X utf8 tools/stella_decor/validate_decor.py
python -I -X utf8 tools/stella_decor/check_interactions_engine.py "." "../../data/databundles/scripts.zip"
```

生图节点、预算和凭据安全见根目录 `../../README_生图操作.md`。分享项目或上传创意工坊前必须排除根目录 `生图key.md`。

# 星璃家具生图操作

## 当前100件／商馆扩展

新增40件家具、21种门柜开态、9套室内地板／墙面、26种容器与3种服务背景，使用 `tools/stella_town/generate_assets.py`。这是用户明确新增的工作范围，预算在 `art/stella_town/generation_budget.json` 单独记录为120次；旧60件阶段的68次记录与保护不删除。

第一组 Gemini 本轮返回额度不足后，用户选择继续第二组。第二组模型列表 GET 曾被站点拒绝，但经用户要求的实际 POST 验证，`/v1/images/generations` 和 `/v1/images/edits` 均成功。门柜开态走 edits 上传本项目原图作为参考，只向批准的端点发送，不把凭据写入图像或记录。真实图与修正版本均保留在 `art/stella_town/runs/`。

修正已成功但视觉不合格的图必须显式使用 `--regenerate`，它仍计入总预算，不删除旧成功记录。导入器选择最新成功版本；世界图保留原生像素，64×64配方图标单独缩略。当前室内门按用户要求为端正正面图，出口始终使用原星璃小屋地毯。

下文是原60件阶段的操作历史，不能用它覆盖当前商馆目录和预算。

## 凭据和模型

本项目以根目录 `生图key.md` 中当前保存的端点、key、model 为准。不要使用旧会话记忆中的其它节点，不修改全局 CCS 配置，不把 key 打印到终端、写进提示词、存入请求记录或发送给其它站点。

`tools/stella_decor/generate_images.py` 由主助手直接执行 API 请求，只把 bearer key 发到所选配置端点。下载返回的图片 URL 时不携带 API key。子代理负责设计、动画工具和 Lua 接入，**不使用 DeepSeek**。

本次已经实际验证：

- 第一组 `[生图]gemini-3.1-flash-image` 可通过 `/v1/chat/completions` 生图；`/v1/images/generations` 对该模型返回不支持。
- 第二组 `gpt-image-2.5-sunburst` 可通过 `/v1/images/generations` 生图，输出透明 PNG。正式家具中 36 件由此模型生成；该节点批量途中连续 502 并报告模型通道不可用，按五次失败保护停止，另外 24 件由第一组 Gemini 按同一套提示词补齐。

60 件正式原图和透明 sprite 均已到位，没有用占位图替代；两张返回多个独立实例的原图按 `art/stella_decor/source_selections.json` 裁出一个完整实例，原图保留不变。

端点和 key 始终从文件实时读取；文档不保存 key。

## 原图、提示词和透明贴图

- `art/stella_decor/catalog.json`：60 件独立家具的规格、成本和英文提示词。
- `art/stella_decor/prompts.md`：便于阅读的逐件提示词。
- `art/stella_decor/runs/<批次>/<序号-prefab>/generated.png`：真正由 API 返回的原图。
- 同目录 `metadata.json`：实际模型、请求接口、完整实际提示词、用时和结果，不包含 key。
- `art/stella_decor/sprites/<prefab>.png`：保留原始前景像素、透明通道并压制过亮高光后的正式高清贴图；世界素材不再先縮成 512／768 再放大，只有库存／配方图标缩略一次到 64×64。
- `art/stella_decor/previews/`：离线审图接触表。

原提示词要求透明背景；为支持不能直接返回透明图的模型，脚本在末尾追加纯青色色键背景要求，并排除物件使用青/蓝绿色。第二组若已经返回真实 alpha 则直接保留。后处理只抠背景和调整画布，**不程序绘制替代家具、不把临时测试图冒充 AI 原图**。

## 可重复命令

在本 mod 根目录执行，Python 均使用隔离参数 `-I`：

```powershell
# 单张第二组试图：会真实消耗一次图像请求
python -I -X utf8 tools/stella_decor/generate_images.py --root "." --provider 2 --transport images --probe --concurrency 1 --max-attempts 1

# 为指定目录 ID 生图
python -I -X utf8 tools/stella_decor/generate_images.py --root "." --provider 2 --transport images --only sd01 sd11 --concurrency 2 --max-attempts 2

# 仅生成还没有正式透明贴图的条目
python -I -X utf8 tools/stella_decor/generate_images.py --root "." --provider 2 --transport images --skip-existing --concurrency 4 --max-attempts 60

# 整理各批次的真实原图并生成预览；不会调用 API
python -I -X utf8 tools/stella_decor/normalize_images.py --root "."
```

未检查已有失败原图前，不要直接重跑批量请求。一次运行最多 80 次尝试，整个家具项目按保留的请求目录累计最多 80 次调用；连续失败五次会停止。不得删除历史目录或换输出目录规避预算。需要增加预算时先获得作者明确授权。

## 安全及交付边界

图像响应保存在独立的新请求目录，工具代码放在 `tools/stella_decor/`，不从下载目录执行脚本。游戏运行时不调用 API，也不读取任何 key；最终使用本地动画 ZIP、TEX 和 atlas。所有正式素材需离线检查轮廓、透明边缘、接地及裁切，再验证真实动画包与 Lua prefab/配方加载。

如果之后上传创意工坊或分享整个项目，必须排除 `生图key.md`，不要把凭据随 mod 一起发布。

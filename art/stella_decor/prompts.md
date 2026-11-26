# Stella 甜美中式装饰目录与生图提示词

> 本文保留初版美术规划与实际提示词记录，不代表当前工程仍未接入。60 件已完成生图、代码与资源打包；初始的 512／768 画布及 120–320 高度已在修复中替换为原生分辨率和按原版校准的世界尺寸。当前规格以 [catalog.json](catalog.json) 为准，配方／库存图标为 64×64，完成情况与边界见 [README](README.md)。

本文件与 `catalog.json` 一一对应：精确 **60 件**，编号 `sd01` 至 `sd60`，六类各 10 件。下面每件均提供可单独复制的**完整英文提示词**，不需要再拼接公共风格段。

## 范围与字段约定

- 只交付美术目录和提示词；未读取密钥、未调用生图 API、未生成图片、未改 Lua、未制作工具。实际生图由主助手处理。
- 已核对现有家具名称和 prefab，避开粉色沙发、粉色小床、厨房储物柜、粉色衣柜、玫瑰书架、书桌、下午茶桌、梳妆台、垂吊花盆、花卉挂画、炼金工作柜、天文望远镜、星月帷幔床、玫瑰沙发、温室花架、储藏货架，以及星星灯、星辰宝匣、木桶、花之屋等名称。每件以结构、用途和轮廓独立设计，不用换色变体凑数。
- `reference_prefab` 全部是**原版参考候选，待工具代理核验**，不代表已经核验存在、动画 bank/build 或组件行为能直接复用，也不是新物件的外观模板。
- `width` / `height` 是目标 PNG 画布像素，普通物件 512、大件 768；`world_height` 是下游动画管线的目标游戏显示高度参考，范围 120–320，不是物理碰撞高度或已确认的 Transform 比例。
- `pickup_materials` 使用原版资源 prefab 名和正整数数量，作为回收/捡拾材料建议；不等同于已实现配方、拾取动作或回收逻辑。
- 所有条目保留 `light_radius` 和 `storage_slots`：非灯半径为 0、非储物槽数为 0；8 件灯半径 2–4；10 件储物均 9 槽；2 件无光挂饰明确为 `decor`。
- 坐卧、桌案、园艺及多数建筑为 `decor`，只描述外观，不承诺坐卧、生产、声音、邮件、进入或室内玩法。`sd51`–`sd60` 仅制作完整建筑/商铺外观；开放亭是一件外部建筑，不是室内场景。
- 花卉、水纹、光芯、动物浮雕、固定陈列物、挂饰支架均限定在本物件内，与主体连接；不添加任意背景物件。屋檐、枝尖、脚座、把手不得裁切。
- 家具主体及附属植物、水、灯光均禁止 teal / turquoise / cyan / blue-green，保留樱粉、奶白、浅木与少量金，不让主体颜色干扰主助手的抠图流程。
- 提示词末尾要求**透明 RGBA alpha 背景**。纯白仅作为无法直接生成透明图时的后处理备用；取得透明 alpha 后再交动画管线。目录没有指定其他背景物件或背景场景。

## 共用视觉规则

单个完整 2D DST 手绘物体；甜美樱粉、奶白、浅木、少量金；深褐不规则轮廓、扁平水彩明暗；约 30 度俯视的前右三分之四视角；底部居中接地；完整轮廓留白；无场景、人、文字、水印、照片或 3D 渲染。以下 60 条已各自完整包含这些约束及 alpha 背景结尾。

## 分类索引

| 类别 | 编号 | 数量 |
| --- | --- | --- |
| 庭院栅栏/门/屏风 | sd01–sd10 | 10 |
| 储物/衣柜/柜 | sd11–sd20 | 10 |
| 坐卧/桌案 | sd21–sd30 | 10 |
| 灯笼/灯具/挂饰 | sd31–sd40 | 10 |
| 园艺陈设 | sd41–sd50 | 10 |
| 中式装饰建筑与商铺 | sd51–sd60 | 10 |

**合计：60 件；60 个唯一名称；60 个唯一英文 prefab；60 条完整英文提示词。**

## 庭院栅栏/门/屏风

### sd01 · 桃瓣矮篱

- prefab: `stella_decor_peach_petal_fence`; kind: `fence`.
- Canvas: 512 x 512 px; world_height: 135; light_radius: 0; storage_slots: 0.
- reference_prefab: `fence` (VANILLA CANDIDATE; PENDING TOOL-AGENT VERIFICATION).
- pickup_materials (proposed): `boards` x 2, `twigs` x 2.
- Design: 交错桃瓣形竖板与花苞柱头形成起伏矮篱，空隙清楚，适合花圃边界。

```text
One short Chinese garden fence section with five overlapping peach-petal pickets, two blossom-bud post finials and a curved lower rail. Pale wood grain shows beneath blush petal tips and cream collars. Small gold pins join the rails; open gaps clearly separate the pickets. Include both complete grounded posts, not an entire enclosure. Render one complete isolated 2D Don't Starve Together hand-painted game object, never a scene or a set. Sweet Chinese design in cherry-blossom pink, creamy white, pale wood and tiny gold accents; irregular deep-brown outlines, flat watercolor shading and readable sprite details. Do not use teal, turquoise, cyan or blue-green on the object, including its plants, water and light. Approximately 30-degree overhead three-quarter view, front and right side visible; bottom-centered ground contact, complete silhouette and generous clear padding, no cropped eaves or parts. Transparent background; no scenery, people, text, lettering, watermark, photographs or 3D rendering. Output RGBA with transparent alpha background; if unavailable, output pure white for later alpha extraction.
```

### sd02 · 如意绦结栏

- prefab: `stella_decor_ruyi_knot_fence`; kind: `fence`.
- Canvas: 512 x 512 px; world_height: 140; light_radius: 0; storage_slots: 0.
- reference_prefab: `fence` (VANILLA CANDIDATE; PENDING TOOL-AGENT VERIFICATION).
- pickup_materials (proposed): `boards` x 2, `rope` x 1.
- Design: 双如意木曲线被绦结浮雕束起，圆柱脚与通透曲线区别于普通竖板篱。

```text
One low Chinese railing made of two mirrored ruyi-shaped wooden curves joined by a carved braided-knot medallion. Round end posts and a straight lower stretcher rest on squat cylindrical feet. Blush cord relief and cream cuffs soften pale timber. Keep large open spaces inside the curves; no adjoining fence sections. Render one complete isolated 2D Don't Starve Together hand-painted game object, never a scene or a set. Sweet Chinese design in cherry-blossom pink, creamy white, pale wood and tiny gold accents; irregular deep-brown outlines, flat watercolor shading and readable sprite details. Do not use teal, turquoise, cyan or blue-green on the object, including its plants, water and light. Approximately 30-degree overhead three-quarter view, front and right side visible; bottom-centered ground contact, complete silhouette and generous clear padding, no cropped eaves or parts. Transparent background; no scenery, people, text, lettering, watermark, photographs or 3D rendering. Output RGBA with transparent alpha background; if unavailable, output pure white for later alpha extraction.
```

### sd03 · 海棠漏窗栏

- prefab: `stella_decor_begonia_lattice_fence`; kind: `fence`.
- Canvas: 512 x 512 px; world_height: 155; light_radius: 0; storage_slots: 0.
- reference_prefab: `fence` (VANILLA CANDIDATE; PENDING TOOL-AGENT VERIFICATION).
- pickup_materials (proposed): `boards` x 3, `twigs` x 1.
- Design: 奶白矩框嵌四瓣海棠漏窗，中心浅木斜格留出花瓣形空隙。

```text
One rectangular Chinese fence panel built around a large four-lobed begonia opening. Pale wooden diagonal lattice fills only its center, leaving open petal-shaped gaps. Cream outer rails, blush inner molding, square end posts and broad low foot blocks give it a crisp silhouette. Use tiny gold corner pegs, never written ornament. Render one complete isolated 2D Don't Starve Together hand-painted game object, never a scene or a set. Sweet Chinese design in cherry-blossom pink, creamy white, pale wood and tiny gold accents; irregular deep-brown outlines, flat watercolor shading and readable sprite details. Do not use teal, turquoise, cyan or blue-green on the object, including its plants, water and light. Approximately 30-degree overhead three-quarter view, front and right side visible; bottom-centered ground contact, complete silhouette and generous clear padding, no cropped eaves or parts. Transparent background; no scenery, people, text, lettering, watermark, photographs or 3D rendering. Output RGBA with transparent alpha background; if unavailable, output pure white for later alpha extraction.
```

### sd04 · 竹节团扇篱

- prefab: `stella_decor_bamboo_fan_fence`; kind: `fence`.
- Canvas: 512 x 512 px; world_height: 145; light_radius: 0; storage_slots: 0.
- reference_prefab: `fence` (VANILLA CANDIDATE; PENDING TOOL-AGENT VERIFICATION).
- pickup_materials (proposed): `twigs` x 4, `rope` x 1.
- Design: 三片半圆扇形竹编片跨在竹节柱之间，宽绳绑扎与放射扇骨清楚可辨。

```text
One Chinese bamboo fence section with three semicircular woven fan inserts along a horizontal rail. Broad radial ribs replace ordinary pickets. Segmented pale bamboo posts carry thick blush silk ties, cream woven fan faces and small gold binding studs. A continuous lower rail and flat post feet keep all pieces connected and grounded. Render one complete isolated 2D Don't Starve Together hand-painted game object, never a scene or a set. Sweet Chinese design in cherry-blossom pink, creamy white, pale wood and tiny gold accents; irregular deep-brown outlines, flat watercolor shading and readable sprite details. Do not use teal, turquoise, cyan or blue-green on the object, including its plants, water and light. Approximately 30-degree overhead three-quarter view, front and right side visible; bottom-centered ground contact, complete silhouette and generous clear padding, no cropped eaves or parts. Transparent background; no scenery, people, text, lettering, watermark, photographs or 3D rendering. Output RGBA with transparent alpha background; if unavailable, output pure white for later alpha extraction.
```

### sd05 · 云头瓦檐栏

- prefab: `stella_decor_cloud_tile_fence`; kind: `fence`.
- Canvas: 512 x 512 px; world_height: 150; light_radius: 0; storage_slots: 0.
- reference_prefab: `wall_stone` (VANILLA CANDIDATE; PENDING TOOL-AGENT VERIFICATION).
- pickup_materials (proposed): `cutstone` x 2, `boards` x 1.
- Design: 奶白实心矮墙覆樱粉瓦帽，卷云收头与浅木云纹墙心形成小巧边栏。

```text
One short solid Chinese courtyard boundary panel, not a whole enclosure: cream plaster on a narrow stone plinth, a shallow blush tile cap and curled cloud end crests. A recessed pale-wood cloud medallion decorates the center. Keep the mass compact, with the entire capped top visible and sparse tiny gold fasteners. Render one complete isolated 2D Don't Starve Together hand-painted game object, never a scene or a set. Sweet Chinese design in cherry-blossom pink, creamy white, pale wood and tiny gold accents; irregular deep-brown outlines, flat watercolor shading and readable sprite details. Do not use teal, turquoise, cyan or blue-green on the object, including its plants, water and light. Approximately 30-degree overhead three-quarter view, front and right side visible; bottom-centered ground contact, complete silhouette and generous clear padding, no cropped eaves or parts. Transparent background; no scenery, people, text, lettering, watermark, photographs or 3D rendering. Output RGBA with transparent alpha background; if unavailable, output pure white for later alpha extraction.
```

### sd06 · 玉兔望月门

- prefab: `stella_decor_moon_rabbit_gate`; kind: `gate`.
- Canvas: 768 x 768 px; world_height: 260; light_radius: 0; storage_slots: 0.
- reference_prefab: `fence_gate` (VANILLA CANDIDATE; PENDING TOOL-AGENT VERIFICATION).
- pickup_materials (proposed): `cutstone` x 3, `boards` x 2.
- Design: 完整圆月门框落在双石座上，下圈玉兔浮雕相望，中央保留通行开口。

```text
One freestanding Chinese moon gate with a broad circular cream frame, pale wooden inner rim and two stone plinths. Two small carved rabbit reliefs face each other on its lower frame; they are attached ornaments, never living animals. A blush crescent crowns the ring. Preserve an empty central passage and show the entire ring and bases. Render one complete isolated 2D Don't Starve Together hand-painted game object, never a scene or a set. Sweet Chinese design in cherry-blossom pink, creamy white, pale wood and tiny gold accents; irregular deep-brown outlines, flat watercolor shading and readable sprite details. Do not use teal, turquoise, cyan or blue-green on the object, including its plants, water and light. Approximately 30-degree overhead three-quarter view, front and right side visible; bottom-centered ground contact, complete silhouette and generous clear padding, no cropped eaves or parts. Transparent background; no scenery, people, text, lettering, watermark, photographs or 3D rendering. Output RGBA with transparent alpha background; if unavailable, output pure white for later alpha extraction.
```

### sd07 · 双鱼环扣门

- prefab: `stella_decor_twin_fish_gate`; kind: `gate`.
- Canvas: 768 x 768 px; world_height: 235; light_radius: 0; storage_slots: 0.
- reference_prefab: `fence_gate` (VANILLA CANDIDATE; PENDING TOOL-AGENT VERIFICATION).
- pickup_materials (proposed): `boards` x 4, `goldnugget` x 1.
- Design: 无顶双扇门的锦鱼浮雕环绕中央金环扣，下半门板为通透竹格。

```text
One closed Chinese double-leaf garden gate without a roof, with an arched lintel and two footed square posts. Each cream leaf carries a blush carved koi; their tails surround small gold ring pulls. Coarse bamboo lattice fills the lower panels. Emphasize the center door seam and sculpted fish, never live fish or lettering. Render one complete isolated 2D Don't Starve Together hand-painted game object, never a scene or a set. Sweet Chinese design in cherry-blossom pink, creamy white, pale wood and tiny gold accents; irregular deep-brown outlines, flat watercolor shading and readable sprite details. Do not use teal, turquoise, cyan or blue-green on the object, including its plants, water and light. Approximately 30-degree overhead three-quarter view, front and right side visible; bottom-centered ground contact, complete silhouette and generous clear padding, no cropped eaves or parts. Transparent background; no scenery, people, text, lettering, watermark, photographs or 3D rendering. Output RGBA with transparent alpha background; if unavailable, output pure white for later alpha extraction.
```

### sd08 · 桃笺花格门

- prefab: `stella_decor_peach_lattice_gate`; kind: `gate`.
- Canvas: 768 x 768 px; world_height: 270; light_radius: 0; storage_slots: 0.
- reference_prefab: `fence_gate` (VANILLA CANDIDATE; PENDING TOOL-AGENT VERIFICATION).
- pickup_materials (proposed): `boards` x 4, `silk` x 2, `rocks` x 2.
- Design: 小歇山檐罩住双扇菱格门，门心桃花绢面与完整翘檐、柱脚一同保留。

```text
One compact Chinese garden gate with closed double leaves, diamond fretwork and peach-blossom silk insets. A miniature blush-tiled hip-and-gable roof has lifted cream eaves, pale timber brackets and a rounded ridge bead. Show both posts, threshold, small gold hinges and every projecting roof tip. No adjoining walls or entrance courtyard. Render one complete isolated 2D Don't Starve Together hand-painted game object, never a scene or a set. Sweet Chinese design in cherry-blossom pink, creamy white, pale wood and tiny gold accents; irregular deep-brown outlines, flat watercolor shading and readable sprite details. Do not use teal, turquoise, cyan or blue-green on the object, including its plants, water and light. Approximately 30-degree overhead three-quarter view, front and right side visible; bottom-centered ground contact, complete silhouette and generous clear padding, no cropped eaves or parts. Transparent background; no scenery, people, text, lettering, watermark, photographs or 3D rendering. Output RGBA with transparent alpha background; if unavailable, output pure white for later alpha extraction.
```

### sd09 · 折枝海棠屏

- prefab: `stella_decor_begonia_branch_screen`; kind: `decor`.
- Canvas: 768 x 768 px; world_height: 230; light_radius: 0; storage_slots: 0.
- reference_prefab: `fence` (VANILLA CANDIDATE; PENDING TOOL-AGENT VERIFICATION).
- pickup_materials (proposed): `boards` x 3, `silk` x 2.
- Design: 三折绢屏呈浅折线，一枝海棠跨过三扇，圆木框与云脚强调独立落地。

```text
One freestanding three-panel Chinese folding screen in a shallow zigzag, with rounded pale-wood frames and short cloud feet. A single flowering begonia branch crosses all cream silk panels, using broad blush blossoms and slender brown twigs without calligraphy. Clearly show hinges, frame thickness and each supporting foot; the botanical painting is integral. Render one complete isolated 2D Don't Starve Together hand-painted game object, never a scene or a set. Sweet Chinese design in cherry-blossom pink, creamy white, pale wood and tiny gold accents; irregular deep-brown outlines, flat watercolor shading and readable sprite details. Do not use teal, turquoise, cyan or blue-green on the object, including its plants, water and light. Approximately 30-degree overhead three-quarter view, front and right side visible; bottom-centered ground contact, complete silhouette and generous clear padding, no cropped eaves or parts. Transparent background; no scenery, people, text, lettering, watermark, photographs or 3D rendering. Output RGBA with transparent alpha background; if unavailable, output pure white for later alpha extraction.
```

### sd10 · 漏月团扇屏

- prefab: `stella_decor_moon_fan_screen`; kind: `decor`.
- Canvas: 512 x 512 px; world_height: 220; light_radius: 0; storage_slots: 0.
- reference_prefab: `fence` (VANILLA CANDIDATE; PENDING TOOL-AGENT VERIFICATION).
- pickup_materials (proposed): `boards` x 2, `silk` x 2.
- Design: 巨型绢团扇固定在弯月木托上，荷叶绣面与双宽脚区别于空心月门。

```text
One oversized circular Chinese silk-fan screen fixed in a crescent-shaped pale wooden cradle with two broad feet. Its cream translucent membrane bears sparse blush lotus-leaf embroidery, a thick rim and tiny gold hub. Offset the cradle below the circle. The fan center is solid silk, not a passage or a floating wall picture. Render one complete isolated 2D Don't Starve Together hand-painted game object, never a scene or a set. Sweet Chinese design in cherry-blossom pink, creamy white, pale wood and tiny gold accents; irregular deep-brown outlines, flat watercolor shading and readable sprite details. Do not use teal, turquoise, cyan or blue-green on the object, including its plants, water and light. Approximately 30-degree overhead three-quarter view, front and right side visible; bottom-centered ground contact, complete silhouette and generous clear padding, no cropped eaves or parts. Transparent background; no scenery, people, text, lettering, watermark, photographs or 3D rendering. Output RGBA with transparent alpha background; if unavailable, output pure white for later alpha extraction.
```

## 储物/衣柜/柜

### sd11 · 莲瓣抱珠柜

- prefab: `stella_decor_lotus_orb_cabinet`; kind: `storage`.
- Canvas: 512 x 512 px; world_height: 150; light_radius: 0; storage_slots: 9.
- reference_prefab: `treasurechest` (VANILLA CANDIDATE; PENDING TOOL-AGENT VERIFICATION).
- pickup_materials (proposed): `boards` x 3, `goldnugget` x 1.
- Design: 鼓腹双门柜像收拢莲瓣，中央圆珠扣连起弧面门，四只短足托住柜身。

```text
One squat Chinese storage cabinet shaped like closed lotus petals, with a gently bulging body. Curved cream double doors meet beneath a pearl-shaped latch held by pale wooden petal moldings. Blush edge inlays, a broad flat top and four curled short feet define its silhouette. Keep the doors shut, without loose contents or neighboring furniture. Render one complete isolated 2D Don't Starve Together hand-painted game object, never a scene or a set. Sweet Chinese design in cherry-blossom pink, creamy white, pale wood and tiny gold accents; irregular deep-brown outlines, flat watercolor shading and readable sprite details. Do not use teal, turquoise, cyan or blue-green on the object, including its plants, water and light. Approximately 30-degree overhead three-quarter view, front and right side visible; bottom-centered ground contact, complete silhouette and generous clear padding, no cropped eaves or parts. Transparent background; no scenery, people, text, lettering, watermark, photographs or 3D rendering. Output RGBA with transparent alpha background; if unavailable, output pure white for later alpha extraction.
```

### sd12 · 海棠圆角衣橱

- prefab: `stella_decor_begonia_wardrobe`; kind: `storage`.
- Canvas: 768 x 768 px; world_height: 260; light_radius: 0; storage_slots: 9.
- reference_prefab: `treasurechest` (VANILLA CANDIDATE; PENDING TOOL-AGENT VERIFICATION).
- pickup_materials (proposed): `boards` x 5, `silk` x 2.
- Design: 海棠四瓣拱顶、绢面双门和下方横抽屉组成圆角高衣橱，区别现有粉色衣柜。

```text
One tall Chinese wardrobe with rounded shoulders and a four-lobed begonia crown. Closed pale wooden doors contain cream silk inserts edged in blush scalloped molding. A broad lower drawer sits above short bracket feet, with restrained gold ring handles. Make the center seam and crown clear; avoid a Western rectangular armoire or exposed clothing. Render one complete isolated 2D Don't Starve Together hand-painted game object, never a scene or a set. Sweet Chinese design in cherry-blossom pink, creamy white, pale wood and tiny gold accents; irregular deep-brown outlines, flat watercolor shading and readable sprite details. Do not use teal, turquoise, cyan or blue-green on the object, including its plants, water and light. Approximately 30-degree overhead three-quarter view, front and right side visible; bottom-centered ground contact, complete silhouette and generous clear padding, no cropped eaves or parts. Transparent background; no scenery, people, text, lettering, watermark, photographs or 3D rendering. Output RGBA with transparent alpha background; if unavailable, output pure white for later alpha extraction.
```

### sd13 · 九格药香柜

- prefab: `stella_decor_herb_apothecary`; kind: `storage`.
- Canvas: 512 x 512 px; world_height: 190; light_radius: 0; storage_slots: 9.
- reference_prefab: `treasurechest` (VANILLA CANDIDATE; PENDING TOOL-AGENT VERIFICATION).
- pickup_materials (proposed): `boards` x 4, `rocks` x 1.
- Design: 三乘三抽屉药柜用瓷花拉手代替药名标签，弧檐与短托脚形成紧凑轮廓。

```text
One compact Chinese apothecary cabinet with exactly nine drawers in a readable three-by-three grid. Each cream drawer has a petal-shaped ceramic pull, never a label. Pale wooden dividers, blush wave-shaped top molding and sturdy bracket feet frame the grid. Use tiny gold joint dots and no loose jars or medicine around the cabinet. Render one complete isolated 2D Don't Starve Together hand-painted game object, never a scene or a set. Sweet Chinese design in cherry-blossom pink, creamy white, pale wood and tiny gold accents; irregular deep-brown outlines, flat watercolor shading and readable sprite details. Do not use teal, turquoise, cyan or blue-green on the object, including its plants, water and light. Approximately 30-degree overhead three-quarter view, front and right side visible; bottom-centered ground contact, complete silhouette and generous clear padding, no cropped eaves or parts. Transparent background; no scenery, people, text, lettering, watermark, photographs or 3D rendering. Output RGBA with transparent alpha background; if unavailable, output pure white for later alpha extraction.
```

### sd14 · 云匣绣线柜

- prefab: `stella_decor_cloud_sewing_chest`; kind: `storage`.
- Canvas: 512 x 512 px; world_height: 140; light_radius: 0; storage_slots: 9.
- reference_prefab: `treasurechest` (VANILLA CANDIDATE; PENDING TOOL-AGENT VERIFICATION).
- pickup_materials (proposed): `boards` x 2, `silk` x 2.
- Design: 云头拱盖绣线箱带短足、线轴侧把和针脚浮雕，保持箱体闭合。

```text
One low Chinese embroidery chest with a domed cloud-shaped lift lid and four tiny feet. Broad blush stitched-border relief ornaments the cream lid; attached pale wooden side handles resemble thread spools. A tiny gold needle-shaped latch sits at the front. Keep the case closed and all handles connected, without detached sewing supplies. Render one complete isolated 2D Don't Starve Together hand-painted game object, never a scene or a set. Sweet Chinese design in cherry-blossom pink, creamy white, pale wood and tiny gold accents; irregular deep-brown outlines, flat watercolor shading and readable sprite details. Do not use teal, turquoise, cyan or blue-green on the object, including its plants, water and light. Approximately 30-degree overhead three-quarter view, front and right side visible; bottom-centered ground contact, complete silhouette and generous clear padding, no cropped eaves or parts. Transparent background; no scenery, people, text, lettering, watermark, photographs or 3D rendering. Output RGBA with transparent alpha background; if unavailable, output pure white for later alpha extraction.
```

### sd15 · 竹编香囊箱

- prefab: `stella_decor_bamboo_sachet_trunk`; kind: `storage`.
- Canvas: 512 x 512 px; world_height: 135; light_radius: 0; storage_slots: 9.
- reference_prefab: `treasurechest` (VANILLA CANDIDATE; PENDING TOOL-AGENT VERIFICATION).
- pickup_materials (proposed): `twigs` x 4, `silk` x 1, `rope` x 1.
- Design: 椭圆竹编箱配奶白包角、樱粉束带和固定侧香囊，不借用现有木桶外形。

```text
One oval Chinese woven-bamboo trunk with a closed rounded lid, broad cream corner protectors and a blush silk belt. A single embroidered sachet is tied securely to its side handle. Coarse diagonal weave, pale wooden skid feet and a small gold buckle establish texture. All details belong to the trunk; no loose contents. Render one complete isolated 2D Don't Starve Together hand-painted game object, never a scene or a set. Sweet Chinese design in cherry-blossom pink, creamy white, pale wood and tiny gold accents; irregular deep-brown outlines, flat watercolor shading and readable sprite details. Do not use teal, turquoise, cyan or blue-green on the object, including its plants, water and light. Approximately 30-degree overhead three-quarter view, front and right side visible; bottom-centered ground contact, complete silhouette and generous clear padding, no cropped eaves or parts. Transparent background; no scenery, people, text, lettering, watermark, photographs or 3D rendering. Output RGBA with transparent alpha background; if unavailable, output pure white for later alpha extraction.
```

### sd16 · 玉扣琴囊柜

- prefab: `stella_decor_jade_lute_case`; kind: `storage`.
- Canvas: 512 x 512 px; world_height: 240; light_radius: 0; storage_slots: 9.
- reference_prefab: `treasurechest` (VANILLA CANDIDATE; PENDING TOOL-AGENT VERIFICATION).
- pickup_materials (proposed): `boards` x 3, `silk` x 2, `goldnugget` x 1.
- Design: 琵琶轮廓立柜下宽上收，闭合软面配双玉扣，下方云头座保证稳定接地。

```text
One upright Chinese instrument-case cabinet shaped like a pipa: pear-shaped lower body, narrow rounded neck and closed cream front panel. Pale wooden edging, blush padded relief and two jade-like clasps suggest a protective case. A broad cloud-shaped base supports it. Depict a closed cabinet, not an exposed musical instrument or a performer. Render one complete isolated 2D Don't Starve Together hand-painted game object, never a scene or a set. Sweet Chinese design in cherry-blossom pink, creamy white, pale wood and tiny gold accents; irregular deep-brown outlines, flat watercolor shading and readable sprite details. Do not use teal, turquoise, cyan or blue-green on the object, including its plants, water and light. Approximately 30-degree overhead three-quarter view, front and right side visible; bottom-centered ground contact, complete silhouette and generous clear padding, no cropped eaves or parts. Transparent background; no scenery, people, text, lettering, watermark, photographs or 3D rendering. Output RGBA with transparent alpha background; if unavailable, output pure white for later alpha extraction.
```

### sd17 · 蝶翅妆奁柜

- prefab: `stella_decor_butterfly_vanity_chest`; kind: `storage`.
- Canvas: 512 x 512 px; world_height: 175; light_radius: 0; storage_slots: 9.
- reference_prefab: `treasurechest` (VANILLA CANDIDATE; PENDING TOOL-AGENT VERIFICATION).
- pickup_materials (proposed): `boards` x 3, `goldnugget` x 1, `silk` x 1.
- Design: 双蝶翅盖半展开包住固定小镜，下座抽屉与短足相连，不复制现有梳妆台。

```text
One low Chinese cosmetic chest with butterfly-wing lid panels slightly opened around a fixed oval mirror. Cream wings carry broad blush vein inlays. A pale wooden lower drawer box rests on four short curled feet, with a tiny gold pull. Mirror, wings and case form one connected furniture assembly; no separate cosmetics or reflections of people. Render one complete isolated 2D Don't Starve Together hand-painted game object, never a scene or a set. Sweet Chinese design in cherry-blossom pink, creamy white, pale wood and tiny gold accents; irregular deep-brown outlines, flat watercolor shading and readable sprite details. Do not use teal, turquoise, cyan or blue-green on the object, including its plants, water and light. Approximately 30-degree overhead three-quarter view, front and right side visible; bottom-centered ground contact, complete silhouette and generous clear padding, no cropped eaves or parts. Transparent background; no scenery, people, text, lettering, watermark, photographs or 3D rendering. Output RGBA with transparent alpha background; if unavailable, output pure white for later alpha extraction.
```

### sd18 · 莲叶茶器柜

- prefab: `stella_decor_lotus_tea_cupboard`; kind: `storage`.
- Canvas: 512 x 512 px; world_height: 185; light_radius: 0; storage_slots: 9.
- reference_prefab: `treasurechest` (VANILLA CANDIDATE; PENDING TOOL-AGENT VERIFICATION).
- pickup_materials (proposed): `boards` x 4, `rocks` x 1.
- Design: 莲叶圆门夹住中央茶壶展示格，柜体宽而低，茶壶固定内嵌而非散置。

```text
One Chinese tea cupboard with rounded lotus-leaf doors flanking a recessed central niche. One cream teapot is permanently secured inside that niche, not a detached prop. Blush leaf-vein relief, pale shelf edges, a shallow overhanging top and splayed short feet create a broad silhouette. Tiny gold door studs replace labels; no external tableware. Render one complete isolated 2D Don't Starve Together hand-painted game object, never a scene or a set. Sweet Chinese design in cherry-blossom pink, creamy white, pale wood and tiny gold accents; irregular deep-brown outlines, flat watercolor shading and readable sprite details. Do not use teal, turquoise, cyan or blue-green on the object, including its plants, water and light. Approximately 30-degree overhead three-quarter view, front and right side visible; bottom-centered ground contact, complete silhouette and generous clear padding, no cropped eaves or parts. Transparent background; no scenery, people, text, lettering, watermark, photographs or 3D rendering. Output RGBA with transparent alpha background; if unavailable, output pure white for later alpha extraction.
```

### sd19 · 绫罗卷轴柜

- prefab: `stella_decor_silk_scroll_cabinet`; kind: `storage`.
- Canvas: 768 x 768 px; world_height: 255; light_radius: 0; storage_slots: 9.
- reference_prefab: `treasurechest` (VANILLA CANDIDATE; PENDING TOOL-AGENT VERIFICATION).
- pickup_materials (proposed): `boards` x 4, `papyrus` x 2, `silk` x 1.
- Design: 窄高卷轴柜采用上部菱格、下部双门，无字绫罗卷固定在收纳格内。

```text
One tall narrow Chinese scroll cabinet with diamond pigeonholes above a closed double-door base. Several blank cream and blush silk rolls are secured inside, showing broad spiral ends without writing. Pale wooden sides curve like folded ribbons beneath a rounded crest. Short bracket feet and small gold door rings complete it; no external books or scrolls. Render one complete isolated 2D Don't Starve Together hand-painted game object, never a scene or a set. Sweet Chinese design in cherry-blossom pink, creamy white, pale wood and tiny gold accents; irregular deep-brown outlines, flat watercolor shading and readable sprite details. Do not use teal, turquoise, cyan or blue-green on the object, including its plants, water and light. Approximately 30-degree overhead three-quarter view, front and right side visible; bottom-centered ground contact, complete silhouette and generous clear padding, no cropped eaves or parts. Transparent background; no scenery, people, text, lettering, watermark, photographs or 3D rendering. Output RGBA with transparent alpha background; if unavailable, output pure white for later alpha extraction.
```

### sd20 · 福桃粮囤

- prefab: `stella_decor_peach_grain_bin`; kind: `storage`.
- Canvas: 512 x 512 px; world_height: 165; light_radius: 0; storage_slots: 9.
- reference_prefab: `treasurechest` (VANILLA CANDIDATE; PENDING TOOL-AGENT VERIFICATION).
- pickup_materials (proposed): `boards` x 2, `rocks` x 3, `rope` x 1.
- Design: 寿桃形瓷粮囤配浅木箍、叶柄盖与三短足，以桃形寓福，不写福字。

```text
One closed Chinese grain bin shaped like a plump longevity peach, with a cream ceramic belly, blush peach seam and pale wooden reinforcing hoops. A carved leaf forms the lid handle; a tiny gold clasp closes it. Three short wooden feet support the body. Convey good fortune through shape alone, without written characters or exposed grain. Render one complete isolated 2D Don't Starve Together hand-painted game object, never a scene or a set. Sweet Chinese design in cherry-blossom pink, creamy white, pale wood and tiny gold accents; irregular deep-brown outlines, flat watercolor shading and readable sprite details. Do not use teal, turquoise, cyan or blue-green on the object, including its plants, water and light. Approximately 30-degree overhead three-quarter view, front and right side visible; bottom-centered ground contact, complete silhouette and generous clear padding, no cropped eaves or parts. Transparent background; no scenery, people, text, lettering, watermark, photographs or 3D rendering. Output RGBA with transparent alpha background; if unavailable, output pure white for later alpha extraction.
```

## 坐卧/桌案

### sd21 · 海棠扶手椅

- prefab: `stella_decor_begonia_armchair`; kind: `decor`.
- Canvas: 512 x 512 px; world_height: 160; light_radius: 0; storage_slots: 0.
- reference_prefab: `decor_chair_classic` (VANILLA CANDIDATE; PENDING TOOL-AGENT VERIFICATION).
- pickup_materials (proposed): `boards` x 3, `silk` x 1.
- Design: 四瓣海棠靠背、弯木扶手和薄软垫组成中式单椅，非现有沙发换色。

```text
One Chinese armchair with a four-lobed begonia back, continuous curved arms and a thin cream cushion with blush piping. A carved petal opening pierces the pale wooden back; bowed legs meet simple lower stretchers. Tiny gold joint caps provide restrained accents. Show the empty seat and complete frame, not a sofa or seating set. Render one complete isolated 2D Don't Starve Together hand-painted game object, never a scene or a set. Sweet Chinese design in cherry-blossom pink, creamy white, pale wood and tiny gold accents; irregular deep-brown outlines, flat watercolor shading and readable sprite details. Do not use teal, turquoise, cyan or blue-green on the object, including its plants, water and light. Approximately 30-degree overhead three-quarter view, front and right side visible; bottom-centered ground contact, complete silhouette and generous clear padding, no cropped eaves or parts. Transparent background; no scenery, people, text, lettering, watermark, photographs or 3D rendering. Output RGBA with transparent alpha background; if unavailable, output pure white for later alpha extraction.
```

### sd22 · 弦月摇椅

- prefab: `stella_decor_crescent_rocker`; kind: `decor`.
- Canvas: 512 x 512 px; world_height: 170; light_radius: 0; storage_slots: 0.
- reference_prefab: `decor_chair_rocking` (VANILLA CANDIDATE; PENDING TOOL-AGENT VERIFICATION).
- pickup_materials (proposed): `boards` x 3, `twigs` x 2, `silk` x 1.
- Design: 双弦月摇轨托起竹编椅面，云头窄靠背与丝绑接点呈现轻巧空架。

```text
One Chinese-inspired rocking chair with two crescent runners, a cream woven seat and a narrow cloud-crested back in pale bamboo-like wood. Blush silk bindings secure its joints; a slim bolster is sewn into the seat edge. Emphasize curved runners and the airy open frame, with tiny gold pins. No occupant or detached cushions. Render one complete isolated 2D Don't Starve Together hand-painted game object, never a scene or a set. Sweet Chinese design in cherry-blossom pink, creamy white, pale wood and tiny gold accents; irregular deep-brown outlines, flat watercolor shading and readable sprite details. Do not use teal, turquoise, cyan or blue-green on the object, including its plants, water and light. Approximately 30-degree overhead three-quarter view, front and right side visible; bottom-centered ground contact, complete silhouette and generous clear padding, no cropped eaves or parts. Transparent background; no scenery, people, text, lettering, watermark, photographs or 3D rendering. Output RGBA with transparent alpha background; if unavailable, output pure white for later alpha extraction.
```

### sd23 · 竹韵交杌

- prefab: `stella_decor_folding_bamboo_stool`; kind: `decor`.
- Canvas: 512 x 512 px; world_height: 120; light_radius: 0; storage_slots: 0.
- reference_prefab: `decor_chair_classic` (VANILLA CANDIDATE; PENDING TOOL-AGENT VERIFICATION).
- pickup_materials (proposed): `twigs` x 4, `silk` x 1, `rope` x 1.
- Design: 交叉竹腿与方形绢坐面组成交杌，中央转轴和下横撑清楚可辨。

```text
One compact Chinese folding stool with crossed X-shaped bamboo legs, a square cream woven seat and blush corner ties. A small gold central pivot explains its construction, and a pale wooden lower crossbar stabilizes it. Keep the silhouette low and airy, exposing the crossed leg ends. No backrest, occupant or extra stools. Render one complete isolated 2D Don't Starve Together hand-painted game object, never a scene or a set. Sweet Chinese design in cherry-blossom pink, creamy white, pale wood and tiny gold accents; irregular deep-brown outlines, flat watercolor shading and readable sprite details. Do not use teal, turquoise, cyan or blue-green on the object, including its plants, water and light. Approximately 30-degree overhead three-quarter view, front and right side visible; bottom-centered ground contact, complete silhouette and generous clear padding, no cropped eaves or parts. Transparent background; no scenery, people, text, lettering, watermark, photographs or 3D rendering. Output RGBA with transparent alpha background; if unavailable, output pure white for later alpha extraction.
```

### sd24 · 软玉鼓墩

- prefab: `stella_decor_jade_drum_stool`; kind: `decor`.
- Canvas: 512 x 512 px; world_height: 125; light_radius: 0; storage_slots: 0.
- reference_prefab: `decor_chair_classic` (VANILLA CANDIDATE; PENDING TOOL-AGENT VERIFICATION).
- pickup_materials (proposed): `rocks` x 3, `silk` x 1.
- Design: 鼓腹瓷墩覆薄软垫，梅花透孔与环形浮点表现中式瓷凳，不作储物罐。

```text
One Chinese porcelain drum stool with a bulging cream body, a flat blush quilted cushion fixed on top and a pale wooden foot ring. Broad plum-blossom side perforations and sparse raised gold nail-like dots suggest traditional garden seating. Keep the cushion shallow and omit lid seams; clearly a seat, not a jar or container. Render one complete isolated 2D Don't Starve Together hand-painted game object, never a scene or a set. Sweet Chinese design in cherry-blossom pink, creamy white, pale wood and tiny gold accents; irregular deep-brown outlines, flat watercolor shading and readable sprite details. Do not use teal, turquoise, cyan or blue-green on the object, including its plants, water and light. Approximately 30-degree overhead three-quarter view, front and right side visible; bottom-centered ground contact, complete silhouette and generous clear padding, no cropped eaves or parts. Transparent background; no scenery, people, text, lettering, watermark, photographs or 3D rendering. Output RGBA with transparent alpha background; if unavailable, output pure white for later alpha extraction.
```

### sd25 · 莲蓬小坐榻

- prefab: `stella_decor_lotus_daybed`; kind: `decor`.
- Canvas: 768 x 768 px; world_height: 145; light_radius: 0; storage_slots: 0.
- reference_prefab: `siestahut` (VANILLA CANDIDATE; PENDING TOOL-AGENT VERIFICATION).
- pickup_materials (proposed): `boards` x 4, `silk` x 2.
- Design: 低长坐榻用莲蓬圆孔裙板、薄垫和两端固定卷枕形成独有休憩轮廓。

```text
One low elongated Chinese daybed with rounded lotus-seedpod end rails, a thin cream mattress and two small blush bolsters sewn to its ends. Large round seed-like cutouts pierce the pale wooden apron above four squat curled feet. Keep the middle seating surface open. No canopy, sleeper, separate pillows or neighboring furniture. Render one complete isolated 2D Don't Starve Together hand-painted game object, never a scene or a set. Sweet Chinese design in cherry-blossom pink, creamy white, pale wood and tiny gold accents; irregular deep-brown outlines, flat watercolor shading and readable sprite details. Do not use teal, turquoise, cyan or blue-green on the object, including its plants, water and light. Approximately 30-degree overhead three-quarter view, front and right side visible; bottom-centered ground contact, complete silhouette and generous clear padding, no cropped eaves or parts. Transparent background; no scenery, people, text, lettering, watermark, photographs or 3D rendering. Output RGBA with transparent alpha background; if unavailable, output pure white for later alpha extraction.
```

### sd26 · 合欢纱帐床

- prefab: `stella_decor_silk_canopy_bed`; kind: `decor`.
- Canvas: 768 x 768 px; world_height: 275; light_radius: 0; storage_slots: 0.
- reference_prefab: `tent` (VANILLA CANDIDATE; PENDING TOOL-AGENT VERIFICATION).
- pickup_materials (proposed): `boards` x 5, `silk` x 4, `rope` x 1.
- Design: 四细柱撑合欢花形帐顶，纱帷束到柱侧，整床独立而非房间内景。

```text
One freestanding Chinese canopy bed with four slender pale wooden posts, a shallow cream silk canopy and mimosa-petal finials. Blush gauze curtains tie back to each post, revealing a cream mattress and low pierced frame. Show all feet and the full canopy edge. One empty furniture asset, not a room, interior or building cutaway. Render one complete isolated 2D Don't Starve Together hand-painted game object, never a scene or a set. Sweet Chinese design in cherry-blossom pink, creamy white, pale wood and tiny gold accents; irregular deep-brown outlines, flat watercolor shading and readable sprite details. Do not use teal, turquoise, cyan or blue-green on the object, including its plants, water and light. Approximately 30-degree overhead three-quarter view, front and right side visible; bottom-centered ground contact, complete silhouette and generous clear padding, no cropped eaves or parts. Transparent background; no scenery, people, text, lettering, watermark, photographs or 3D rendering. Output RGBA with transparent alpha background; if unavailable, output pure white for later alpha extraction.
```

### sd27 · 曲水流杯案

- prefab: `stella_decor_winding_cup_table`; kind: `decor`.
- Canvas: 768 x 768 px; world_height: 145; light_radius: 0; storage_slots: 0.
- reference_prefab: `decor_table_round` (VANILLA CANDIDATE; PENDING TOOL-AGENT VERIFICATION).
- pickup_materials (proposed): `boards` x 3, `cutstone` x 2.
- Design: 椭圆案内嵌曲水浅槽，小杯固定槽边，水意象只留在桌体中。

```text
One oval Chinese low table with an inset winding cream ceramic water channel across its pale wooden top. One tiny blush cup is fixed to the channel edge; water remains entirely inside the tabletop. Curved legs, a scalloped apron and tiny gold joint dots complete it. No surrounding stream, chairs or detached tableware. Render one complete isolated 2D Don't Starve Together hand-painted game object, never a scene or a set. Sweet Chinese design in cherry-blossom pink, creamy white, pale wood and tiny gold accents; irregular deep-brown outlines, flat watercolor shading and readable sprite details. Do not use teal, turquoise, cyan or blue-green on the object, including its plants, water and light. Approximately 30-degree overhead three-quarter view, front and right side visible; bottom-centered ground contact, complete silhouette and generous clear padding, no cropped eaves or parts. Transparent background; no scenery, people, text, lettering, watermark, photographs or 3D rendering. Output RGBA with transparent alpha background; if unavailable, output pure white for later alpha extraction.
```

### sd28 · 云肩八仙桌

- prefab: `stella_decor_cloud_eight_immortals_table`; kind: `decor`.
- Canvas: 768 x 768 px; world_height: 170; light_radius: 0; storage_slots: 0.
- reference_prefab: `decor_table_round` (VANILLA CANDIDATE; PENDING TOOL-AGENT VERIFICATION).
- pickup_materials (proposed): `boards` x 4, `goldnugget` x 1.
- Design: 方形八仙桌配云肩包角与樱粉细裙边，保留宽桌面和四足，不摆餐椅填数。

```text
One square Chinese Eight Immortals dining table with a broad cream top, pale wooden straight legs and a blush carved apron. Cloud-shoulder corner brackets wrap the upper joints with tiny gold caps; plain lower stretchers keep it sturdy. Show an empty tabletop and complete visible leg structure. No chair set, dishes or dining room. Render one complete isolated 2D Don't Starve Together hand-painted game object, never a scene or a set. Sweet Chinese design in cherry-blossom pink, creamy white, pale wood and tiny gold accents; irregular deep-brown outlines, flat watercolor shading and readable sprite details. Do not use teal, turquoise, cyan or blue-green on the object, including its plants, water and light. Approximately 30-degree overhead three-quarter view, front and right side visible; bottom-centered ground contact, complete silhouette and generous clear padding, no cropped eaves or parts. Transparent background; no scenery, people, text, lettering, watermark, photographs or 3D rendering. Output RGBA with transparent alpha background; if unavailable, output pure white for later alpha extraction.
```

### sd29 · 画扇书案

- prefab: `stella_decor_painted_fan_desk`; kind: `decor`.
- Canvas: 768 x 768 px; world_height: 165; light_radius: 0; storage_slots: 0.
- reference_prefab: `decor_table_round` (VANILLA CANDIDATE; PENDING TOOL-AGENT VERIFICATION).
- pickup_materials (proposed): `boards` x 4, `papyrus` x 2.
- Design: 展开折扇形桌面带放射木嵌纹，固定笔托与无字卷面点出书画用途。

```text
One Chinese writing desk shaped like an opened folding fan, with a curved front edge and radial pale-wood tabletop inlays. Cream panels, blush fretwork apron and two curved trestle feet define it. A brush rest and blank rolled silk surface are built into one rear recess. No writing, loose stationery or external furniture. Render one complete isolated 2D Don't Starve Together hand-painted game object, never a scene or a set. Sweet Chinese design in cherry-blossom pink, creamy white, pale wood and tiny gold accents; irregular deep-brown outlines, flat watercolor shading and readable sprite details. Do not use teal, turquoise, cyan or blue-green on the object, including its plants, water and light. Approximately 30-degree overhead three-quarter view, front and right side visible; bottom-centered ground contact, complete silhouette and generous clear padding, no cropped eaves or parts. Transparent background; no scenery, people, text, lettering, watermark, photographs or 3D rendering. Output RGBA with transparent alpha background; if unavailable, output pure white for later alpha extraction.
```

### sd30 · 琴弦抚月案

- prefab: `stella_decor_moon_zither_table`; kind: `decor`.
- Canvas: 768 x 768 px; world_height: 150; light_radius: 0; storage_slots: 0.
- reference_prefab: `decor_table_round` (VANILLA CANDIDATE; PENDING TOOL-AGENT VERIFICATION).
- pickup_materials (proposed): `boards` x 4, `silk` x 2, `goldnugget` x 1.
- Design: 七弦面直接嵌入细长琴案，月牙托脚、弦尾金扣与月形音孔形成一体家具。

```text
One long narrow Chinese zither table with a seven-string guqin playing surface built into its cream top, not a detached instrument. Pale wooden crescent trestle feet support the blush-edged frame. Seven readable strings end in tiny gold tuning dots beside a moon-shaped sound opening. No performer, chair, notation or additional instrument. Render one complete isolated 2D Don't Starve Together hand-painted game object, never a scene or a set. Sweet Chinese design in cherry-blossom pink, creamy white, pale wood and tiny gold accents; irregular deep-brown outlines, flat watercolor shading and readable sprite details. Do not use teal, turquoise, cyan or blue-green on the object, including its plants, water and light. Approximately 30-degree overhead three-quarter view, front and right side visible; bottom-centered ground contact, complete silhouette and generous clear padding, no cropped eaves or parts. Transparent background; no scenery, people, text, lettering, watermark, photographs or 3D rendering. Output RGBA with transparent alpha background; if unavailable, output pure white for later alpha extraction.
```

## 灯笼/灯具/挂饰

### sd31 · 玉兔莲灯

- prefab: `stella_decor_rabbit_lotus_lamp`; kind: `light`.
- Canvas: 512 x 512 px; world_height: 150; light_radius: 2; storage_slots: 0.
- reference_prefab: `nightlight` (VANILLA CANDIDATE; PENDING TOOL-AGENT VERIFICATION).
- pickup_materials (proposed): `rocks` x 3, `petals` x 2, `lightbulb` x 1.
- Design: 奶白雕兔托起透亮莲瓣灯，兔与莲花同落圆木座，非活体动物或星星灯换色。

```text
One Chinese lotus lamp held by a small carved cream rabbit on a round pale wooden base. The rabbit is an attached ceramic sculpture, not a living animal. Broad translucent blush lotus petals surround a warm ivory light core above its paws. Tiny gold petal tips accent the compact silhouette; keep all glow within the lamp. Render one complete isolated 2D Don't Starve Together hand-painted game object, never a scene or a set. Sweet Chinese design in cherry-blossom pink, creamy white, pale wood and tiny gold accents; irregular deep-brown outlines, flat watercolor shading and readable sprite details. Do not use teal, turquoise, cyan or blue-green on the object, including its plants, water and light. Approximately 30-degree overhead three-quarter view, front and right side visible; bottom-centered ground contact, complete silhouette and generous clear padding, no cropped eaves or parts. Transparent background; no scenery, people, text, lettering, watermark, photographs or 3D rendering. Output RGBA with transparent alpha background; if unavailable, output pure white for later alpha extraction.
```

### sd32 · 绣球宫灯

- prefab: `stella_decor_hydrangea_palace_lantern`; kind: `light`.
- Canvas: 512 x 512 px; world_height: 225; light_radius: 3; storage_slots: 0.
- reference_prefab: `redlantern` (VANILLA CANDIDATE; PENDING TOOL-AGENT VERIFICATION).
- pickup_materials (proposed): `boards` x 2, `silk` x 2, `lightbulb` x 1.
- Design: 球形分瓣宫灯悬在弯木托架上，花簇绢面、上下小金帽和圆脚组成完整灯体。

```text
One spherical Chinese palace lantern hanging from its own arched pale wooden stand with a broad round foot. Segmented cream silk panels carry large blush hydrangea-petal motifs; small gold caps and a short attached tassel frame the shade. Show the connecting hook and full stand. Warm light stays inside the silk globe, without detached lanterns. Render one complete isolated 2D Don't Starve Together hand-painted game object, never a scene or a set. Sweet Chinese design in cherry-blossom pink, creamy white, pale wood and tiny gold accents; irregular deep-brown outlines, flat watercolor shading and readable sprite details. Do not use teal, turquoise, cyan or blue-green on the object, including its plants, water and light. Approximately 30-degree overhead three-quarter view, front and right side visible; bottom-centered ground contact, complete silhouette and generous clear padding, no cropped eaves or parts. Transparent background; no scenery, people, text, lettering, watermark, photographs or 3D rendering. Output RGBA with transparent alpha background; if unavailable, output pure white for later alpha extraction.
```

### sd33 · 荷叶行灯

- prefab: `stella_decor_lotus_leaf_floor_lamp`; kind: `light`.
- Canvas: 512 x 512 px; world_height: 240; light_radius: 3; storage_slots: 0.
- reference_prefab: `nightlight` (VANILLA CANDIDATE; PENDING TOOL-AGENT VERIFICATION).
- pickup_materials (proposed): `boards` x 2, `silk` x 2, `lightbulb` x 1.
- Design: 弯荷梗立灯用叶形底座承重，大荷叶檐下悬一枚棱面柔光灯罩。

```text
One tall Chinese floor lamp with a curved pale wooden lotus-stem post, broad cream lotus-leaf canopy and a single faceted blush shade beneath it. A flattened leaf-shaped base supports the stem. Tiny gold vein joints and soft ivory light distinguish the lamp. Include the canopy, attached shade and entire grounded base; no plants beside it. Render one complete isolated 2D Don't Starve Together hand-painted game object, never a scene or a set. Sweet Chinese design in cherry-blossom pink, creamy white, pale wood and tiny gold accents; irregular deep-brown outlines, flat watercolor shading and readable sprite details. Do not use teal, turquoise, cyan or blue-green on the object, including its plants, water and light. Approximately 30-degree overhead three-quarter view, front and right side visible; bottom-centered ground contact, complete silhouette and generous clear padding, no cropped eaves or parts. Transparent background; no scenery, people, text, lettering, watermark, photographs or 3D rendering. Output RGBA with transparent alpha background; if unavailable, output pure white for later alpha extraction.
```

### sd34 · 双蝶纱灯

- prefab: `stella_decor_butterfly_gauze_lamp`; kind: `light`.
- Canvas: 512 x 512 px; world_height: 160; light_radius: 2; storage_slots: 0.
- reference_prefab: `nightlight` (VANILLA CANDIDATE; PENDING TOOL-AGENT VERIFICATION).
- pickup_materials (proposed): `twigs` x 3, `silk` x 2, `lightbulb` x 1.
- Design: 双层蝶翼纱面交错成一只灯罩，短竹座与微小金脉让低矮灯具轮廓清楚。

```text
One low Chinese gauze lamp whose single shade is formed by two overlapping sculpted butterfly-wing layers. Cream inner wings and blush translucent outer wings carry broad gold vein tips around a warm ivory core. A short segmented pale bamboo pedestal ends in a flat circular foot. Wings are fixed lamp panels, not insects or flying decorations. Render one complete isolated 2D Don't Starve Together hand-painted game object, never a scene or a set. Sweet Chinese design in cherry-blossom pink, creamy white, pale wood and tiny gold accents; irregular deep-brown outlines, flat watercolor shading and readable sprite details. Do not use teal, turquoise, cyan or blue-green on the object, including its plants, water and light. Approximately 30-degree overhead three-quarter view, front and right side visible; bottom-centered ground contact, complete silhouette and generous clear padding, no cropped eaves or parts. Transparent background; no scenery, people, text, lettering, watermark, photographs or 3D rendering. Output RGBA with transparent alpha background; if unavailable, output pure white for later alpha extraction.
```

### sd35 · 云阶灯塔

- prefab: `stella_decor_cloud_step_beacon`; kind: `light`.
- Canvas: 512 x 512 px; world_height: 250; light_radius: 4; storage_slots: 0.
- reference_prefab: `nightlight` (VANILLA CANDIDATE; PENDING TOOL-AGENT VERIFICATION).
- pickup_materials (proposed): `cutstone` x 3, `goldnugget` x 1, `lightbulb` x 2.
- Design: 三级错落云阶形成小型灯塔，每层暖窗只在灯体内发亮，完整瓦檐不裁切。

```text
One compact Chinese garden beacon shaped like three staggered cloud-edged pagoda tiers on a single stone foot. Cream bodies contain broad warm ivory windows; shallow blush tile caps and pale wooden brackets step upward to one rounded gold finial. Keep every eave visible and light confined to the windows. This is a lamp, not a full building. Render one complete isolated 2D Don't Starve Together hand-painted game object, never a scene or a set. Sweet Chinese design in cherry-blossom pink, creamy white, pale wood and tiny gold accents; irregular deep-brown outlines, flat watercolor shading and readable sprite details. Do not use teal, turquoise, cyan or blue-green on the object, including its plants, water and light. Approximately 30-degree overhead three-quarter view, front and right side visible; bottom-centered ground contact, complete silhouette and generous clear padding, no cropped eaves or parts. Transparent background; no scenery, people, text, lettering, watermark, photographs or 3D rendering. Output RGBA with transparent alpha background; if unavailable, output pure white for later alpha extraction.
```

### sd36 · 银杏纸灯

- prefab: `stella_decor_ginkgo_paper_lamp`; kind: `light`.
- Canvas: 512 x 512 px; world_height: 175; light_radius: 2; storage_slots: 0.
- reference_prefab: `nightlight` (VANILLA CANDIDATE; PENDING TOOL-AGENT VERIFICATION).
- pickup_materials (proposed): `boards` x 1, `papyrus` x 2, `lightbulb` x 1.
- Design: 银杏扇叶形折纸灯罩立在椭圆木座上，宽折纹与奶白内光突出纸灯结构。

```text
One Chinese paper lamp with an upright fan-shaped ginkgo-leaf shade, wide folded pleats and a gently notched top edge. Cream inner paper glows warmly through blush outer folds. A short pale wooden neck joins an oval grounded base, with one small gold collar. Keep the shade leaf-shaped rather than spherical; no loose paper or surrounding foliage. Render one complete isolated 2D Don't Starve Together hand-painted game object, never a scene or a set. Sweet Chinese design in cherry-blossom pink, creamy white, pale wood and tiny gold accents; irregular deep-brown outlines, flat watercolor shading and readable sprite details. Do not use teal, turquoise, cyan or blue-green on the object, including its plants, water and light. Approximately 30-degree overhead three-quarter view, front and right side visible; bottom-centered ground contact, complete silhouette and generous clear padding, no cropped eaves or parts. Transparent background; no scenery, people, text, lettering, watermark, photographs or 3D rendering. Output RGBA with transparent alpha background; if unavailable, output pure white for later alpha extraction.
```

### sd37 · 桃铃串灯

- prefab: `stella_decor_peach_bell_lantern`; kind: `light`.
- Canvas: 512 x 512 px; world_height: 230; light_radius: 3; storage_slots: 0.
- reference_prefab: `redlantern` (VANILLA CANDIDATE; PENDING TOOL-AGENT VERIFICATION).
- pickup_materials (proposed): `boards` x 2, `silk` x 3, `rope` x 1, `lightbulb` x 2.
- Design: 三枚桃铃形小灯错落系在卷枝架上，完整支架与脚座保持落地，不画悬空串灯。

```text
One Chinese standing string-lantern assembly with three peach-bell-shaped glowing silk shades at staggered heights. Each hangs by a visible short cord from the same curling pale wooden branch support. Cream rims, blush bell bodies and tiny gold clappers surround ivory light. A broad three-lobed foot grounds the stand; no detached shades or extra lamps. Render one complete isolated 2D Don't Starve Together hand-painted game object, never a scene or a set. Sweet Chinese design in cherry-blossom pink, creamy white, pale wood and tiny gold accents; irregular deep-brown outlines, flat watercolor shading and readable sprite details. Do not use teal, turquoise, cyan or blue-green on the object, including its plants, water and light. Approximately 30-degree overhead three-quarter view, front and right side visible; bottom-centered ground contact, complete silhouette and generous clear padding, no cropped eaves or parts. Transparent background; no scenery, people, text, lettering, watermark, photographs or 3D rendering. Output RGBA with transparent alpha background; if unavailable, output pure white for later alpha extraction.
```

### sd38 · 鸳鸯水盏

- prefab: `stella_decor_mandarin_duck_basin_lamp`; kind: `light`.
- Canvas: 512 x 512 px; world_height: 130; light_radius: 2; storage_slots: 0.
- reference_prefab: `nightlight` (VANILLA CANDIDATE; PENDING TOOL-AGENT VERIFICATION).
- pickup_materials (proposed): `rocks` x 3, `goldnugget` x 1, `lightbulb` x 1.
- Design: 浅瓷盏中的雕刻鸳鸯共托单枚莲芯灯，水纹与鸟形均为灯体部件而非池塘场景。

```text
One low Chinese basin lamp: two small carved mandarin-duck sculptures support a single luminous lotus core inside a shallow cream ceramic bowl. Blush wing relief, contained ripple marks, a pale wooden foot ring and tiny gold beaks add sweetness. The ducks and water are fixed lamp details, never living birds, a pond or a garden scene. Render one complete isolated 2D Don't Starve Together hand-painted game object, never a scene or a set. Sweet Chinese design in cherry-blossom pink, creamy white, pale wood and tiny gold accents; irregular deep-brown outlines, flat watercolor shading and readable sprite details. Do not use teal, turquoise, cyan or blue-green on the object, including its plants, water and light. Approximately 30-degree overhead three-quarter view, front and right side visible; bottom-centered ground contact, complete silhouette and generous clear padding, no cropped eaves or parts. Transparent background; no scenery, people, text, lettering, watermark, photographs or 3D rendering. Output RGBA with transparent alpha background; if unavailable, output pure white for later alpha extraction.
```

### sd39 · 玉珮风铃

- prefab: `stella_decor_jade_chime_stand`; kind: `decor`.
- Canvas: 512 x 512 px; world_height: 205; light_radius: 0; storage_slots: 0.
- reference_prefab: `homesign` (VANILLA CANDIDATE; PENDING TOOL-AGENT VERIFICATION).
- pickup_materials (proposed): `boards` x 2, `rope` x 1, `goldnugget` x 1.
- Design: 弧木风铃架悬三枚玉珮圆片与小铃，脚座自包含；不设发光，也不承诺声音逻辑。

```text
One freestanding Chinese wind-chime ornament with an arched pale wooden support and broad crescent foot. Three cream jade-like discs hang on blush cords beside one tiny gold bell; disc surfaces show simple petal relief without characters or numerals. Clearly connect every cord to the arch. Non-luminous, with no wall, floating parts or external hanging point. Render one complete isolated 2D Don't Starve Together hand-painted game object, never a scene or a set. Sweet Chinese design in cherry-blossom pink, creamy white, pale wood and tiny gold accents; irregular deep-brown outlines, flat watercolor shading and readable sprite details. Do not use teal, turquoise, cyan or blue-green on the object, including its plants, water and light. Approximately 30-degree overhead three-quarter view, front and right side visible; bottom-centered ground contact, complete silhouette and generous clear padding, no cropped eaves or parts. Transparent background; no scenery, people, text, lettering, watermark, photographs or 3D rendering. Output RGBA with transparent alpha background; if unavailable, output pure white for later alpha extraction.
```

### sd40 · 如意结饰架

- prefab: `stella_decor_ruyi_knot_rack`; kind: `decor`.
- Canvas: 512 x 512 px; world_height: 220; light_radius: 0; storage_slots: 0.
- reference_prefab: `homesign` (VANILLA CANDIDATE; PENDING TOOL-AGENT VERIFICATION).
- pickup_materials (proposed): `boards` x 2, `silk` x 2, `rope` x 2.
- Design: 独立窄架托起大如意编结、珠坠与双穗，挂饰自带木脚，非灯具。

```text
One tall narrow Chinese decorative knot rack with a pale wooden lattice frame and two curved feet. A large blush braided ruyi knot hangs centrally from the crossbar, ending in one cream pearl drop and two thick silk tassels. Tiny gold cord collars accent the braid. Include its complete support structure; non-luminous, without lettering or a wall backdrop. Render one complete isolated 2D Don't Starve Together hand-painted game object, never a scene or a set. Sweet Chinese design in cherry-blossom pink, creamy white, pale wood and tiny gold accents; irregular deep-brown outlines, flat watercolor shading and readable sprite details. Do not use teal, turquoise, cyan or blue-green on the object, including its plants, water and light. Approximately 30-degree overhead three-quarter view, front and right side visible; bottom-centered ground contact, complete silhouette and generous clear padding, no cropped eaves or parts. Transparent background; no scenery, people, text, lettering, watermark, photographs or 3D rendering. Output RGBA with transparent alpha background; if unavailable, output pure white for later alpha extraction.
```

## 园艺陈设

### sd41 · 梅影盆景

- prefab: `stella_decor_plum_bonsai`; kind: `decor`.
- Canvas: 512 x 512 px; world_height: 190; light_radius: 0; storage_slots: 0.
- reference_prefab: `pottedfern` (VANILLA CANDIDATE; PENDING TOOL-AGENT VERIFICATION).
- pickup_materials (proposed): `twigs` x 3, `rocks` x 2, `petals` x 2.
- Design: 弯梅干与稀疏粉花立在扁瓷盆中，浅木托足和大枝势区别于现有紫藤。

```text
One Chinese plum bonsai with a strongly bent brown trunk, three readable branching arms and sparse broad blush blossoms. A shallow oval cream porcelain pot contains the entire root base and rests on pale wooden feet. Tiny gold rim studs are restrained. Keep every branch attached, no surrounding trees, falling petals, landscape or duplicate bonsai. Render one complete isolated 2D Don't Starve Together hand-painted game object, never a scene or a set. Sweet Chinese design in cherry-blossom pink, creamy white, pale wood and tiny gold accents; irregular deep-brown outlines, flat watercolor shading and readable sprite details. Do not use teal, turquoise, cyan or blue-green on the object, including its plants, water and light. Approximately 30-degree overhead three-quarter view, front and right side visible; bottom-centered ground contact, complete silhouette and generous clear padding, no cropped eaves or parts. Transparent background; no scenery, people, text, lettering, watermark, photographs or 3D rendering. Output RGBA with transparent alpha background; if unavailable, output pure white for later alpha extraction.
```

### sd42 · 莲芯水缸

- prefab: `stella_decor_lotus_water_jar`; kind: `decor`.
- Canvas: 512 x 512 px; world_height: 170; light_radius: 0; storage_slots: 0.
- reference_prefab: `pottedfern` (VANILLA CANDIDATE; PENDING TOOL-AGENT VERIFICATION).
- pickup_materials (proposed): `rocks` x 3, `petals` x 2, `seeds` x 1.
- Design: 鼓腹开口水缸养一株莲，宽莲叶和花苞均从缸内长出，水面仅留在缸口。

```text
One Chinese lotus water jar with a broad cream ceramic belly, open round mouth, blush lotus medallion and a pale wooden foot ring. One rooted lotus plant grows from the contained water: two large leaves and one closed pink bud. Sparse gold rim accents complete it. No external pond, loose pots, fish or luminous flower. Render one complete isolated 2D Don't Starve Together hand-painted game object, never a scene or a set. Sweet Chinese design in cherry-blossom pink, creamy white, pale wood and tiny gold accents; irregular deep-brown outlines, flat watercolor shading and readable sprite details. Do not use teal, turquoise, cyan or blue-green on the object, including its plants, water and light. Approximately 30-degree overhead three-quarter view, front and right side visible; bottom-centered ground contact, complete silhouette and generous clear padding, no cropped eaves or parts. Transparent background; no scenery, people, text, lettering, watermark, photographs or 3D rendering. Output RGBA with transparent alpha background; if unavailable, output pure white for later alpha extraction.
```

### sd43 · 牡丹花钵

- prefab: `stella_decor_peony_footed_planter`; kind: `decor`.
- Canvas: 512 x 512 px; world_height: 185; light_radius: 0; storage_slots: 0.
- reference_prefab: `pottedfern` (VANILLA CANDIDATE; PENDING TOOL-AGENT VERIFICATION).
- pickup_materials (proposed): `rocks` x 3, `petals` x 3, `twigs` x 1.
- Design: 高足花钵盛三朵层瓣牡丹，瓷碗、云脚和宽叶形成一体，避免重复花盆填数。

```text
One Chinese footed peony planter with a wide cream ceramic bowl, pale wooden cloud-scroll pedestal and three large layered blush peony blooms. Broad muted leaves cluster tightly within the bowl. Tiny gold curls mark the foot, not the petals. Show all flowers fully attached and the whole supporting pedestal; no surrounding flowerbed or extra vessels. Render one complete isolated 2D Don't Starve Together hand-painted game object, never a scene or a set. Sweet Chinese design in cherry-blossom pink, creamy white, pale wood and tiny gold accents; irregular deep-brown outlines, flat watercolor shading and readable sprite details. Do not use teal, turquoise, cyan or blue-green on the object, including its plants, water and light. Approximately 30-degree overhead three-quarter view, front and right side visible; bottom-centered ground contact, complete silhouette and generous clear padding, no cropped eaves or parts. Transparent background; no scenery, people, text, lettering, watermark, photographs or 3D rendering. Output RGBA with transparent alpha background; if unavailable, output pure white for later alpha extraction.
```

### sd44 · 翠竹月窗架

- prefab: `stella_decor_bamboo_moon_planter`; kind: `decor`.
- Canvas: 768 x 768 px; world_height: 255; light_radius: 0; storage_slots: 0.
- reference_prefab: `pottedfern` (VANILLA CANDIDATE; PENDING TOOL-AGENT VERIFICATION).
- pickup_materials (proposed): `boards` x 3, `twigs` x 4, `rope` x 1.
- Design: 方形长槽固定竹丛与圆月攀架，底槽占住开口，清楚区别于可通行月门。

```text
One Chinese bamboo planter with a rectangular cream trough and a circular pale wooden moon trellis rising from its back. A small rooted bamboo cluster crosses the ring with broad muted leaves; blush bindings and tiny gold joints ornament the support. The trough blocks the bottom opening, clearly making a planter rather than a gate. No surrounding grove. Render one complete isolated 2D Don't Starve Together hand-painted game object, never a scene or a set. Sweet Chinese design in cherry-blossom pink, creamy white, pale wood and tiny gold accents; irregular deep-brown outlines, flat watercolor shading and readable sprite details. Do not use teal, turquoise, cyan or blue-green on the object, including its plants, water and light. Approximately 30-degree overhead three-quarter view, front and right side visible; bottom-centered ground contact, complete silhouette and generous clear padding, no cropped eaves or parts. Transparent background; no scenery, people, text, lettering, watermark, photographs or 3D rendering. Output RGBA with transparent alpha background; if unavailable, output pure white for later alpha extraction.
```

### sd45 · 葡枝秋千架

- prefab: `stella_decor_grape_swing_arbor`; kind: `decor`.
- Canvas: 768 x 768 px; world_height: 280; light_radius: 0; storage_slots: 0.
- reference_prefab: `pottedfern` (VANILLA CANDIDATE; PENDING TOOL-AGENT VERIFICATION).
- pickup_materials (proposed): `boards` x 4, `rope` x 2, `twigs` x 3.
- Design: 葡藤缠绕浅木小架，空秋千连在顶梁，根部嵌入双底槽；仅规划装饰外形。

```text
One Chinese garden swing arbor with two pale wooden posts, a curved top beam and an empty cream swing seat suspended on visible blush ropes. Rooted grape vines climb from two troughs integrated into its feet, bearing broad leaves and a few pale-pink grape clusters. Tiny gold joint caps accent the frame. No occupant, separate planters or landscape. Render one complete isolated 2D Don't Starve Together hand-painted game object, never a scene or a set. Sweet Chinese design in cherry-blossom pink, creamy white, pale wood and tiny gold accents; irregular deep-brown outlines, flat watercolor shading and readable sprite details. Do not use teal, turquoise, cyan or blue-green on the object, including its plants, water and light. Approximately 30-degree overhead three-quarter view, front and right side visible; bottom-centered ground contact, complete silhouette and generous clear padding, no cropped eaves or parts. Transparent background; no scenery, people, text, lettering, watermark, photographs or 3D rendering. Output RGBA with transparent alpha background; if unavailable, output pure white for later alpha extraction.
```

### sd46 · 海棠藤车

- prefab: `stella_decor_begonia_flower_cart`; kind: `decor`.
- Canvas: 768 x 768 px; world_height: 185; light_radius: 0; storage_slots: 0.
- reference_prefab: `pottedfern` (VANILLA CANDIDATE; PENDING TOOL-AGENT VERIFICATION).
- pickup_materials (proposed): `boards` x 3, `twigs` x 2, `petals` x 3.
- Design: 单前轮花车配长木柄与海棠藤，后撑脚保证独立站稳，不用商铺或多盆花拼数。

```text
One Chinese ornamental flower wheelbarrow with one large pale wooden spoked front wheel, two long handles and two short rear support feet. A cream scalloped planting box holds attached trailing begonia stems with broad blush blooms. Tiny gold wheel-hub accents complete its asymmetrical silhouette. No vendor, goods, extra pots or detached flowers. Render one complete isolated 2D Don't Starve Together hand-painted game object, never a scene or a set. Sweet Chinese design in cherry-blossom pink, creamy white, pale wood and tiny gold accents; irregular deep-brown outlines, flat watercolor shading and readable sprite details. Do not use teal, turquoise, cyan or blue-green on the object, including its plants, water and light. Approximately 30-degree overhead three-quarter view, front and right side visible; bottom-centered ground contact, complete silhouette and generous clear padding, no cropped eaves or parts. Transparent background; no scenery, people, text, lettering, watermark, photographs or 3D rendering. Output RGBA with transparent alpha background; if unavailable, output pure white for later alpha extraction.
```

### sd47 · 云纹鸟饮台

- prefab: `stella_decor_cloud_birdbath`; kind: `decor`.
- Canvas: 512 x 512 px; world_height: 180; light_radius: 0; storage_slots: 0.
- reference_prefab: `chesspiece_bishop` (VANILLA CANDIDATE; PENDING TOOL-AGENT VERIFICATION).
- pickup_materials (proposed): `cutstone` x 3, `rocks` x 1.
- Design: 云纹立柱承浅鸟饮盆，整盆水纹内收，无活鸟或水景场景。

```text
One Chinese garden birdbath with a shallow cream scalloped basin on a carved cloud-scroll column and broad pale stone foot. Contained water uses two simple blush-tinted ripple lines; tiny gold rim pins add warmth beside pale wooden inset bands. Show the entire column and basin. No birds, fountain spray, surrounding garden or additional basins. Render one complete isolated 2D Don't Starve Together hand-painted game object, never a scene or a set. Sweet Chinese design in cherry-blossom pink, creamy white, pale wood and tiny gold accents; irregular deep-brown outlines, flat watercolor shading and readable sprite details. Do not use teal, turquoise, cyan or blue-green on the object, including its plants, water and light. Approximately 30-degree overhead three-quarter view, front and right side visible; bottom-centered ground contact, complete silhouette and generous clear padding, no cropped eaves or parts. Transparent background; no scenery, people, text, lettering, watermark, photographs or 3D rendering. Output RGBA with transparent alpha background; if unavailable, output pure white for later alpha extraction.
```

### sd48 · 桂香太湖石

- prefab: `stella_decor_osmanthus_scholar_rock`; kind: `decor`.
- Canvas: 512 x 512 px; world_height: 205; light_radius: 0; storage_slots: 0.
- reference_prefab: `chesspiece_bishop` (VANILLA CANDIDATE; PENDING TOOL-AGENT VERIFICATION).
- pickup_materials (proposed): `rocks` x 4, `twigs` x 2, `petals` x 1.
- Design: 穿孔太湖石与一枝桂花共落浅盘，花枝从石缝扎根，不扩展成山水盆景组。

```text
One Chinese scholar-rock planter: a tall pierced cream Taihu stone with three large irregular openings rises from a shallow pale wooden tray. One small rooted osmanthus branch emerges from a crevice, carrying broad muted leaves and sparse blush-gold buds. A pink rim band ties the composition together. No mountains, loose rocks or surrounding plants. Render one complete isolated 2D Don't Starve Together hand-painted game object, never a scene or a set. Sweet Chinese design in cherry-blossom pink, creamy white, pale wood and tiny gold accents; irregular deep-brown outlines, flat watercolor shading and readable sprite details. Do not use teal, turquoise, cyan or blue-green on the object, including its plants, water and light. Approximately 30-degree overhead three-quarter view, front and right side visible; bottom-centered ground contact, complete silhouette and generous clear padding, no cropped eaves or parts. Transparent background; no scenery, people, text, lettering, watermark, photographs or 3D rendering. Output RGBA with transparent alpha background; if unavailable, output pure white for later alpha extraction.
```

### sd49 · 菱格育苗台

- prefab: `stella_decor_diamond_seedling_bench`; kind: `decor`.
- Canvas: 768 x 768 px; world_height: 210; light_radius: 0; storage_slots: 0.
- reference_prefab: `pottedfern` (VANILLA CANDIDATE; PENDING TOOL-AGENT VERIFICATION).
- pickup_materials (proposed): `boards` x 3, `twigs` x 2, `seeds` x 2.
- Design: 三阶育苗台用菱格背板与固定浅育苗格成形，幼叶稀疏可辨，不另设储物格。

```text
One Chinese seedling bench with three stepped pale wooden tiers and a diamond-lattice back. Each tier has one built-in cream shallow planting trough holding a few distinct broad seedlings, not many detached pots. Blush shelf lips, splayed feet and tiny gold corner caps soften the structure. Keep the seedlings sparse and the complete bench visible; no greenhouse scene. Render one complete isolated 2D Don't Starve Together hand-painted game object, never a scene or a set. Sweet Chinese design in cherry-blossom pink, creamy white, pale wood and tiny gold accents; irregular deep-brown outlines, flat watercolor shading and readable sprite details. Do not use teal, turquoise, cyan or blue-green on the object, including its plants, water and light. Approximately 30-degree overhead three-quarter view, front and right side visible; bottom-centered ground contact, complete silhouette and generous clear padding, no cropped eaves or parts. Transparent background; no scenery, people, text, lettering, watermark, photographs or 3D rendering. Output RGBA with transparent alpha background; if unavailable, output pure white for later alpha extraction.
```

### sd50 · 竹节滴泉台

- prefab: `stella_decor_bamboo_spout_fountain`; kind: `decor`.
- Canvas: 512 x 512 px; world_height: 180; light_radius: 0; storage_slots: 0.
- reference_prefab: `waterpump` (VANILLA CANDIDATE; PENDING TOOL-AGENT VERIFICATION).
- pickup_materials (proposed): `twigs` x 4, `cutstone` x 2, `rocks` x 1.
- Design: 固定竹节出水嘴立在八角浅盆内，细水线不越盆沿，不采用日式摆动竹筒结构。

```text
One Chinese ornamental bamboo-spout fountain built into a cream octagonal basin. A fixed upright pale bamboo post carries a short horizontal spout; one narrow water thread falls into the contained basin. Blush cloud-relief sides and a tiny gold lotus cap provide detail. No rocking bamboo mechanism, surrounding pond, scenery or separate water vessels. Render one complete isolated 2D Don't Starve Together hand-painted game object, never a scene or a set. Sweet Chinese design in cherry-blossom pink, creamy white, pale wood and tiny gold accents; irregular deep-brown outlines, flat watercolor shading and readable sprite details. Do not use teal, turquoise, cyan or blue-green on the object, including its plants, water and light. Approximately 30-degree overhead three-quarter view, front and right side visible; bottom-centered ground contact, complete silhouette and generous clear padding, no cropped eaves or parts. Transparent background; no scenery, people, text, lettering, watermark, photographs or 3D rendering. Output RGBA with transparent alpha background; if unavailable, output pure white for later alpha extraction.
```

## 中式装饰建筑与商铺

### sd51 · 杏雨客栈

- prefab: `stella_decor_apricot_rain_inn`; kind: `decor`.
- Canvas: 768 x 768 px; world_height: 320; light_radius: 0; storage_slots: 0.
- reference_prefab: `pighouse` (VANILLA CANDIDATE; PENDING TOOL-AGENT VERIFICATION).
- pickup_materials (proposed): `boards` x 6, `cutstone` x 4, `silk` x 2.
- Design: 双层中式客栈外观以错层瓦檐、杏花浮雕窗板与单入口为识别点，不制作室内。

```text
One complete exterior-only Chinese miniature inn with two offset stories, blush tiled roofs and generous curled cream eaves. Pale timber frames enclose cream walls; closed upper shutters carry apricot-blossom relief. One closed entrance and two small unlit attached lanterns mark the front. No text sign, interior, cutaway, courtyard, guests or adjoining buildings. Include the entire roof and building base. Render one complete isolated 2D Don't Starve Together hand-painted game object, never a scene or a set. Sweet Chinese design in cherry-blossom pink, creamy white, pale wood and tiny gold accents; irregular deep-brown outlines, flat watercolor shading and readable sprite details. Do not use teal, turquoise, cyan or blue-green on the object, including its plants, water and light. Approximately 30-degree overhead three-quarter view, front and right side visible; bottom-centered ground contact, complete silhouette and generous clear padding, no cropped eaves or parts. Transparent background; no scenery, people, text, lettering, watermark, photographs or 3D rendering. Output RGBA with transparent alpha background; if unavailable, output pure white for later alpha extraction.
```

### sd52 · 莲风茶亭

- prefab: `stella_decor_lotus_breeze_tea_pavilion`; kind: `decor`.
- Canvas: 768 x 768 px; world_height: 305; light_radius: 0; storage_slots: 0.
- reference_prefab: `siestahut` (VANILLA CANDIDATE; PENDING TOOL-AGENT VERIFICATION).
- pickup_materials (proposed): `boards` x 5, `cutstone` x 3, `silk` x 1.
- Design: 六柱六角茶亭配单层莲瓣翘檐，亭心仅固定一枚小茶托，独立外部建筑非室内场景。

```text
One complete exterior Chinese hexagonal tea pavilion with six pale wooden posts, one broad blush lotus-petal tiled roof and cream upturned eaves. A low connected platform and short balustrades frame open sides. One small fixed tea tray is built into the center support. No room rendering, cutaway, people, text sign, surrounding seats or garden. Show every roof tip and platform edge. Render one complete isolated 2D Don't Starve Together hand-painted game object, never a scene or a set. Sweet Chinese design in cherry-blossom pink, creamy white, pale wood and tiny gold accents; irregular deep-brown outlines, flat watercolor shading and readable sprite details. Do not use teal, turquoise, cyan or blue-green on the object, including its plants, water and light. Approximately 30-degree overhead three-quarter view, front and right side visible; bottom-centered ground contact, complete silhouette and generous clear padding, no cropped eaves or parts. Transparent background; no scenery, people, text, lettering, watermark, photographs or 3D rendering. Output RGBA with transparent alpha background; if unavailable, output pure white for later alpha extraction.
```

### sd53 · 桃酥点心铺

- prefab: `stella_decor_peach_pastry_shop`; kind: `decor`.
- Canvas: 768 x 768 px; world_height: 275; light_radius: 0; storage_slots: 0.
- reference_prefab: `pighouse` (VANILLA CANDIDATE; PENDING TOOL-AGENT VERIFICATION).
- pickup_materials (proposed): `boards` x 5, `cutstone` x 3, `papyrus` x 1.
- Design: 小点心铺的整瓦檐、闭门与固定售卖台自成一体，糕点图形浮雕替代文字招牌。

```text
One complete exterior Chinese pastry shop with a low blush hipped tile roof, cream curved eaves, pale wooden facade and closed side door. A front counter has one fixed tray of three stylized peach-shaped pastries; a pastry relief above it is pictorial, never lettering. No interior, vendor, detached goods, street or adjoining shops. Keep the full roof and grounded base visible. Render one complete isolated 2D Don't Starve Together hand-painted game object, never a scene or a set. Sweet Chinese design in cherry-blossom pink, creamy white, pale wood and tiny gold accents; irregular deep-brown outlines, flat watercolor shading and readable sprite details. Do not use teal, turquoise, cyan or blue-green on the object, including its plants, water and light. Approximately 30-degree overhead three-quarter view, front and right side visible; bottom-centered ground contact, complete silhouette and generous clear padding, no cropped eaves or parts. Transparent background; no scenery, people, text, lettering, watermark, photographs or 3D rendering. Output RGBA with transparent alpha background; if unavailable, output pure white for later alpha extraction.
```

### sd54 · 绫花绸庄

- prefab: `stella_decor_silk_blossom_shop`; kind: `decor`.
- Canvas: 768 x 768 px; world_height: 285; light_radius: 0; storage_slots: 0.
- reference_prefab: `pighouse` (VANILLA CANDIDATE; PENDING TOOL-AGENT VERIFICATION).
- pickup_materials (proposed): `boards` x 5, `silk` x 4, `cutstone` x 2.
- Design: 横向绸庄外立面以偏侧绢篷和固定绸卷窗架区分点心铺，完整屋顶下不画内景。

```text
One complete exterior Chinese silk shop with a broad cream hipped roof, blush ridge tiles and a pale wooden rectangular facade. One side has a short attached scalloped silk awning; a closed-front display rack holds three secured cream-and-blush fabric rolls. Gold tie collars are sparse. No interior, text sign, vendor, loose merchandise or street. Include every eave and base corner. Render one complete isolated 2D Don't Starve Together hand-painted game object, never a scene or a set. Sweet Chinese design in cherry-blossom pink, creamy white, pale wood and tiny gold accents; irregular deep-brown outlines, flat watercolor shading and readable sprite details. Do not use teal, turquoise, cyan or blue-green on the object, including its plants, water and light. Approximately 30-degree overhead three-quarter view, front and right side visible; bottom-centered ground contact, complete silhouette and generous clear padding, no cropped eaves or parts. Transparent background; no scenery, people, text, lettering, watermark, photographs or 3D rendering. Output RGBA with transparent alpha background; if unavailable, output pure white for later alpha extraction.
```

### sd55 · 玉盏茶铺

- prefab: `stella_decor_jade_cup_teashop`; kind: `decor`.
- Canvas: 768 x 768 px; world_height: 295; light_radius: 0; storage_slots: 0.
- reference_prefab: `pighouse` (VANILLA CANDIDATE; PENDING TOOL-AGENT VERIFICATION).
- pickup_materials (proposed): `boards` x 5, `cutstone` x 3, `rocks` x 2.
- Design: 窄高茶铺采用圆脊小山墙、茶壶图形木雕与封闭短售卖台，外形不同于开放茶亭。

```text
One complete exterior Chinese tea shop with a tall narrow bay, rounded blush tiled gable roof and cream eaves. Pale timber frames enclose closed shutters and a small fixed front service counter. A large teapot-shaped wooden facade applique replaces any written sign, accented by tiny gold rivets. No interior, vendor, loose teaware, street or neighboring buildings. Show the entire roof and foundation. Render one complete isolated 2D Don't Starve Together hand-painted game object, never a scene or a set. Sweet Chinese design in cherry-blossom pink, creamy white, pale wood and tiny gold accents; irregular deep-brown outlines, flat watercolor shading and readable sprite details. Do not use teal, turquoise, cyan or blue-green on the object, including its plants, water and light. Approximately 30-degree overhead three-quarter view, front and right side visible; bottom-centered ground contact, complete silhouette and generous clear padding, no cropped eaves or parts. Transparent background; no scenery, people, text, lettering, watermark, photographs or 3D rendering. Output RGBA with transparent alpha background; if unavailable, output pure white for later alpha extraction.
```

### sd56 · 听雨水榭

- prefab: `stella_decor_rain_listening_pavilion`; kind: `decor`.
- Canvas: 768 x 768 px; world_height: 300; light_radius: 0; storage_slots: 0.
- reference_prefab: `siestahut` (VANILLA CANDIDATE; PENDING TOOL-AGENT VERIFICATION).
- pickup_materials (proposed): `boards` x 5, `cutstone` x 4, `rope` x 1.
- Design: 长方架高水榭带低栏、四柱与双层偏檐，仅呈现建筑及落地基座，不附水面。

```text
One complete exterior Chinese waterside-style pavilion, isolated without water: a long raised cream platform, four pale wooden posts, low blush balustrades and an offset double-eave tiled roof. Show the connected support piers down to the base and all curled roof tips. Sparse gold bracket pins add detail. No interior scene, cutaway, river, bridge, people or surrounding structures. Render one complete isolated 2D Don't Starve Together hand-painted game object, never a scene or a set. Sweet Chinese design in cherry-blossom pink, creamy white, pale wood and tiny gold accents; irregular deep-brown outlines, flat watercolor shading and readable sprite details. Do not use teal, turquoise, cyan or blue-green on the object, including its plants, water and light. Approximately 30-degree overhead three-quarter view, front and right side visible; bottom-centered ground contact, complete silhouette and generous clear padding, no cropped eaves or parts. Transparent background; no scenery, people, text, lettering, watermark, photographs or 3D rendering. Output RGBA with transparent alpha background; if unavailable, output pure white for later alpha extraction.
```

### sd57 · 双云牌楼

- prefab: `stella_decor_twin_cloud_archway`; kind: `gate`.
- Canvas: 768 x 768 px; world_height: 310; light_radius: 0; storage_slots: 0.
- reference_prefab: `fence_gate` (VANILLA CANDIDATE; PENDING TOOL-AGENT VERIFICATION).
- pickup_materials (proposed): `boards` x 5, `cutstone` x 3, `goldnugget` x 1.
- Design: 双细柱与宽翘檐组成礼仪牌楼，上梁双云漏雕、无字无匾，中央保持通透通行。

```text
One complete freestanding Chinese ceremonial archway with two tall pale wooden pillars on cream stone plinths and a wide blush tiled roof with curled eaves. Two mirrored cloud cutouts ornament the upper beam, using tiny gold joint caps but no plaque or lettering. Leave the central passage fully open. No rooms, courtyard, connected walls, people or adjoining buildings; include the full roof. Render one complete isolated 2D Don't Starve Together hand-painted game object, never a scene or a set. Sweet Chinese design in cherry-blossom pink, creamy white, pale wood and tiny gold accents; irregular deep-brown outlines, flat watercolor shading and readable sprite details. Do not use teal, turquoise, cyan or blue-green on the object, including its plants, water and light. Approximately 30-degree overhead three-quarter view, front and right side visible; bottom-centered ground contact, complete silhouette and generous clear padding, no cropped eaves or parts. Transparent background; no scenery, people, text, lettering, watermark, photographs or 3D rendering. Output RGBA with transparent alpha background; if unavailable, output pure white for later alpha extraction.
```

### sd58 · 花信驿亭

- prefab: `stella_decor_blossom_post_kiosk`; kind: `decor`.
- Canvas: 768 x 768 px; world_height: 265; light_radius: 0; storage_slots: 0.
- reference_prefab: `pighouse` (VANILLA CANDIDATE; PENDING TOOL-AGENT VERIFICATION).
- pickup_materials (proposed): `boards` x 4, `cutstone` x 2, `papyrus` x 2.
- Design: 八角小驿亭用封闭窗板、内嵌投递口和信封浮雕表达邮驿，不设实际邮件储物功能。

```text
One complete exterior Chinese octagonal post kiosk with a compact blush tiled umbrella roof, cream wall panels and pale wooden corner posts. Closed shutters surround an integrated small delivery slot with an envelope-shaped relief, not written markings. Tiny gold trim accents the slot. No interior, staff, loose letters, mailbox beside it or street scene. Show all eaves and the entire footed base. Render one complete isolated 2D Don't Starve Together hand-painted game object, never a scene or a set. Sweet Chinese design in cherry-blossom pink, creamy white, pale wood and tiny gold accents; irregular deep-brown outlines, flat watercolor shading and readable sprite details. Do not use teal, turquoise, cyan or blue-green on the object, including its plants, water and light. Approximately 30-degree overhead three-quarter view, front and right side visible; bottom-centered ground contact, complete silhouette and generous clear padding, no cropped eaves or parts. Transparent background; no scenery, people, text, lettering, watermark, photographs or 3D rendering. Output RGBA with transparent alpha background; if unavailable, output pure white for later alpha extraction.
```

### sd59 · 绣扇雅铺

- prefab: `stella_decor_embroidered_fan_shop`; kind: `decor`.
- Canvas: 768 x 768 px; world_height: 280; light_radius: 0; storage_slots: 0.
- reference_prefab: `pighouse` (VANILLA CANDIDATE; PENDING TOOL-AGENT VERIFICATION).
- pickup_materials (proposed): `boards` x 5, `silk` x 3, `cutstone` x 2.
- Design: 扇形舒展屋檐与放射窗格构成扇铺外观，三枚绣扇固定于封闭展示面，不摆摊成场景。

```text
One complete exterior Chinese fan shop with a broad fan-swept blush tiled roof, cream scalloped eaves and radial pale wooden facade lattice. Three distinct embroidered silk fans are secured to one closed display panel, using simple petal motifs without text. Tiny gold hinge dots accent the frame. No interior, vendor, loose fans, street or extra stalls. Keep every roof tip and foundation visible. Render one complete isolated 2D Don't Starve Together hand-painted game object, never a scene or a set. Sweet Chinese design in cherry-blossom pink, creamy white, pale wood and tiny gold accents; irregular deep-brown outlines, flat watercolor shading and readable sprite details. Do not use teal, turquoise, cyan or blue-green on the object, including its plants, water and light. Approximately 30-degree overhead three-quarter view, front and right side visible; bottom-centered ground contact, complete silhouette and generous clear padding, no cropped eaves or parts. Transparent background; no scenery, people, text, lettering, watermark, photographs or 3D rendering. Output RGBA with transparent alpha background; if unavailable, output pure white for later alpha extraction.
```

### sd60 · 锦鲤照壁

- prefab: `stella_decor_koi_spirit_wall`; kind: `decor`.
- Canvas: 768 x 768 px; world_height: 290; light_radius: 0; storage_slots: 0.
- reference_prefab: `wall_stone` (VANILLA CANDIDATE; PENDING TOOL-AGENT VERIFICATION).
- pickup_materials (proposed): `cutstone` x 5, `boards` x 2, `goldnugget` x 1.
- Design: 高身独立照壁以锦鲤浮雕、云水内框和完整小瓦檐构成装饰建筑，非矮篱或通行门。

```text
One complete freestanding Chinese ornamental spirit wall on a broad cream stone plinth. A tall solid rectangular panel holds two large carved blush koi circling a cloud-water medallion within pale wooden inset borders. A small swept tile roof caps the wall, with tiny gold fasteners. Fish are reliefs, not animals. No doorway, adjoining walls, interior, courtyard or scenery; retain every roof tip. Render one complete isolated 2D Don't Starve Together hand-painted game object, never a scene or a set. Sweet Chinese design in cherry-blossom pink, creamy white, pale wood and tiny gold accents; irregular deep-brown outlines, flat watercolor shading and readable sprite details. Do not use teal, turquoise, cyan or blue-green on the object, including its plants, water and light. Approximately 30-degree overhead three-quarter view, front and right side visible; bottom-centered ground contact, complete silhouette and generous clear padding, no cropped eaves or parts. Transparent background; no scenery, people, text, lettering, watermark, photographs or 3D rendering. Output RGBA with transparent alpha background; if unavailable, output pure white for later alpha extraction.
```

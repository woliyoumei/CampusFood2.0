# 觅食 V8.0（CampusFood2.0）

《鸿蒙 HarmonyOS 应用开发基础》第 8 章作业：动画与数据在线化专项。  
本期在 `CampusFood`（V7.0）基础上做增量迭代，**原 `CampusFood` 文件夹未做任何改动**，全部新代码都在本目录 `CampusFood2.0`。

- 应用名：觅食
- 工程目录：`CampusFood2.0`
- 模块：`entry`
- bundleName：`com.zzut.rj.mishi`
- versionName：`0.8.0`
- 目标：兼容 API 12（`compatibleSdkVersion 5.0.0(12)`），使用当前 DevEco Studio / SDK 26 工具链构建
- 已验证：hvigor 完整构建 `BUILD SUCCESSFUL`（退出码 0）；配套服务器接口 `/student`、`/menu`、`/review`、`/order`、`/admin/menu` 及 `启动服务器.bat` 已逐项验证
- Git：本目录已初始化仓库，提交并创建 tag `v0.8-network`
- GitHub 公开仓库：<https://github.com/woliyoumei/CampusFood2.0>

## 一、快速运行

克隆公开仓库：

```bash
git clone https://github.com/woliyoumei/CampusFood2.0.git
cd CampusFood2.0
ohpm install --all
```

### 1. 打开工程

用 DevEco Studio 打开本文件夹（`CampusFood2.0`），等待 Sync 完成。  
工程已在根目录 `oh-package.json5` 声明：

```json5
"dependencies": {
  "@ohos/axios": "2.2.4"
}
```

如果换机器后依赖没有自动安装，可在 DevEco Studio 的终端执行：

```bash
ohpm install --all
```

> 本机工作目录已安装 `oh_modules`，可直接构建。Git 仓库按 `.gitignore` 不提交 `oh_modules`、`.hvigor` 与 `entry/build`；其他人克隆后请先执行 `ohpm install --all`，再在 DevEco Studio 中 Sync。

### 2. 启动配套服务器

本工程没有使用老师随堂提供的服务器源码（原目录中未找到），已按确认书附录 B 的契约内置一台零依赖 Node.js 服务器。

- 双击项目根目录的 **`启动服务器.bat`**
- 或在终端执行：`node server/server.js`（需要 Node.js；也可使用 DevEco Studio 自带的 Node）
- 端口：`3000`
- 控制台会输出形如：

```text
server running at http://192.168.170.225:3000
local: http://127.0.0.1:3000
```

启动后保持该窗口开启。

### 3. 配置服务地址（唯一一处）

打开：

```text
entry/src/main/ets/network/ApiConfig.ets
```

把 `BASE_URL` 改为服务器窗口打印出来的地址。当前开发机是：

```ts
export const BASE_URL: string = 'http://192.168.170.225:3000';
```

验收环境 IP 可能变化，**只改这一处**即可。真机与电脑需处于同一局域网；模拟器请使用能访问到宿主机的地址。  
**即使不启动服务器也可以运行**：菜单会自动落到 `resources/rawfile/menu.json` 的离线菜单，并显示“网络不佳，当前展示离线菜单”提示。订单/评价也各有离线兜底。

### 4. 运行

在 DevEco Studio 选择 `entry` 模块，运行到模拟器或真机即可（真机首次安装按 DevEco Studio 提示配置自动签名）。

建议使用 **模拟器或真机** 完成动画验收：预览器对 `bindContentCover`、共享元素转场、跨页面 LocalStorage 的表现与真机可能不同，而且预览器通常无法访问局域网 HTTP 服务，会自动进入离线菜单。

## 二、页面与演示路线

1. **开屏广告**：冷启动进入 `pages/Splash`，`bindContentCover + ModalTransition.ALPHA`，3 秒倒计时，右上角可跳过。
2. **首页**：`pages/HomePage`，任意店铺“进店”进入菜单；头图购物车角标可进入购物车。
3. **菜单**：`pages/Menu`，从 `GET /menu` 加载，四态切换（加载中/有数据/空/失败），离线显示兜底提示。
4. **选规格与加购**：点击“选规格”弹出 `bindSheet` 半屏面板；选好后回填购物车；加购时角标与按钮各自弹跳。
5. **购物车**：`pages/Cart`，条目增删时右侧滑入、左侧滑出；底部提供 A-09 预设转场对照与 A-04 倒计时。
6. **详情**：点击菜品图片进入 `pages/Detail`，列表端与详情端共享 `dish_img_<id>` 图片；同学评价由 axios 加载。
7. **提交订单**：购物车“提交订单”通过 rcp `POST /order`，成功（2xx）后进入 `pages/DeliveryPage`；非 2xx 留在购物车并提示失败。
8. **配送动画**：订单页显示 8 帧小货车（装货→出发→送达），提供暂停/继续按钮。

V7 回归入口在“设置 → V8.0 在线点餐”以及首页底部原有的“订单/评论/设置”导航中：

- 夜间模式持久化（`PersistentStorage`）
- “继续查看”上次店铺持久化
- V7 订单详情、15 分钟倒计时、旧收银台 `PayAbility`（含 `onNewWant` 金额刷新）
- 评论、搜索等 V7 页面全部保留

## 三、四个特殊状态怎么演示

| 状态 | 触发方式 |
|------|----------|
| 加载中 | 进入菜单页的前 2 秒（旋转的 loading_ring） |
| 有数据 | 启动服务器后进入菜单；或断网时自动展示离线菜单（带离线提示） |
| 空数据 | 在菜单页搜索一个不存在的菜名并点“搜索” |
| 请求失败 | 关闭服务器，并临时把 `entry/src/main/resources/rawfile/menu.json` 改名/移走，再点菜单页右上角刷新；恢复文件后点“重试” |

> 只关闭服务器会触发 B-07 的离线兜底（有数据 + 离线提示），不会进入失败态；这与需求“断网必须有降级”一致。

服务端改价/库存/售罄可用（服务进程内存态，重启恢复）：

```powershell
Invoke-RestMethod -Uri 'http://127.0.0.1:3000/admin/menu' -Method Post `
  -ContentType 'application/json' -Body '{"id":"d1","price":16.5,"stock":3,"soldOut":false}'
```

然后在菜单页点右上角 `↻` 重新加载即可看到价格和库存变化。

提交空订单可触发非 2xx：

```powershell
Invoke-RestMethod -Uri 'http://127.0.0.1:3000/order' -Method Post `
  -ContentType 'application/json' -Body '{"items":[]}'
```

## 四、目录结构

```text
CampusFood2.0/
├─ AppScope/                             应用级配置（0.8.0 / com.zzut.rj.mishi）
├─ entry/src/main/
│  ├─ module.json5                       联网权限等
│  ├─ ets/
│  │  ├─ anim/
│  │  │  ├─ CartBounce.ets               A-01 角标弹跳（animateTo 闭包）
│  │  │  ├─ LoadingSpin.ets              A-02 animation 属性转圈
│  │  │  ├─ TruckFrame.ets               A-03 ImageAnimator 8 帧配送
│  │  │  ├─ OrderCountdown.ets           A-04 Animator 倒计时
│  │  │  └─ DishTransition.ets           A-10 共享元素 id 与选项
│  │  ├─ components/
│  │  │  ├─ HalfSheetDetail.ets          A-05 bindSheet 内容
│  │  │  ├─ DishCard.ets                 A-07/A-08/A-10 菜品卡片
│  │  │  ├─ EmptyBox.ets                 B-09 空/失败态
│  │  │  └─ OfflineBanner.ets            B-07 离线条
│  │  ├─ network/
│  │  │  ├─ ApiConfig.ets                BASE_URL 唯一出处
│  │  │  ├─ HttpClient.ets               B-03 Network Kit http + 兜底
│  │  │  ├─ RcpOrderApi.ets              B-04 rcp
│  │  │  ├─ AxiosReviewApi.ets           B-05 axios
│  │  │  ├─ MockData.ets                 B-07 rawfile 读取
│  │  │  └─ NetworkTypes.ets             DTO / 结果类型
│  │  ├─ state/
│  │  │  ├─ CartService.ets              购物车事实源
│  │  │  └─ FavoriteService.ets          收藏状态
│  │  ├─ pages/
│  │  │  ├─ Splash.ets                   A-06
│  │  │  ├─ Menu.ets                     B-03/B-07/B-09
│  │  │  ├─ Cart.ets                     A-04/A-09/B-04/B-07
│  │  │  ├─ Detail.ets                   A-05/A-10/B-05
│  │  │  ├─ DeliveryPage.ets             A-03
│  │  │  └─ HomePage/SearchPage/OrderPage/CommentPage/SettingPage/PayPage（V7 保留）
│  │  └─ entryability/ payability/ common/（V7 保留并接入 V8）
│  ├─ resources/base/media/              菜品插画、loading_ring、truck_1..8
│  └─ resources/rawfile/
│     ├─ menu.json                       离线菜单
│     └─ reviews.json                    离线评价
├─ server/
│  ├─ server.js                          配套 Node 服务器
│  └─ orders.json                        订单落盘（初始为空）
├─ docs/
│  ├─ 网络选型说明.md                    B-06 + B-01/B-03/B-04/B-05/B-08 说明
│  ├─ 第8章验收对照表.md                 A/B 包逐项对照
│  └─ 需求确认回执.md                    确认书第十一节的技术侧答复模板
├─ 启动服务器.bat
├─ change.md                             改动清单、设计与遗留
└─ README.md
```

## 五、V8.0 功能落点速查

| 编号 | 文件 | 说明 |
|------|------|------|
| A-01 | `anim/CartBounce.ets`、`components/DishCard.ets` | `animateTo(AnimateParam, 闭包)`；角标 180+190ms，按钮 160+190ms |
| A-02 | `anim/LoadingSpin.ets` | `.animation({iterations:-1, curve:Curve.Linear})`，父页面移除组件即停止 |
| A-03 | `anim/TruckFrame.ets` | 8 帧、每帧 110ms、`Initial -> Running`、暂停/继续 |
| A-04 | `anim/OrderCountdown.ets` | `Animator.create`，15 分钟环形进度，五种控制 |
| A-05 | `components/HalfSheetDetail.ets` | `bindSheet`，`height:'58%'`、`showClose:true`、`@Link` 回传 |
| A-06 | `pages/Splash.ets` | `bindContentCover`，`modalTransition: ALPHA` |
| A-07 | `components/DishCard.ets` | 长按 `bindContextMenu`，更多按钮 `bindMenu`，收藏写入 AppStorage |
| A-08 | `components/DishCard.ets` | 售罄/新品 `bindPopup`，`messageOptions.textColor/font` |
| A-09 | `pages/Cart.ets` | `TransitionEffect.opacity/translate/scale + combine + asymmetric + animation` |
| A-10 | `anim/DishTransition.ets`、`pages/Menu.ets`、`pages/Detail.ets` | id = `dish_img_` + 菜品 id，380ms，Exchange |
| B-01 | `entry/src/main/module.json5` | 只声明 INTERNET、GET_NETWORK_INFO |
| B-02 | `network/ApiConfig.ets`、`server/server.js` | BASE_URL 唯一，配套服务器 |
| B-03 | `network/HttpClient.ets` | `createHttp` → `request` → `finally destroy` |
| B-04 | `network/RcpOrderApi.ets` | `createSession` → `post` → 读 status/body → `close` |
| B-05 | `network/AxiosReviewApi.ets` | `axios.create()` + `get()` |
| B-06 | `docs/网络选型说明.md` | 三种请求方式横向对比与选型结论 |
| B-07 | `network/MockData.ets`、`rawfile/menu.json`、`Menu.ets` | 2 秒级兜底 + 可关闭离线条 |
| B-08 | `network/HttpClient.ets`、`server/server.js` | `encodeURIComponent`、空格归一化、5MB 保护 |
| B-09 | `pages/Menu.ets` | `pageState` 四态 + `if` 条件渲染 + 重试 |

更细的验收口径、知识点说明和现场演示步骤见 `docs/第8章验收对照表.md`。

## 六、注意事项

- **不要修改 `BASE_URL` 以外的地址**：所有请求都由 `ApiConfig.ets` 拼接路径，页面/组件中没有 http/rcp/axios 的直接导入。
- **服务器重启会清空 `/admin/menu` 的内存覆盖**，菜单恢复 rawfile 初始价/库存；订单在 `server/orders.json` 中持久化。
- **A-04、A-08 虽为 Could 项，本工程均已实现**，可用于创新附加分。
- 原 V7 的 `PayPage` / `PayAbility` 仍是本地模拟收银台，不接第三方支付；V8 新订单页专注“rcp 提交 + 配送帧动画”，没有改动 V7 支付代码，支付演示请从“设置 → V7 收银台回归”进入。
- 所有菜品插画、loading、8 帧小货车素材均为本工程本地生成并放在 `resources/base/media`，无外部图片依赖。

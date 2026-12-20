# V8.0 改动清单（change.md）

公开仓库：<https://github.com/woliyoumei/CampusFood2.0>

本期由 V7.0（原 `CampusFood`，未改动）迭代到 V8.0（本目录 `CampusFood2.0`）。  
主题：第 8 章动画与数据在线化专项；版本号 `0.8.0`；bundleName `com.zzut.rj.mishi`。

## 一、新增文件

### 1. 网络层（V8 新增）

| 文件 | 作用 |
|------|------|
| `entry/src/main/ets/network/ApiConfig.ets` | `BASE_URL` 唯一出处；接口路径、2000ms 超时、5MB 上限 |
| `entry/src/main/ets/network/NetworkTypes.ets` | Dish/Review/Order 的 DTO、Mapper、加载结果类 |
| `entry/src/main/ets/network/HttpClient.ets` | B-03 http 拉菜单；B-07 失败切 rawfile；B-08 编码/5MB 检查 |
| `entry/src/main/ets/network/RcpOrderApi.ets` | B-04 rcp 提交订单；非 2xx 失败；网络异常离线订单；close |
| `entry/src/main/ets/network/AxiosReviewApi.ets` | B-05 axios 拉评价；create() 统一实例 |
| `entry/src/main/ets/network/MockData.ets` | B-07 读取 rawfile 菜单/评价兜底 |

### 2. 动效层（V8 新增）

| 文件 | 作用 |
|------|------|
| `entry/src/main/ets/anim/CartBounce.ets` | A-01 角标弹跳，animateTo 闭包 |
| `entry/src/main/ets/anim/LoadingSpin.ets` | A-02 animation 属性匀速转圈 |
| `entry/src/main/ets/anim/TruckFrame.ets` | A-03 ImageAnimator 8 帧配送、暂停/继续 |
| `entry/src/main/ets/anim/OrderCountdown.ets` | A-04 Animator 15 分钟倒计时（Could，实现） |
| `entry/src/main/ets/anim/DishTransition.ets` | A-10 共享元素 id 与 options |

### 3. 页面与组件（V8 新增）

| 文件 | 作用 |
|------|------|
| `entry/src/main/ets/pages/Splash.ets` | A-06 开屏广告全屏模态、3 秒倒计时、跳过/返回拦截 |
| `entry/src/main/ets/pages/Menu.ets` | 在线菜单、四态状态机、搜索/分类、离线条、bindSheet、加购弹跳 |
| `entry/src/main/ets/pages/Cart.ets` | A-09 条目转场、A-04 倒计时、凑单推荐、转场对照、B-04 提交订单 |
| `entry/src/main/ets/pages/Detail.ets` | A-10 共享元素承接、B-05 axios 评价、规格面板 |
| `entry/src/main/ets/pages/DeliveryPage.ets` | A-03 配送帧动画、订单回执/条码信息 |
| `entry/src/main/ets/components/HalfSheetDetail.ets` | A-05 半屏规格内容，@Link 回传 |
| `entry/src/main/ets/components/DishCard.ets` | A-01/A-07/A-08/A-10 菜品卡片 |
| `entry/src/main/ets/components/EmptyBox.ets` | B-09 空/失败态 |
| `entry/src/main/ets/components/OfflineBanner.ets` | B-07 离线提示条 |
| `entry/src/main/ets/state/CartService.ets` | 购物车统一事实源（AppStorage 同步） |
| `entry/src/main/ets/state/FavoriteService.ets` | A-07 收藏状态 |
| `entry/src/main/ets/common/DishAssets.ets` | 菜品插画键到资源的映射 |

### 4. 数据与素材

| 文件 | 作用 |
|------|------|
| `entry/src/main/resources/rawfile/menu.json` | 离线菜单（6 道菜，含售罄/新品/库存/价格） |
| `entry/src/main/resources/rawfile/reviews.json` | 离线评价（9 条） |
| `entry/src/main/resources/base/media/dish_*.png` | 6 张菜品插画（ramen/tomato/beef/tofu/drink/egg） |
| `entry/src/main/resources/base/media/loading_ring.png` | 加载转圈图标 |
| `entry/src/main/resources/base/media/truck_1.png` … `truck_8.png` | 8 帧配送小货车（装货→行驶→送达） |

### 5. 服务器与文档

| 文件 | 作用 |
|------|------|
| `server/server.js` | 零依赖 Node 服务器：/student、/menu、/review、/order、/orders、/admin/menu |
| `server/orders.json` | 订单持久化文件（初始 `[]`） |
| `启动服务器.bat` | Windows 一键启动服务器（自动找 PATH 或 DevEco 自带 Node） |
| `README.md` | 运行说明、演示路线、四态/故障演示、目录 |
| `docs/网络选型说明.md` | B-06 对比 + B-01/03/04/05/08 知识说明 |
| `docs/第8章验收对照表.md` | A/B 包逐项验收对照与现场演示步骤 |
| `docs/需求确认回执.md` | 确认书第十一节技术侧答复模板 |

## 二、修改的既有文件

| 文件 | 修改内容 |
|------|----------|
| `AppScope/app.json5` | bundleName → `com.zzut.rj.mishi`，versionName → `0.8.0`，vendor → `zzut` |
| `AppScope/resources/base/element/string.json` | 应用名 → “觅食” |
| `entry/src/main/module.json5` | 新增 `requestPermissions`：INTERNET、GET_NETWORK_INFO（仅系统授权、两项） |
| `entry/src/main/resources/base/element/string.json` | 标签/描述改为“觅食 V8.0” |
| `entry/src/main/resources/base/profile/main_pages.json` | 注册 Splash、Menu、Cart、Detail、DeliveryPage；V7 页面继续保留 |
| `entry/src/main/ets/common/Constants.ets` | bundleName 更新；新增购物车/收藏/最近订单状态键 |
| `entry/src/main/ets/common/DataModels.ets` | Dish 扩展 rating/image/stock/soldOut/isNew/category/description/tags/shopId；新增 CartItem/ReviewModel/OrderLine/OrderRequest |
| `entry/src/main/ets/common/AppState.ets` | 初始化 V8 状态键（购物车、收藏、订单快照）；保留 V7 持久化 |
| `entry/src/main/ets/entryability/EntryAbility.ets` | 冷启动改为加载 `pages/Splash`；启动时重置 V8 购物车、初始化收藏；保留前后台倒计时回调 |
| `entry/src/main/ets/components/ShopCard.ets` | 进店路由由 V7 `OrderPage` 改为 V8 `Menu`（带 shopId/shopName），保留 lastShopId |
| `entry/src/main/ets/pages/SearchPage.ets` | 搜索结果进店路由改为 V8 `Menu` |
| `entry/src/main/ets/pages/HomePage.ets` | 顶部购物车可点击进入 Cart；保留原布局/搜索/评论/设置导航 |
| `entry/src/main/ets/pages/SettingPage.ets` | 新增 V8 在线点餐入口、V7 收银台回归入口、版本/BASE_URL 信息 |
| `oh-package.json5` | 根依赖新增 `@ohos/axios: 2.2.4` |
| `oh-package-lock.json5` | ohpm 安装 axios 2.2.4 后自动生成/更新 |

## 三、明确未改动/保留的 V7 文件

以下文件保持 V7 内容或仅通过相邻入口接入，未被重写：

- `entry/src/main/ets/payability/PayAbility.ets`（onNewWant 金额刷新仍保留）
- `entry/src/main/ets/pages/PayPage.ets`
- `entry/src/main/ets/pages/OrderPage.ets`（V7 订单/倒计时/收银台演示）
- `entry/src/main/ets/pages/CommentPage.ets` 及 `components/Comment*`、`Reply*`
- `entry/src/main/ets/common/DataRepository.ets`、`Theme.ets`、`Logger.ets`
- `AppScope` 图标、`entry` 资源中的 icon/startIcon
- `校园觅食-验收演示.html`（V7 验收演示页面，原样保留作历史参考）

其中 `OrderPage`、`PayPage`、`CommentPage` 在 V8 主流程中不是必经页，但均可从首页/设置进入，用于 V7 回归验收。

## 四、关键设计说明

1. **统一购物车事实源**：V8 使用 `CartService` 写 `AppStorage.cartItems/cartCount/cartTotal`；首页、菜单、详情、购物车都通过 `@StorageLink` / `@Prop` 观察。冷启动会清空 V8 购物车条目与角标，避免 V7 持久化的旧角标与新条目不一致；夜间模式、“继续查看”仍按 V7 持久化。
2. **状态层用新数组提交**：`CartService` 每次增删改都生成新 `CartItem` 数组并覆盖 AppStorage，保证 `ForEach` diff 和 A-09 转场能按 key 正确执行。
3. **四态与降级分离**：在线失败优先落 rawfile（B-07），只有在线和 rawfile 都失败才进入 ERROR（B-09）；因此“关服务器”会显示离线数据而不是失败页，符合“断网不能瘫痪”。
4. **订单失败判定**：rcp 非 2xx 是“服务端明确拒绝”，Cart 不跳页；网络异常/超时是“离线”，生成 `OFFLINE-...` 订单并进入 Delivery。这样既满足 B-04 的“失败提示且不跳页”，也满足 B-07 的离线主流程。
5. **BASE_URL 唯一**：所有请求通过 `ApiConfig.BASE_URL + API_PATHS.xxx` 拼接；页面/组件无 http/rcp/axios 直接导入。
6. **图片资源自包含**：菜品插画与配送帧为本地生成 PNG，避免未提供素材导致编译/运行缺图。
7. **服务器与工程一体**：`启动服务器.bat` 位于工程根目录，`server/server.js` 不依赖 npm 包；若本机没有 Node，会优先尝试常见 DevEco Studio 自带 Node 路径。

## 五、构建与接口验证记录

- hvigor 构建命令（本地验证）：`assembleHap --mode module ...` 结果：**BUILD SUCCESSFUL**
- 构建产物：`entry/build/default/outputs/default/entry-default-unsigned.hap`
- 服务器接口自测：
  - `GET /student` → `{"name":"小明","age":18}`
  - `GET /student?field=name` → `"小明"`
  - `GET /menu` → 6 条；`keyword=番茄鸡蛋 面` → 命中“番茄鸡蛋面”
  - `GET /review?dishId=d1` → 3 条
  - `POST /order`（正常 JSON）→ 201，写入 `server/orders.json`
  - `POST /order`（空 items）→ 400
  - `POST /admin/menu` 修改 d2 价格/库存后 `GET /menu` 生效
- 已清理测试订单（`orders.json` 恢复为空），重启服务器后内存覆盖会复位。

## 六、本期有意未做 / 遗留事项

1. **真机签名与录屏**：需要在本机 DevEco Studio 配置自动签名，并在模拟器/真机录制 3~5 分钟主流程视频；本目录不包含签名证书与视频。
2. **Git 仓库**：本目录已初始化 Git，并创建提交与 `v0.8-network` tag；`.gitignore` 忽略构建产物、`.hvigor` 与 `oh_modules`，依赖可由 `ohpm install --all` 重新安装。
3. **真实支付/登录/鉴权**：V7 收银台仍是本地模拟；V8 订单只落本机 Node 服务，不接第三方支付、登录、鉴权。
4. **管理员后台**：`/admin/menu` 仅用于验收演示服务端改价/库存，未做鉴权与持久化；服务重启恢复 rawfile 初始值。
5. **分页/文件下载**：当前菜单只有 6 条、远小于 5MB，未触发分页；已实现 5MB 上限拦截，未来超限建议按 B-08 用分页或 rcp `downloadToFile`。
6. **A-03 配送动画素材为本地示意图**：8 帧已覆盖装货→行驶→送达叙事，但不是真实拍摄/官方素材；如老师要求写实素材，可替换 `truck_*.png`（保持帧数与每帧时长不变）。
7. **服务器 IP 不固定**：`ApiConfig.BASE_URL` 当前指向开发机 `192.168.170.225:3000`；换网络必须改一行；不启动服务器时全局可离线运行。
8. **Base_URL 的当前机器 IP**：如以模拟器验收，请使用模拟器能访问的宿主机地址（必要时改 10.0.2.2 等）。

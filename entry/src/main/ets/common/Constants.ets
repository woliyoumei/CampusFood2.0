// V8.0 应用标识与需求确认书保持一致
export const BUNDLE_NAME: string = 'com.zzut.rj.mishi';
export const MODULE_NAME: string = 'entry';
export const ENTRY_ABILITY: string = 'EntryAbility';
export const PAY_ABILITY: string = 'PayAbility';
export const RESULT_PAY_SUCCESS: number = 1001;

export const KEY_SEARCH: string = 'searchKeyword';
export const KEY_NIGHT: string = 'nightMode';
export const KEY_CART: string = 'cartCount';
export const KEY_LAST_SHOP: string = 'lastShopId';
export const KEY_COMMENT_COUNT: string = 'commentCount';
export const KEY_LIKE_COUNT: string = 'likeCount';
export const KEY_COUNTDOWN: string = 'countdown';
// 倒计时运行标志：真机由 EntryAbility 前后台回调切换，
// 预览器由订单页的“切后台/回前台”按钮切换，页面级 timer 统一读取它。
export const KEY_COUNTDOWN_ACTIVE: string = 'countdownActive';
export const KEY_PAY_AMOUNT: string = 'payAmount';
// 预览器降级用：预览器不支持跨 Ability 的 startAbilityForResult，
// 用页内路由 + AppStorage 标记代替结果回传。
export const KEY_PAY_RESULT: string = 'payPreviewResult';
export const DISH_PRICE: number = 18;

// ---------- V8.0 新增状态键 ----------
export const KEY_CART_ITEMS: string = 'cartItems';
export const KEY_CART_TOTAL: string = 'cartTotal';
export const KEY_FAVORITES: string = 'favoriteIds';
// 最近一次从服务端/rawfile 成功加载的菜单，供购物车“凑单推荐”复用（不写死菜品数组）。
export const KEY_MENU_CACHE: string = 'menuCache';
// 离线订单标记：Cart 页写入，Delivery 页读取
export const KEY_LAST_ORDER_ID: string = 'lastOrderId';
export const KEY_LAST_ORDER_OFFLINE: string = 'lastOrderOffline';
export const KEY_LAST_ORDER_ITEMS: string = 'lastOrderItemsJson';
export const KEY_LAST_ORDER_TOTAL: string = 'lastOrderTotal';
export const KEY_LAST_ORDER_ADDRESS: string = 'lastOrderAddress';
export const KEY_LAST_ORDER_REMARK: string = 'lastOrderRemark';

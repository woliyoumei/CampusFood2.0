import {
  KEY_CART,
  KEY_CART_ITEMS,
  KEY_CART_TOTAL,
  KEY_COMMENT_COUNT,
  KEY_COUNTDOWN,
  KEY_COUNTDOWN_ACTIVE,
  KEY_FAVORITES,
  KEY_LAST_ORDER_ADDRESS,
  KEY_LAST_ORDER_ID,
  KEY_LAST_ORDER_ITEMS,
  KEY_LAST_ORDER_OFFLINE,
  KEY_LAST_ORDER_REMARK,
  KEY_LAST_ORDER_TOTAL,
  KEY_LAST_SHOP,
  KEY_LIKE_COUNT,
  KEY_MENU_CACHE,
  KEY_NIGHT,
  KEY_PAY_AMOUNT
} from './Constants';
import { Logger } from './Logger';

export class AppState {
  // 真机 App 会执行 EntryAbility.onCreate；DevEco 预览器使用 FakeUIAbility，
  // 不会执行它，因此可以用这个标志判断当前是否运行在预览器里。
  static isRealDevice: boolean = false;

  // 7.4.3 PersistentStorage：持久化开关在 EntryAbility.onWindowStageCreate 里挂载，
  // 且必须在 loadContent 之前，页面 @StorageLink 才能读到落盘的值。
  static initPersistent(): void {
    PersistentStorage.persistProp(KEY_NIGHT, false);
    PersistentStorage.persistProp(KEY_LAST_SHOP, '');
    PersistentStorage.persistProp(KEY_CART, 0);
    PersistentStorage.persistProp(KEY_COMMENT_COUNT, 0);
    Logger.info('AppState.initPersistent：persistProp 持久化开关已挂载');
  }

  // 7.4.2 AppStorage：跨页面、跨 Ability 共享的全局数据
  static init(): void {
    AppStorage.setOrCreate(KEY_LIKE_COUNT, 0);
    AppState.ensureCountdown();
    AppStorage.setOrCreate(KEY_PAY_AMOUNT, 0);
    // V8.0：购物车条目/合计/收藏/最近订单的初始值
    AppStorage.setOrCreate(KEY_CART_ITEMS, []);
    AppStorage.setOrCreate(KEY_CART_TOTAL, 0);
    AppStorage.setOrCreate(KEY_FAVORITES, []);
    AppStorage.setOrCreate(KEY_LAST_ORDER_ID, '');
    AppStorage.setOrCreate(KEY_LAST_ORDER_OFFLINE, false);
    AppStorage.setOrCreate(KEY_LAST_ORDER_ITEMS, '[]');
    AppStorage.setOrCreate(KEY_LAST_ORDER_TOTAL, 0);
    AppStorage.setOrCreate(KEY_LAST_ORDER_ADDRESS, '');
    AppStorage.setOrCreate(KEY_LAST_ORDER_REMARK, '');
    AppStorage.setOrCreate(KEY_MENU_CACHE, []);
    Logger.info('AppState.init 完成（含 V8.0 购物车与收藏状态）');
  }

  // 倒计时初值：任何页面读到 0/未初始化时都可调用，保证预览器（不执行
  // EntryAbility.onCreate）里也一定有 15:00 的初值。
  static ensureCountdown(): void {
    const left: number = AppStorage.get<number>(KEY_COUNTDOWN) ?? 0;
    if (left <= 0) {
      AppStorage.setOrCreate(KEY_COUNTDOWN, 15 * 60);
    }
    // 运行标志缺省为 true；只有显式切后台才置 false。
    if (AppStorage.get<boolean>(KEY_COUNTDOWN_ACTIVE) === undefined) {
      AppStorage.setOrCreate(KEY_COUNTDOWN_ACTIVE, true);
    }
  }

  // 真机前后台切换调用（7.1.2）：统一写 AppStorage 标志，页面级 timer 读取它。
  static setCountdownActive(active: boolean): void {
    AppStorage.setOrCreate(KEY_COUNTDOWN_ACTIVE, active);
    Logger.info('AppState 倒计时' + (active ? '恢复' : '暂停'));
  }
}

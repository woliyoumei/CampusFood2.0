import { CartItem, Dish, OrderLine } from '../common/DataModels';
import { KEY_CART, KEY_CART_ITEMS, KEY_CART_TOTAL } from '../common/Constants';
import { Logger } from '../common/Logger';

/**
 * V8.0 统一购物车状态层。
 * 所有页面都只通过 AppStorage 中的 cartItems / cartCount / cartTotal 观察数据，
 * 因此菜单页、详情页、购物车页、首页角标始终是同一份事实源。
 */
export class CartService {
  static ensure(): void {
    if (AppStorage.get<CartItem[]>(KEY_CART_ITEMS) === undefined) {
      AppStorage.setOrCreate(KEY_CART_ITEMS, [] as CartItem[]);
    }
    if (AppStorage.get<number>(KEY_CART) === undefined) {
      AppStorage.setOrCreate(KEY_CART, 0);
    }
    if (AppStorage.get<number>(KEY_CART_TOTAL) === undefined) {
      AppStorage.setOrCreate(KEY_CART_TOTAL, 0);
    }
  }

  /** 每次冷启动时清空购物车，避免 V7 持久化的 cartCount 与 V8 条目列表不一致。 */
  static resetOnLaunch(): void {
    AppStorage.setOrCreate(KEY_CART_ITEMS, [] as CartItem[]);
    AppStorage.setOrCreate(KEY_CART, 0);
    AppStorage.setOrCreate(KEY_CART_TOTAL, 0);
  }

  static items(): CartItem[] {
    return AppStorage.get<CartItem[]>(KEY_CART_ITEMS) ?? [] as CartItem[];
  }

  static count(): number {
    return AppStorage.get<number>(KEY_CART) ?? 0;
  }

  static total(): number {
    return AppStorage.get<number>(KEY_CART_TOTAL) ?? 0;
  }

  /**
   * 默认规格与详情页选规格共用同一个入口。
   * spec 文本同时充当条目 key 的一部分，保证“微辣/大份/加卤蛋”与默认条目不会互相覆盖。
   */
  static add(dish: Dish, spice: string = '微辣', portion: string = '标准份',
    addon: string = '不加料'): void {
    if (dish.soldOut || dish.stock <= 0) {
      Logger.warn('CartService.add：' + dish.name + ' 已售罄，忽略加购');
      return;
    }
    const spec: string = CartService.specLabel(spice, portion, addon);
    const key: string = dish.id + '|' + spec;
    const unitPrice: number = CartService.priceWithSpec(dish.price, portion, addon);
    const list: CartItem[] = CartService.cloneItems(CartService.items());
    let merged: boolean = false;
    for (let i: number = 0; i < list.length; i++) {
      if (list[i].key === key) {
        const old: CartItem = list[i];
        list[i] = new CartItem(key, old.dishId, old.name, old.image, unitPrice, old.quantity + 1, spec);
        merged = true;
        break;
      }
    }
    if (!merged) {
      list.push(new CartItem(key, dish.id, dish.name, dish.image, unitPrice, 1, spec));
    }
    CartService.commit(list);
    Logger.info('CartService.add：' + dish.name + ' ×1，当前角标=' + CartService.count());
  }

  static changeQuantity(key: string, delta: number): void {
    const list: CartItem[] = CartService.cloneItems(CartService.items());
    for (let i: number = 0; i < list.length; i++) {
      if (list[i].key === key) {
        const old: CartItem = list[i];
        const next: number = old.quantity + delta;
        if (next <= 0) {
          list.splice(i, 1);
        } else {
          list[i] = new CartItem(old.key, old.dishId, old.name, old.image,
            old.unitPrice, next, old.spec);
        }
        break;
      }
    }
    CartService.commit(list);
  }

  static remove(key: string): void {
    const list: CartItem[] = CartService.cloneItems(CartService.items());
    for (let i: number = 0; i < list.length; i++) {
      if (list[i].key === key) {
        list.splice(i, 1);
        break;
      }
    }
    CartService.commit(list);
  }

  static clear(): void {
    CartService.commit([] as CartItem[]);
    Logger.info('CartService.clear：购物车已清空');
  }

  static toOrderLines(): OrderLine[] {
    const lines: OrderLine[] = [];
    const list: CartItem[] = CartService.items();
    for (let i: number = 0; i < list.length; i++) {
      lines.push(new OrderLine(list[i].dishId, list[i].name, list[i].unitPrice,
        list[i].quantity, list[i].spec));
    }
    return lines;
  }

  static specLabel(spice: string, portion: string, addon: string): string {
    return spice + ' / ' + portion + ' / ' + addon;
  }

  /** 规格加价规则集中在这里，sheet 展示与购物车结算永远一致。 */
  static priceWithSpec(basePrice: number, portion: string, addon: string): number {
    let extra: number = 0;
    if (portion === '大份') {
      extra += 2;
    }
    if (addon === '加卤蛋') {
      extra += 2;
    } else if (addon === '加腐竹') {
      extra += 3;
    }
    return basePrice + extra;
  }

  private static cloneItems(items: CartItem[]): CartItem[] {
    const copy: CartItem[] = [];
    for (let i: number = 0; i < items.length; i++) {
      const it: CartItem = items[i];
      copy.push(new CartItem(it.key, it.dishId, it.name, it.image, it.unitPrice, it.quantity, it.spec));
    }
    return copy;
  }

  private static commit(list: CartItem[]): void {
    let count: number = 0;
    let total: number = 0;
    for (let i: number = 0; i < list.length; i++) {
      count += list[i].quantity;
      total += list[i].unitPrice * list[i].quantity;
    }
    AppStorage.setOrCreate(KEY_CART_ITEMS, list);
    AppStorage.setOrCreate(KEY_CART, count);
    AppStorage.setOrCreate(KEY_CART_TOTAL, total);
  }
}

import { promptAction, router } from '@kit.ArkUI';
import { OrderCountdown } from '../anim/OrderCountdown';
import { CartItem, Dish, OrderRequest } from '../common/DataModels';
import { DishAssets } from '../common/DishAssets';
import {
  KEY_LAST_ORDER_ADDRESS,
  KEY_LAST_ORDER_ID,
  KEY_LAST_ORDER_ITEMS,
  KEY_LAST_ORDER_OFFLINE,
  KEY_LAST_ORDER_REMARK,
  KEY_LAST_ORDER_TOTAL
} from '../common/Constants';
import { Logger } from '../common/Logger';
import { Theme } from '../common/Theme';
import { EmptyBox } from '../components/EmptyBox';
import { RcpOrderApi } from '../network/RcpOrderApi';
import { OrderSubmitResult } from '../network/NetworkTypes';
import { CartService } from '../state/CartService';

let sharedStorage: LocalStorage = LocalStorage.getShared();

/**
 * V8.0 购物车页。
 * A-09：条目通过 TransitionEffect.opacity + translate + scale 组合，
 *       并用 asymmetric 区分“从右滑入 / 向左滑出”，所有增删状态变化都包在 animateTo 里；
 * B-04：提交订单走 RcpOrderApi（rcp），根据 2xx 回执决定跳转。
 */
@Entry(sharedStorage)
@Component
struct Cart {
  @StorageLink('cartItems') items: CartItem[] = [];
  // 推荐菜来自 Menu 在线加载（或离线兜底）后缓存到 AppStorage 的数据，不写死菜品数组。
  @StorageLink('menuCache') menuCache: Dish[] = [];
  @StorageLink('cartCount') cartCount: number = 0;
  @StorageLink('cartTotal') total: number = 0;
  @StorageLink('nightMode') nightMode: boolean = false;
  @State address: string = '东校区 · 3 号宿舍楼 502';
  @State remark: string = '';
  @State submitting: boolean = false;
  @State submitMessage: string = '';
  @State submitFailed: boolean = false;
  // A-09 验收辅助：可在自定义滑入滑出与四个预设转场间切换，对比效果差异。
  @State transitionMode: string = '自定义';

  aboutToAppear(): void {
    CartService.ensure();
  }

  private rowTransition(): TransitionEffect {
    // 四个预设用于 A-09 验收对比：
    // IDENTITY 无动画；OPACITY 只淡入淡出；SLIDE 从起始边滑入、从结束边滑出；
    // SLIDE_SWITCH 自带右滑入/左滑出和缩放，默认 600ms，可被 animation 覆盖。
    if (this.transitionMode === 'IDENTITY') {
      return TransitionEffect.IDENTITY;
    }
    if (this.transitionMode === 'OPACITY') {
      return TransitionEffect.OPACITY.animation({ duration: 260, curve: Curve.EaseInOut });
    }
    if (this.transitionMode === 'SLIDE') {
      return TransitionEffect.SLIDE.animation({ duration: 280, curve: Curve.EaseOut });
    }
    if (this.transitionMode === 'SLIDE_SWITCH') {
      return TransitionEffect.SLIDE_SWITCH.animation({ duration: 360, curve: Curve.EaseInOut });
    }
    // 默认：出现：从右侧 80vp 滑入 + 透明度 0->1 + 0.92->1 放大（3 层以内）。
    const appear: TransitionEffect = TransitionEffect.opacity(0)
      .combine(TransitionEffect.translate({ x: 80, y: 0 }))
      .combine(TransitionEffect.scale({ x: 0.92, y: 0.92 }))
      .animation({ duration: 280, curve: Curve.EaseOut });
    // 消失：向左 72vp 滑出，时长比出现略短，形成“进慢出快”的不对称节奏。
    // 若不调用 asymmetric()，出现与消失会共用同一组效果（反向播放）。
    const disappear: TransitionEffect = TransitionEffect.opacity(0)
      .combine(TransitionEffect.translate({ x: -72, y: 0 }))
      .combine(TransitionEffect.scale({ x: 0.94, y: 0.94 }))
      .animation({ duration: 220, curve: Curve.EaseIn });
    return TransitionEffect.asymmetric(appear, disappear);
  }

  /** 从最近一次完整菜单中挑 3 道：未售罄且购物车里还没有的菜，用于演示新条目滑入。 */
  private recommendedDishes(): Dish[] {
    const result: Dish[] = [];
    for (let i: number = 0; i < this.menuCache.length && result.length < 3; i++) {
      const dish: Dish = this.menuCache[i];
      if (dish.soldOut || dish.stock <= 0) {
        continue;
      }
      let alreadyInCart: boolean = false;
      for (let j: number = 0; j < this.items.length; j++) {
        if (this.items[j].dishId === dish.id) {
          alreadyInCart = true;
          break;
        }
      }
      if (!alreadyInCart) {
        result.push(dish);
      }
    }
    return result;
  }

  private addRecommended(dish: Dish): void {
    if (dish.soldOut) {
      return;
    }
    // 将数据变化包在 animateTo 中，ForEach 的新条目才会真正执行 transition。
    animateTo({ duration: 280, curve: Curve.EaseOut }, () => {
      CartService.add(dish);
    });
    promptAction.showToast({
      message: dish.name + ' 已加入购物车',
      duration: 1000
    });
  }

  private increase(item: CartItem): void {
    animateTo({ duration: 180, curve: Curve.EaseOut }, () => {
      CartService.changeQuantity(item.key, 1);
    });
  }

  private decrease(item: CartItem): void {
    animateTo({ duration: 180, curve: Curve.EaseInOut }, () => {
      CartService.changeQuantity(item.key, -1);
    });
  }

  private removeItem(item: CartItem): void {
    // 删除也包在 animateTo 中，条目会按 asymmetric 的 disappear 效果向左滑出。
    animateTo({ duration: 220, curve: Curve.EaseIn }, () => {
      CartService.remove(item.key);
    });
  }

  private clearCart(): void {
    if (this.items.length === 0) {
      return;
    }
    animateTo({ duration: 240, curve: Curve.EaseInOut }, () => {
      CartService.clear();
    });
    this.submitMessage = '';
  }

  private async submitOrder(): Promise<void> {
    if (this.submitting) {
      return;
    }
    if (this.items.length === 0) {
      this.submitFailed = true;
      this.submitMessage = '购物车为空，请先选择菜品';
      return;
    }
    this.submitting = true;
    this.submitFailed = false;
    this.submitMessage = '正在提交到服务端…';

    const orderTotal: number = this.total;
    const orderCount: number = this.cartCount;
    const orderAddress: string = this.address.trim().length > 0 ? this.address.trim() : '东校区 · 3 号宿舍楼 502';
    const orderRemark: string = this.remark.trim();
    const itemsJson: string = JSON.stringify(CartService.toOrderLines());
    const request: OrderRequest = new OrderRequest(CartService.toOrderLines(), orderTotal,
      orderAddress, orderRemark);
    let result: OrderSubmitResult;
    try {
      result = await RcpOrderApi.submitOrder(request);
    } catch (err) {
      this.submitting = false;
      this.submitFailed = true;
      this.submitMessage = '订单提交出现异常，请稍后重试';
      Logger.warn('Cart 提交订单异常：' + JSON.stringify(err));
      return;
    }
    if (!result.success) {
      this.submitting = false;
      this.submitFailed = true;
      this.submitMessage = result.message;
      promptAction.showToast({
        message: result.message,
        duration: 1800
      });
      return;
    }

    // 保存订单快照供 Delivery 页展示；注意先保存再清空购物车。
    AppStorage.setOrCreate(KEY_LAST_ORDER_ID, result.orderId);
    AppStorage.setOrCreate(KEY_LAST_ORDER_OFFLINE, result.offline);
    AppStorage.setOrCreate(KEY_LAST_ORDER_ITEMS, itemsJson);
    AppStorage.setOrCreate(KEY_LAST_ORDER_TOTAL, orderTotal);
    AppStorage.setOrCreate(KEY_LAST_ORDER_ADDRESS, orderAddress);
    AppStorage.setOrCreate(KEY_LAST_ORDER_REMARK, orderRemark);
    this.submitting = false;
    CartService.clear();

    router.replaceUrl({
      url: 'pages/DeliveryPage',
      params: {
        orderId: result.orderId,
        offline: result.offline,
        total: orderTotal,
        count: orderCount
      }
    }).catch((err: Error) => {
      Logger.warn('Cart 打开订单页失败：' + err.message);
      this.submitMessage = '订单已生成，但打开订单页失败：' + err.message;
    });
  }

  build() {
    Column() {
      // ---------- 标题栏 ----------
      Row({ space: 10 }) {
        Text('‹')
          .fontSize(30)
          .fontColor(Theme.text(this.nightMode))
          .padding({ left: 4, right: 4, top: 2, bottom: 4 })
          .onClick(() => router.back())
        Column({ space: 2 }) {
          Text('购物车')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor(Theme.text(this.nightMode))
          Text('已选 ' + this.cartCount.toString() + ' 件 · 合计 ¥' + this.total.toFixed(2))
            .fontSize(11)
            .fontColor(Theme.secondary(this.nightMode))
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
        if (this.items.length > 0) {
          Text('清空')
            .fontSize(12)
            .fontColor(Theme.secondary(this.nightMode))
            .padding({ left: 10, right: 10, top: 6, bottom: 6 })
            .onClick(() => this.clearCart())
        }
      }
      .width('92%')
      .padding({ top: 16, bottom: 10 })

      if (this.items.length === 0) {
        Column() {
          EmptyBox({
            icon: '🛒',
            title: '购物车还是空的',
            message: '去菜单挑一份热乎的，加购后角标会立刻弹跳',
            actionText: '去点餐',
            night: this.nightMode,
            onAction: () => {
              router.pushUrl({ url: 'pages/Menu' }).catch((err: Error) => {
                Logger.warn('Cart 打开菜单失败：' + err.message);
              });
            }
          })
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        Scroll() {
          Column({ space: 10 }) {
            // ---------- A-09 条目列表 ----------
            ForEach(this.items, (item: CartItem) => {
              Row({ space: 10 }) {
                Image(DishAssets.image(item.image))
                  .width(66)
                  .height(66)
                  .borderRadius(12)
                  .objectFit(ImageFit.Cover)
                Column({ space: 4 }) {
                  Text(item.name)
                    .fontSize(15)
                    .fontWeight(FontWeight.Medium)
                    .fontColor(Theme.text(this.nightMode))
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                  Text(item.spec)
                    .fontSize(10)
                    .fontColor(Theme.secondary(this.nightMode))
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                  Text('¥' + (item.unitPrice * item.quantity).toFixed(2))
                    .fontSize(14)
                    .fontWeight(FontWeight.Bold)
                    .fontColor(Theme.primary())
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)

                Column({ space: 6 }) {
                  Row({ space: 4 }) {
                    Text('−')
                      .width(26)
                      .height(26)
                      .fontSize(18)
                      .textAlign(TextAlign.Center)
                      .fontColor(Theme.text(this.nightMode))
                      .backgroundColor(Theme.softCard(this.nightMode))
                      .borderRadius(13)
                      .onClick(() => this.decrease(item))
                    Text(item.quantity.toString())
                      .fontSize(13)
                      .fontWeight(FontWeight.Medium)
                      .fontColor(Theme.text(this.nightMode))
                      .width(20)
                      .textAlign(TextAlign.Center)
                    Text('+')
                      .width(26)
                      .height(26)
                      .fontSize(18)
                      .textAlign(TextAlign.Center)
                      .fontColor(Theme.onPrimary())
                      .backgroundColor(Theme.primary())
                      .borderRadius(13)
                      .onClick(() => this.increase(item))
                  }
                  Text('删除')
                    .fontSize(10)
                    .fontColor(Theme.secondary(this.nightMode))
                    .onClick(() => this.removeItem(item))
                }
                .alignItems(HorizontalAlign.End)
              }
              .width('100%')
              .padding(10)
              .backgroundColor(Theme.card(this.nightMode))
              .borderRadius(16)
              .border({ width: 1, color: Theme.divider(this.nightMode) })
              // A-09 核心：TransitionEffect 组合 + asymmetric + animation
              .transition(this.rowTransition())
            }, (item: CartItem): string => item.key)

            // ---------- A-04 支付倒计时（Could，已实现） ----------
            OrderCountdown({ night: this.nightMode })

            // ---------- 收货信息 ----------
            Column({ space: 8 }) {
              Text('收货信息')
                .fontSize(14)
                .fontWeight(FontWeight.Bold)
                .fontColor(Theme.text(this.nightMode))
                .width('100%')
              TextInput({ placeholder: '配送地址', text: this.address })
                .width('100%')
                .height(38)
                .fontSize(12)
                .backgroundColor(Theme.softCard(this.nightMode))
                .fontColor(Theme.text(this.nightMode))
                .placeholderColor(Theme.placeholder(this.nightMode))
                .borderRadius(12)
                .padding({ left: 12, right: 12 })
                .onChange((value: string) => {
                  this.address = value;
                })
              TextInput({ placeholder: '备注（例如：少辣、不要香菜）', text: this.remark })
                .width('100%')
                .height(38)
                .fontSize(12)
                .backgroundColor(Theme.softCard(this.nightMode))
                .fontColor(Theme.text(this.nightMode))
                .placeholderColor(Theme.placeholder(this.nightMode))
                .borderRadius(12)
                .padding({ left: 12, right: 12 })
                .onChange((value: string) => {
                  this.remark = value;
                })
            }
            .width('100%')
            .padding(12)
            .backgroundColor(Theme.card(this.nightMode))
            .borderRadius(16)
            .border({ width: 1, color: Theme.divider(this.nightMode) })

            // ---------- 凑单推荐：菜单缓存中未售罄、未在购物车的菜；每次点击都触发右侧滑入 ----------
            if (this.recommendedDishes().length > 0) {
              Column({ space: 8 }) {
                Row() {
                  Text('凑单推荐')
                    .fontSize(14)
                    .fontWeight(FontWeight.Bold)
                    .fontColor(Theme.text(this.nightMode))
                  Blank()
                  Text('点击加入，演示滑入动画')
                    .fontSize(10)
                    .fontColor(Theme.secondary(this.nightMode))
                }
                .width('100%')
                Row({ space: 8 }) {
                  ForEach(this.recommendedDishes(), (dish: Dish) => {
                  Column({ space: 2 }) {
                    Text(dish.name)
                      .fontSize(11)
                      .fontWeight(FontWeight.Medium)
                      .fontColor(Theme.text(this.nightMode))
                      .maxLines(1)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                    Text('+ ¥' + dish.price.toFixed(2))
                      .fontSize(11)
                      .fontColor(Theme.primary())
                  }
                  .layoutWeight(1)
                  .padding({ top: 8, bottom: 8, left: 6, right: 6 })
                  .backgroundColor(Theme.primarySoft(this.nightMode))
                  .borderRadius(12)
                  .alignItems(HorizontalAlign.Center)
                  .onClick(() => this.addRecommended(dish))
                }, (dish: Dish): string => dish.id)
              }
              .width('100%')
              Divider().color(Theme.divider(this.nightMode))
              Text('A-09 转场对照（默认使用自定义效果）')
                .fontSize(10)
                .fontColor(Theme.secondary(this.nightMode))
                .width('100%')
              Flex({ wrap: FlexWrap.Wrap }) {
                ForEach(['自定义', 'IDENTITY', 'OPACITY', 'SLIDE', 'SLIDE_SWITCH'], (mode: string) => {
                  Text(mode)
                    .fontSize(10)
                    .fontColor(this.transitionMode === mode ? Theme.onPrimary() : Theme.secondary(this.nightMode))
                    .backgroundColor(this.transitionMode === mode ? Theme.primary() : Theme.softCard(this.nightMode))
                    .borderRadius(10)
                    .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                    .margin({ right: 5, bottom: 4 })
                    .onClick(() => {
                      this.transitionMode = mode;
                    })
                }, (mode: string): string => mode)
              }
              .width('100%')
              Text('切换后点击上方推荐菜（或删除条目）观察进场/退场差异。IDENTITY 无动画；OPACITY 只淡入淡出；SLIDE 是起始边进/结束边出；SLIDE_SWITCH 自带缩放并默认 600ms。')
                .fontSize(10)
                .fontColor(Theme.secondary(this.nightMode))
                .lineHeight(15)
                .width('100%')
            }
            .width('100%')
            .padding(12)
            .backgroundColor(Theme.card(this.nightMode))
            .borderRadius(16)
            .border({ width: 1, color: Theme.divider(this.nightMode) })
            .margin({ bottom: 10 })
            }
          }
          .width('100%')
        }
        .layoutWeight(1)
        .width('92%')
        .scrollBar(BarState.Auto)
        .edgeEffect(EdgeEffect.Spring)
      }

      // ---------- 底部结算栏 ----------
      Column({ space: 8 }) {
        if (this.submitMessage.length > 0) {
          Text(this.submitMessage)
            .fontSize(11)
            .fontColor(this.submitFailed ? '#FFD9483B' : Theme.secondary(this.nightMode))
            .width('100%')
            .lineHeight(16)
        }
        Row({ space: 12 }) {
          Column({ space: 2 }) {
            Text('合计')
              .fontSize(11)
              .fontColor(Theme.secondary(this.nightMode))
            Text('¥' + this.total.toFixed(2))
              .fontSize(24)
              .fontWeight(FontWeight.Bold)
              .fontColor(Theme.primary())
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)

          Button(this.submitting ? '提交中…' : '提交订单')
            .height(46)
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .padding({ left: 26, right: 26 })
            .backgroundColor(this.items.length === 0 || this.submitting ? Theme.secondary(this.nightMode) : Theme.primary())
            .fontColor(Theme.onPrimary())
            .borderRadius(23)
            .enabled(this.items.length > 0 && !this.submitting)
            .onClick(() => this.submitOrder())
        }
        .width('100%')
      }
      .width('92%')
      .padding({ top: 8, bottom: 16 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Theme.background(this.nightMode))
  }
}

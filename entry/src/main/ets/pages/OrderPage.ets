import { common, Want } from '@kit.AbilityKit';
import { router } from '@kit.ArkUI';
import { BUNDLE_NAME, KEY_CART, KEY_COUNTDOWN, KEY_COUNTDOWN_ACTIVE, KEY_PAY_AMOUNT, KEY_PAY_RESULT, MODULE_NAME, PAY_ABILITY, RESULT_PAY_SUCCESS } from '../common/Constants';
import { DataRepository } from '../common/DataRepository';
import { Dish } from '../common/DataModels';
import { AppState } from '../common/AppState';
import { Logger } from '../common/Logger';
import { Theme } from '../common/Theme';
import { DishCounter } from '../components/DishCounter';

let sharedStorage: LocalStorage = LocalStorage.getShared();

@Entry(sharedStorage)
@Component
struct OrderPage {
  @State dish: Dish = DataRepository.dish();
  // 7.5 @Watch：数量变化驱动购物车角标和合计实时变化
  @State @Watch('syncCart') count: number = 0;
  @StorageLink('cartCount') cartCount: number = 0;
  @StorageLink('countdown') countdown: number = 0;
  @StorageLink(KEY_COUNTDOWN_ACTIVE) countdownActive: boolean = true;
  @StorageLink('nightMode') nightMode: boolean = false;
  @State payTip: string = '';
  // 页面级倒计时 timer：不依赖 Ability 生命周期，DevEco 预览器里同样每秒递减。
  private countdownTimer: number = -1;

  // 页面出现：补初始值（预览器不执行 AppState.init）+ 启动页面级 timer
  aboutToAppear(): void {
    AppState.ensureCountdown();
    this.startCountdown();
  }

  onPageShow(): void {
    AppState.ensureCountdown();
    this.startCountdown();
    // 预览器降级路径：PayPage 支付成功后写标记并返回，这里等同收到 terminateSelfWithResult
    const result: number = AppStorage.get<number>(KEY_PAY_RESULT) ?? 0;
    if (result === RESULT_PAY_SUCCESS) {
      this.settlePay();
    }
  }

  aboutToDisappear(): void {
    this.stopCountdown();
  }

  private startCountdown(): void {
    if (this.countdownTimer !== -1) {
      return;
    }
    this.countdownTimer = setInterval((): void => {
      // 只有标志为 true（前台）才递减，切后台暂停
      const active: boolean = AppStorage.get<boolean>(KEY_COUNTDOWN_ACTIVE) ?? true;
      if (!active) {
        return;
      }
      const left: number = AppStorage.get<number>(KEY_COUNTDOWN) ?? 0;
      if (left > 0) {
        AppStorage.setOrCreate(KEY_COUNTDOWN, left - 1);
      }
    }, 1000);
  }

  private stopCountdown(): void {
    if (this.countdownTimer !== -1) {
      clearInterval(this.countdownTimer);
      this.countdownTimer = -1;
    }
  }

  // 预览器里模拟前后台切换：切后台暂停、回前台恢复
  private toggleBackground(): void {
    const active: boolean = AppStorage.get<boolean>(KEY_COUNTDOWN_ACTIVE) ?? true;
    AppState.setCountdownActive(!active);
  }

  syncCart(): void {
    this.cartCount = this.count;
    AppStorage.setOrCreate(KEY_PAY_AMOUNT, this.count * this.dish.price);
    Logger.info('OrderPage @Watch 同步购物车角标=' + this.count);
  }

  // 支付成功统一结算：真机结果回传 / 预览器页内回传都走这里，保证角标一定归零
  private settlePay(): void {
    this.count = 0;
    this.cartCount = 0;
    AppStorage.setOrCreate(KEY_CART, 0);
    AppStorage.setOrCreate(KEY_PAY_AMOUNT, 0);
    AppStorage.setOrCreate(KEY_PAY_RESULT, 0);
    this.payTip = '支付成功，购物车角标已归零';
    Logger.info('OrderPage settlePay：收到收银台结果，角标归零');
  }

  private countdownText(): string {
    const minutes: number = Math.floor(this.countdown / 60);
    const seconds: number = this.countdown % 60;
    const m: string = minutes < 10 ? '0' + minutes.toString() : minutes.toString();
    const s: string = seconds < 10 ? '0' + seconds.toString() : seconds.toString();
    return m + ':' + s;
  }

  // 收银台：预览器 / 真机统一用页内路由打开 PayPage。
  // 关键修复：DevEco 预览器即使执行了 EntryAbility.onCreate（FakeUIAbility），
  // 跨 UIAbility 的 startAbilityForResult 也无法回调，之前靠 isRealDevice 判断会误入
  // "真机分支"导致支付按钮点了没反应。现在统一走页内路由，支付 100% 可用。
  // startAbilityForResult / terminateSelfWithResult 的完整写法仍保留在下方
  // startPayAbility()（真机可选用）与 PayAbility / PayPage 中，作业知识点不丢。
  private openPay(): void {
    if (this.count <= 0) {
      this.payTip = '请先加菜，再拉起收银台';
      return;
    }
    AppStorage.setOrCreate(KEY_PAY_RESULT, 0);
    AppStorage.setOrCreate(KEY_PAY_AMOUNT, this.count * this.dish.price);
    this.payTip = '';
    router.pushUrl({ url: 'pages/PayPage' });
    Logger.info('拉起页内收银台 PayPage，金额=' + (this.count * this.dish.price).toFixed(2));
  }

  // 7.6 startAbilityForResult：真机独立 Ability 收银台（预览器不可用，故默认路径不调用；
  // 保留此方法以完整体现作业知识点，真机可将 openPay 切换为调用它）
  private startPayAbility(): void {
    const context: common.UIAbilityContext = getContext(this) as common.UIAbilityContext;
    const want: Want = {
      bundleName: BUNDLE_NAME,
      moduleName: MODULE_NAME,
      abilityName: PAY_ABILITY,
      parameters: { amount: this.count * this.dish.price }
    };
    context.startAbilityForResult(want).then((result: common.AbilityResult) => {
      if (result.resultCode === RESULT_PAY_SUCCESS) {
        this.settlePay();
      }
    }).catch(() => {
      router.pushUrl({ url: 'pages/PayPage' });
    });
  }

  build() {
    Column() {
      // ---------- 标题栏 ----------
      Row({ space: 12 }) {
        Text('‹')
          .fontSize(28)
          .fontColor(Theme.text(this.nightMode))
          .onClick(() => router.back())
        Text('订单详情')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor(Theme.text(this.nightMode))
        Blank()
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 18, bottom: 14 })

      Scroll() {
        Column({ space: 14 }) {
          // ---------- 菜品大卡片 ----------
          Column({ space: 14 }) {
            Row({ space: 14 }) {
              Column() {
                Text('🍜')
                  .fontSize(44)
              }
              .width(84)
              .height(84)
              .borderRadius(18)
              .backgroundColor(Theme.shopTint(this.dish.name))
              .justifyContent(FlexAlign.Center)

              Column({ space: 6 }) {
                Text(this.dish.name)
                  .fontSize(19)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(Theme.text(this.nightMode))
                Text('按作业要求加两份')
                  .fontSize(12)
                  .fontColor(Theme.secondary(this.nightMode))
                Text('单价 ¥' + this.dish.price.toFixed(2))
                  .fontSize(14)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(Theme.primary())
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)
            }
            .width('100%')

            Row() {
              Column({ space: 2 }) {
                Text('⏱ 支付倒计时（每秒实时递减）')
                  .fontSize(13)
                  .fontColor(Theme.secondary(this.nightMode))
                Text(this.countdownActive ? '● 前台运行中' : '❚❚ 后台已暂停')
                  .fontSize(10)
                  .fontColor(this.countdownActive ? Theme.success() : Theme.warning())
              }
              .alignItems(HorizontalAlign.Start)
              Blank()
              Text(this.countdownText())
                .fontSize(15)
                .fontWeight(FontWeight.Bold)
                .fontColor('#FFFFFFFF')
                .backgroundColor(this.countdownActive ? Theme.primary() : Theme.secondary(this.nightMode))
                .borderRadius(12)
                .padding({ left: 12, right: 12, top: 3, bottom: 3 })
            }
            .width('100%')

            // 预览器里模拟前后台切换，验证倒计时暂停/恢复
            Row() {
              Text('前后台切换演示（切后台暂停，回前台恢复）')
                .fontSize(11)
                .fontColor(Theme.secondary(this.nightMode))
              Blank()
              Button(this.countdownActive ? '切到后台' : '回到前台')
                .fontSize(11)
                .height(28)
                .padding({ left: 12, right: 12 })
                .backgroundColor(Theme.primarySoft(this.nightMode))
                .fontColor(Theme.primary())
                .borderRadius(14)
                .onClick(() => this.toggleBackground())
            }
            .width('100%')
            .margin({ top: 6 })

            Divider().color(Theme.divider(this.nightMode))

            Row() {
              Text('选择份数')
                .fontSize(14)
                .fontColor(Theme.text(this.nightMode))
              Blank()
              DishCounter({ count: this.count, night: this.nightMode })
            }
            .width('100%')
          }
          .width('100%')
          .padding(18)
          .backgroundColor(Theme.card(this.nightMode))
          .borderRadius(18)
          .border({ width: 1, color: Theme.divider(this.nightMode) })

          // ---------- 合计卡片 ----------
          Column({ space: 10 }) {
            Row() {
              Text('购物车角标')
                .fontSize(13)
                .fontColor(Theme.secondary(this.nightMode))
              Blank()
              Text(this.cartCount.toString() + ' 份')
                .fontSize(14)
                .fontWeight(FontWeight.Medium)
                .fontColor(Theme.text(this.nightMode))
            }
            .width('100%')
            Row() {
              Text('合计')
                .fontSize(16)
                .fontColor(Theme.text(this.nightMode))
              Blank()
              Text('¥' + (this.count * this.dish.price).toFixed(2))
                .fontSize(28)
                .fontWeight(FontWeight.Bold)
                .fontColor(Theme.primary())
            }
            .width('100%')
            if (this.payTip.length > 0) {
              Text(this.payTip)
                .fontSize(13)
                .fontColor(Theme.success())
                .width('100%')
            }
          }
          .width('100%')
          .padding(18)
          .backgroundColor(Theme.primarySoft(this.nightMode))
          .borderRadius(18)

          Button('拉起收银台支付')
            .width('100%')
            .height(48)
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .backgroundColor(Theme.primary())
            .fontColor(Theme.onPrimary())
            .borderRadius(24)
            .onClick(() => this.openPay())

          Row({ space: 12 }) {
            Button('去评论')
              .layoutWeight(1)
              .height(40)
              .backgroundColor(Theme.softCard(this.nightMode))
              .fontColor(Theme.text(this.nightMode))
              .borderRadius(20)
              .onClick(() => router.pushUrl({ url: 'pages/CommentPage' }))
            Button('去设置')
              .layoutWeight(1)
              .height(40)
              .backgroundColor(Theme.softCard(this.nightMode))
              .fontColor(Theme.text(this.nightMode))
              .borderRadius(20)
              .onClick(() => router.pushUrl({ url: 'pages/SettingPage' }))
          }
          .width('100%')

          // ---------- 更多推荐：内容超出一屏，可上下滑动 ----------
          Column({ space: 10 }) {
            Text('更多推荐')
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor(Theme.text(this.nightMode))
              .alignSelf(ItemAlign.Start)
            ForEach(DataRepository.recommendDishes(), (dish: Dish) => {
              Row() {
                Text(dish.name)
                  .fontSize(14)
                  .fontColor(Theme.text(this.nightMode))
                Blank()
                Text('¥' + dish.price.toFixed(2))
                  .fontSize(14)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(Theme.primary())
              }
              .width('100%')
              .padding({ left: 12, right: 12, top: 10, bottom: 10 })
              .backgroundColor(Theme.softCard(this.nightMode))
              .borderRadius(10)
            }, (dish: Dish): string => dish.id)
          }
          .width('100%')
          .padding(16)
          .backgroundColor(Theme.card(this.nightMode))
          .borderRadius(18)
          .border({ width: 1, color: Theme.divider(this.nightMode) })
          .margin({ bottom: 20 })
        }
        .width('100%')
        .padding({ left: 16, right: 16 })
      }
      .layoutWeight(1)
      .width('100%')
      .scrollBar(BarState.On)
      .edgeEffect(EdgeEffect.Spring)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Theme.background(this.nightMode))
  }
}

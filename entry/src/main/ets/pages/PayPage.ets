import { common } from '@kit.AbilityKit';
import { router } from '@kit.ArkUI';
import { BUNDLE_NAME, KEY_PAY_RESULT, PAY_ABILITY, RESULT_PAY_SUCCESS } from '../common/Constants';
import { Theme } from '../common/Theme';
import { Logger } from '../common/Logger';

@Entry
@Component
struct PayPage {
  // 7.4.2 @StorageLink：与主窗口共享同一份购物车数据
  @StorageLink('payAmount') amount: number = 0;
  @StorageLink('cartCount') cartCount: number = 0;
  @StorageLink('nightMode') nightMode: boolean = false;
  @State paid: boolean = false;

  // 7.6 terminateSelfWithResult：支付成功回传结果给 OrderPage
  private pay(): void {
    // 先写结果标记并给出可见反馈：无论真机还是预览器都能看到支付成功
    AppStorage.setOrCreate(KEY_PAY_RESULT, RESULT_PAY_SUCCESS);
    this.paid = true;
    Logger.info('PayPage 支付成功，金额=' + this.amount.toFixed(2));

    const result: common.AbilityResult = {
      resultCode: RESULT_PAY_SUCCESS,
      want: {
        bundleName: BUNDLE_NAME,
        abilityName: PAY_ABILITY
      }
    };
    // 真机独立 Ability 才需要终止自身；预览器里会抛错，直接忽略即可
    try {
      const context: common.UIAbilityContext = getContext(this) as common.UIAbilityContext;
      if (context && typeof context.terminateSelfWithResult === 'function') {
        context.terminateSelfWithResult(result, (err: Error) => {
          if (err && err.message.length > 0) {
            Logger.warn('terminateSelfWithResult 回调异常：' + err.message);
          }
        });
      }
    } catch (e) {
      Logger.info('预览器模式：使用页内结果回传');
    }

    // 预览器里没有 Ability 栈，延迟返回订单页；真机由 terminateSelfWithResult 负责关闭
    setTimeout(() => {
      this.backToOrder();
    }, 900);
  }

  private backToOrder(): void {
    router.back();
  }

  private cancel(): void {
    AppStorage.setOrCreate(KEY_PAY_RESULT, 0);
    router.back();
  }

  build() {
    Column() {
      // ---------- 收银台头图 ----------
      Column({ space: 8 }) {
        Text('💳')
          .fontSize(40)
        Text('收银台')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFFFF')
        Text('独立 UIAbility 窗口')
          .fontSize(12)
          .fontColor('#FFFFFFFF')
          .opacity(0.9)
      }
      .width('100%')
      .padding({ top: 36, bottom: 28 })
      .linearGradient({
        angle: 135,
        colors: [['#FFFF8A4C', 0.0], ['#FFFF6B35', 1.0]]
      })
      .borderRadius({ topLeft: 20, topRight: 20 })

      // ---------- 金额卡片 ----------
      Column({ space: 18 }) {
        Row() {
          Text('购物车角标')
            .fontSize(15)
            .fontColor(Theme.secondary(this.nightMode))
          Blank()
          Text(this.cartCount.toString() + ' 份')
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor(Theme.text(this.nightMode))
        }
        .width('100%')

        Divider().color(Theme.divider(this.nightMode))

        Row() {
          Text('应付金额')
            .fontSize(16)
            .fontColor(Theme.text(this.nightMode))
          Blank()
          Text('¥' + this.amount.toFixed(2))
            .fontSize(30)
            .fontWeight(FontWeight.Bold)
            .fontColor(Theme.primary())
        }
        .width('100%')

        Text('二次拉起本窗口时，onNewWant 会按购物车重新计算金额。')
          .fontSize(12)
          .fontColor(Theme.secondary(this.nightMode))
          .lineHeight(18)
          .width('100%')
      }
      .width('100%')
      .padding(20)
      .backgroundColor(Theme.card(this.nightMode))
      .borderRadius(18)
      .border({ width: 1, color: Theme.divider(this.nightMode) })
      .margin({ top: -12 })

      // 真机 / 预览器都能看到的支付结果反馈
      if (this.paid) {
        Column({ space: 8 }) {
          Text('✓ 支付成功')
            .fontSize(22)
            .fontWeight(FontWeight.Bold)
            .fontColor(Theme.success())
          Text('购物车角标即将归零，返回订单页查看')
            .fontSize(12)
            .fontColor(Theme.secondary(this.nightMode))
          Button('立即返回订单页')
            .height(38)
            .fontSize(13)
            .backgroundColor(Theme.primarySoft(this.nightMode))
            .fontColor(Theme.primary())
            .borderRadius(19)
            .onClick(() => this.backToOrder())
        }
        .width('100%')
        .padding(18)
        .backgroundColor(Theme.card(this.nightMode))
        .borderRadius(18)
        .margin({ top: 24 })
      } else {
        Button('支付成功')
          .width('100%')
          .height(48)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .backgroundColor(Theme.primary())
          .fontColor(Theme.onPrimary())
          .borderRadius(24)
          .margin({ top: 28 })
          .onClick(() => this.pay())

        Button('取消支付')
          .width('100%')
          .height(42)
          .fontSize(14)
          .backgroundColor(Theme.softCard(this.nightMode))
          .fontColor(Theme.secondary(this.nightMode))
          .borderRadius(21)
          .margin({ top: 12 })
          .onClick(() => this.cancel())
      }
    }
    .width('100%')
    .height('100%')
    .padding(20)
    .backgroundColor(Theme.background(this.nightMode))
  }
}

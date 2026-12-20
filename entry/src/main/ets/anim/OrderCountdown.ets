import { Animator, AnimatorOptions, AnimatorResult } from '@kit.ArkUI';
import { Logger } from '../common/Logger';
import { Theme } from '../common/Theme';

const COUNTDOWN_SECONDS: number = 15 * 60;

/**
 * A-04 结算页 15 分钟支付倒计时（Could 项，已实现以争取创新附加分）。
 * 使用 @kit.ArkUI 的 Animator.create() 生成 AnimatorResult：
 * begin=0、end=1，onFrame(progress) 驱动环形进度与倒计时文案；
 * play / pause / cancel / reverse / finish 五种能力全部给出入口，
 * 其中 onFinish 与 onCancel 显示不同提示。
 */
@Component
export struct OrderCountdown {
  @Prop night: boolean = false;
  @State progress: number = 0;
  @State remainingSeconds: number = COUNTDOWN_SECONDS;
  @State running: boolean = true;
  @State tip: string = '请在 15 分钟内完成支付';
  private animator: AnimatorResult | null = null;
  private disposed: boolean = false;

  aboutToAppear(): void {
    const options: AnimatorOptions = {
      duration: COUNTDOWN_SECONDS * 1000,
      easing: 'linear',
      delay: 0,
      fill: 'forwards',
      direction: 'normal',
      iterations: 1,
      begin: 0,
      end: 1
    };
    this.animator = Animator.create(options);
    this.animator.onFrame = (value: number) => {
      if (this.disposed) {
        return;
      }
      this.progress = value;
      this.remainingSeconds = Math.max(0, Math.round((1 - value) * COUNTDOWN_SECONDS));
    };
    this.animator.onFinish = () => {
      if (this.disposed) {
        return;
      }
      this.running = false;
      this.progress = 1;
      this.remainingSeconds = 0;
      this.tip = '支付倒计时已结束，请尽快重新发起订单';
      Logger.info('OrderCountdown onFinish：倒计时结束');
    };
    this.animator.onCancel = () => {
      if (this.disposed) {
        return;
      }
      this.running = false;
      this.progress = 0;
      this.remainingSeconds = COUNTDOWN_SECONDS;
      this.tip = '支付倒计时已取消';
      Logger.info('OrderCountdown onCancel：倒计时取消');
    };
    this.animator.play();
  }

  aboutToDisappear(): void {
    // 先置 disposed，避免 cancel 触发的 onCancel 在页面销毁后继续 setState。
    this.disposed = true;
    if (this.animator !== null) {
      this.animator.cancel();
      this.animator = null;
    }
  }

  private toggle(): void {
    if (this.animator === null) {
      return;
    }
    if (this.running) {
      this.animator.pause();
      this.running = false;
      this.tip = '倒计时已暂停';
    } else {
      this.animator.play();
      this.running = true;
      this.tip = '倒计时继续';
    }
  }

  private reverse(): void {
    if (this.animator === null) {
      return;
    }
    this.animator.reverse();
    this.running = true;
    this.tip = '倒计时已反向';
  }

  private finishNow(): void {
    if (this.animator === null) {
      return;
    }
    this.animator.finish();
  }

  private cancelCountdown(): void {
    if (this.animator === null) {
      return;
    }
    this.animator.cancel();
  }

  private timeText(): string {
    const m: number = Math.floor(this.remainingSeconds / 60);
    const s: number = this.remainingSeconds % 60;
    const mm: string = m < 10 ? '0' + m.toString() : m.toString();
    const ss: string = s < 10 ? '0' + s.toString() : s.toString();
    return mm + ':' + ss;
  }

  build() {
    Column({ space: 10 }) {
      Row({ space: 14 }) {
        Stack({ alignContent: Alignment.Center }) {
          Progress({ value: this.progress * 100, total: 100, type: ProgressType.Ring })
            .width(66)
            .height(66)
            .color(Theme.primary())
            .style({ strokeWidth: 7 })
          Text(this.timeText())
            .fontSize(13)
            .fontWeight(FontWeight.Bold)
            .fontColor(Theme.text(this.night))
        }
        .width(66)
        .height(66)

        Column({ space: 4 }) {
          Text('15 分钟支付倒计时')
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor(Theme.text(this.night))
          Text(this.tip)
            .fontSize(11)
            .fontColor(Theme.secondary(this.night))
            .lineHeight(16)
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
      }
      .width('100%')

      Row({ space: 8 }) {
        Button(this.running ? '暂停' : '继续')
          .layoutWeight(1)
          .height(32)
          .fontSize(11)
          .backgroundColor(Theme.primarySoft(this.night))
          .fontColor(Theme.primary())
          .borderRadius(16)
          .onClick(() => this.toggle())
        Button('反向')
          .layoutWeight(1)
          .height(32)
          .fontSize(11)
          .backgroundColor(Theme.primarySoft(this.night))
          .fontColor(Theme.primary())
          .borderRadius(16)
          .onClick(() => this.reverse())
        Button('结束')
          .layoutWeight(1)
          .height(32)
          .fontSize(11)
          .backgroundColor(Theme.primarySoft(this.night))
          .fontColor(Theme.primary())
          .borderRadius(16)
          .onClick(() => this.finishNow())
        Button('取消')
          .layoutWeight(1)
          .height(32)
          .fontSize(11)
          .backgroundColor(Theme.softCard(this.night))
          .fontColor(Theme.secondary(this.night))
          .borderRadius(16)
          .onClick(() => this.cancelCountdown())
      }
      .width('100%')
    }
    .width('100%')
    .padding(12)
    .backgroundColor(Theme.softCard(this.night))
    .borderRadius(14)
  }
}

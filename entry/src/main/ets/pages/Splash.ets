import { router } from '@kit.ArkUI';
import { Logger } from '../common/Logger';
import { Theme } from '../common/Theme';

let sharedStorage: LocalStorage = LocalStorage.getShared();

/**
 * A-06 开屏广告全屏模态（Should，本项目已实现）。
 * 冷启动时先展示 3 秒运营位，bindContentCover 承载全屏模态；
 * options.modalTransition = ModalTransition.ALPHA（透明渐变，视觉上更轻），
 * showAd 与倒计时联动，倒计时归零或点击“跳过”都置为 false 后进入首页。
 */
@Entry(sharedStorage)
@Component
struct Splash {
  @State showAd: boolean = true;
  @State remaining: number = 3;
  @State nightMode: boolean = false;
  private timer: number = -1;
  private entered: boolean = false;

  aboutToAppear(): void {
    this.timer = setInterval(() => {
      if (this.remaining > 1) {
        this.remaining -= 1;
      } else {
        this.enterHome();
      }
    }, 1000);
  }

  aboutToDisappear(): void {
    this.clearTimer();
  }

  // 返回键不退出 App：当前在开屏页时直接收起广告进入首页。
  onBackPress(): boolean {
    if (this.entered) {
      return true;
    }
    this.enterHome();
    return true;
  }

  private clearTimer(): void {
    if (this.timer !== -1) {
      clearInterval(this.timer);
      this.timer = -1;
    }
  }

  private skip(): void {
    Logger.info('Splash 用户点击跳过广告');
    this.enterHome();
  }

  private enterHome(): void {
    if (this.entered) {
      return;
    }
    this.entered = true;
    this.clearTimer();
    this.showAd = false;
    // 等全屏模态收到 isShow=false 后再替换路由，避免出现“广告残影”叠在首页上。
    setTimeout(() => {
      router.replaceUrl({ url: 'pages/HomePage' }).catch((err: Error) => {
        Logger.warn('Splash 进入首页失败：' + err.message);
      });
    }, 120);
  }

  @Builder
  adBuilder() {
    Stack({ alignContent: Alignment.TopStart }) {
      Column()
        .width('100%')
        .height('100%')
        .linearGradient({
          angle: 150,
          colors: [['#FFFF8A4C', 0.0], ['#FFFF4D2E', 1.0]]
        })

      Circle()
        .width(240)
        .height(240)
        .fill('#18FFFFFF')
        .position({ x: 210, y: -80 })
      Circle()
        .width(150)
        .height(150)
        .fill('#16FFFFFF')
        .position({ x: -50, y: 210 })

      Column({ space: 14 }) {
        Row() {
          Text('觅食 · 校园外卖')
            .fontSize(13)
            .fontColor('#E6FFFFFF')
            .backgroundColor('#24FFFFFF')
            .borderRadius(12)
            .padding({ left: 12, right: 12, top: 5, bottom: 5 })
          Blank()
          Text('跳过 ' + this.remaining.toString() + 's')
            .fontSize(13)
            .fontWeight(FontWeight.Medium)
            .fontColor('#FFFFFFFF')
            .backgroundColor('#33000000')
            .borderRadius(18)
            .padding({ left: 14, right: 14, top: 8, bottom: 8 })
            .onClick(() => this.skip())
        }
        .width('100%')
        .padding({ left: 20, right: 20, top: 28 })

        Column({ space: 10 }) {
          Text('开饭啦')
            .fontSize(42)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFFFF')
          Text('校园食堂活动周 · 人气烩面第二份半价')
            .fontSize(17)
            .fontColor('#F2FFFFFF')
          Text('在线菜单全新上线，售罄与补货一眼就知道')
            .fontSize(13)
            .fontColor('#D9FFFFFF')
            .margin({ top: 2 })
        }
        .alignItems(HorizontalAlign.Start)
        .width('100%')
        .padding({ left: 26, right: 26 })
        .margin({ top: 28 })

        Image($r('app.media.dish_ramen'))
          .width('86%')
          .height(240)
          .objectFit(ImageFit.Cover)
          .borderRadius(28)
          .shadow({ radius: 30, color: '#33000000', offsetX: 0, offsetY: 14 })
          .margin({ top: 18 })

        Blank()

        Row({ space: 10 }) {
          Text('3 秒后自动进入')
            .fontSize(12)
            .fontColor('#D9FFFFFF')
          Blank()
          Text('立即进入 ›')
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor('#FFFF6B35')
            .backgroundColor('#FFFFFFFF')
            .borderRadius(20)
            .padding({ left: 20, right: 20, top: 10, bottom: 10 })
            .onClick(() => this.skip())
        }
        .width('92%')
        .padding({ bottom: 34 })
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Start)
    }
    .width('100%')
    .height('100%')
  }

  build() {
    // 底层是品牌占位，真正的全屏广告由 bindContentCover 覆盖其上。
    Column({ space: 10 }) {
      Text('🍜')
        .fontSize(54)
      Text('觅食')
        .fontSize(28)
        .fontWeight(FontWeight.Bold)
        .fontColor(Theme.text(this.nightMode))
      Text('第 8 章 V8.0 · 动画与数据在线化')
        .fontSize(13)
        .fontColor(Theme.secondary(this.nightMode))
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .backgroundColor(Theme.background(this.nightMode))
    .bindContentCover(this.showAd, this.adBuilder(), {
      modalTransition: ModalTransition.ALPHA
    })
  }
}

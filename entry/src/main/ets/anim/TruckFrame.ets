import { Logger } from '../common/Logger';
import { Theme } from '../common/Theme';

// 8 帧素材放在 resources/base/media 下，每一帧单独设置 110ms（规范 80~150ms）。
// 因为 images 中每帧都有 duration，外层 ImageAnimator.duration() 会被系统忽略；
// 这里仍保留 duration(110) 仅用于直观表达目标帧时长，实际以每帧 duration 为准。
const TRUCK_FRAMES: ImageFrameInfo[] = [
  { src: $r('app.media.truck_1'), duration: 110 },
  { src: $r('app.media.truck_2'), duration: 110 },
  { src: $r('app.media.truck_3'), duration: 110 },
  { src: $r('app.media.truck_4'), duration: 110 },
  { src: $r('app.media.truck_5'), duration: 110 },
  { src: $r('app.media.truck_6'), duration: 110 },
  { src: $r('app.media.truck_7'), duration: 110 },
  { src: $r('app.media.truck_8'), duration: 110 }
];

/**
 * A-03 配送进度逐帧动画。
 * images 使用 8 帧小货车（装货—出发—行驶循环）；
 * state 从 Initial 切到 Running，按钮在 Running / Paused 间切换；
 * fillMode 取 Forwards（停止后保留最后一帧，不闪回空白）；
 * iterations 取 -1（配送进行中持续循环，订单页离开即停止）。
 */
@Component
export struct TruckFrame {
  @Prop night: boolean = false;
  @State status: AnimationStatus = AnimationStatus.Initial;

  private startIfInitial(): void {
    // 首次挂载后显式从 Initial 切到 Running，确保状态切换可见。
    if (this.status === AnimationStatus.Initial) {
      this.status = AnimationStatus.Running;
    }
  }

  private pauseOrResume(): void {
    if (this.status === AnimationStatus.Running) {
      this.status = AnimationStatus.Paused;
      Logger.info('TruckFrame 暂停在当前帧');
    } else {
      this.status = AnimationStatus.Running;
      Logger.info('TruckFrame 从暂停帧继续播放');
    }
  }

  build() {
    Column({ space: 10 }) {
      Row() {
        Column({ space: 2 }) {
          Text('🛵 骑手配送中')
            .fontSize(15)
            .fontWeight(FontWeight.Bold)
            .fontColor(Theme.text(this.night))
          Text('装货 → 出发 → 送达')
            .fontSize(11)
            .fontColor(Theme.secondary(this.night))
        }
        .alignItems(HorizontalAlign.Start)
        Blank()
        Button(this.status === AnimationStatus.Running ? '暂停' : '继续')
          .height(30)
          .fontSize(12)
          .padding({ left: 14, right: 14 })
          .backgroundColor(Theme.primarySoft(this.night))
          .fontColor(Theme.primary())
          .borderRadius(15)
          .onClick(() => this.pauseOrResume())
      }
      .width('100%')

      ImageAnimator()
        .images(TRUCK_FRAMES)
        .state(this.status)
        // 每帧已设置 duration，外层 duration 不再生效；保留此调用便于对照 API。
        .duration(110)
        .fillMode(FillMode.Forwards)
        .iterations(-1)
        .reverse(false)
        .width('100%')
        .height(128)
        .onAppear(() => {
          this.startIfInitial();
        })
        .onStart(() => {
          Logger.info('TruckFrame onStart');
        })
        .onPause(() => {
          Logger.info('TruckFrame onPause');
        })
        .onFinish(() => {
          Logger.info('TruckFrame onFinish');
        })
    }
    .width('100%')
    .padding(14)
    .backgroundColor(Theme.card(this.night))
    .borderRadius(16)
    .border({ width: 1, color: Theme.divider(this.night) })
  }
}

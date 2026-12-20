import { Logger } from '../common/Logger';

/** A-01 的动画时长：去程 180ms + 回程 190ms，总时长 370ms（规范 150~400ms）。 */
const BADGE_GROW_MS: number = 180;
const BADGE_RETURN_DELAY_MS: number = 170;
const BADGE_RETURN_MS: number = 190;

/**
 * A-01 购物车角标弹跳。
 * 重点：缩放状态 scale 的赋值必须写在 animateTo 第一个参数之后的闭包里；
 * 若把 this.scale = 1.28 移到闭包外，属性会直接跳变，不会产生补间动画。
 * 这里只对“角标数字气泡”做缩放，购物车图标保持稳定。
 */
@Component
export struct CartBounceBadge {
  @Prop @Watch('onCountChanged') count: number = 0;
  @Prop night: boolean = false;
  @Prop label: string = '购物车';
  onTap: () => void = () => {};
  @State badgeScale: number = 1;
  private returnTimer: number = -1;

  onCountChanged(): void {
    this.playBounce();
  }

  aboutToDisappear(): void {
    if (this.returnTimer !== -1) {
      clearTimeout(this.returnTimer);
      this.returnTimer = -1;
    }
  }

  private playBounce(): void {
    if (this.returnTimer !== -1) {
      clearTimeout(this.returnTimer);
      this.returnTimer = -1;
    }
    // 去程：闭包内把 scale 从 1 改成 1.32，AnimateParam 作为第一个参数传入。
    animateTo({
      duration: BADGE_GROW_MS,
      curve: Curve.EaseOut,
      playMode: PlayMode.Normal
    }, () => {
      this.badgeScale = 1.32;
    });
    // 回程：短延迟后用第二段 animateTo 落回 1，形成“放大—回弹”的弹性观感。
    this.returnTimer = setTimeout(() => {
      animateTo({
        duration: BADGE_RETURN_MS,
        curve: Curve.EaseInOut,
        playMode: PlayMode.Normal
      }, () => {
        this.badgeScale = 1;
      });
      this.returnTimer = -1;
      Logger.info('CartBounceBadge 角标回弹完成 count=' + this.count.toString());
    }, BADGE_RETURN_DELAY_MS);
  }

  build() {
    Column({ space: 2 }) {
      Stack({ alignContent: Alignment.TopEnd }) {
        Text('🛒')
          .fontSize(23)
          .padding({ right: 6 })
        if (this.count > 0) {
          Text(this.count > 99 ? '99+' : this.count.toString())
            .fontSize(10)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFFFF')
            .backgroundColor('#FFFF4D2E')
            .borderRadius(9)
            .padding({ left: 5, right: 5, top: 1, bottom: 1 })
            .offset({ x: 10, y: -6 })
            // 只缩放角标，不带动整张卡片
            .scale({ x: this.badgeScale, y: this.badgeScale })
        }
      }
      .width(36)
      .height(30)
      Text(this.label)
        .fontSize(10)
        .fontColor(this.night ? '#FFD7DBE6' : '#FF5A6273')
    }
    .alignItems(HorizontalAlign.Center)
    .onClick(() => this.onTap())
  }
}

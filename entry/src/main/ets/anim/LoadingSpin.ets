/**
 * A-02 加载态转圈。
 * 使用组件的 animation 属性直接挂 AnimateParam：
 * - iterations: -1 表示无限循环，请求结束后由父页面移除本组件，动画自然停止；
 * - curve: Curve.Linear 保证匀速；
 * - delay 默认 0。
 * 状态字段 angle 在 onAppear 中由 0 改为 360，animation 属性捕获这次变化并无限轮动。
 */
@Component
export struct LoadingSpin {
  @Prop label: string = '正在加载…';
  @Prop imageSize: number = 52;
  @Prop textColor: string = '#FF8A90A2';
  @State angle: number = 0;

  build() {
    Column({ space: 12 }) {
      Image($r('app.media.loading_ring'))
        .width(this.imageSize)
        .height(this.imageSize)
        .objectFit(ImageFit.Contain)
        .rotate({ angle: this.angle })
        .animation({
          duration: 900,
          curve: Curve.Linear,
          delay: 0,
          iterations: -1,
          playMode: PlayMode.Normal
        })
        .onAppear(() => {
          this.angle = 360;
        })
      Text(this.label)
        .fontSize(13)
        .fontColor(this.textColor)
    }
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }
}

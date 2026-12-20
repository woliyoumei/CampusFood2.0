import { Theme } from '../common/Theme';

/** V8.0 B-09 空数据态/错误态复用组件。 */
@Component
export struct EmptyBox {
  @Prop icon: string = '🍽️';
  @Prop title: string = '这里还没有内容';
  @Prop message: string = '';
  @Prop actionText: string = '';
  @Prop night: boolean = false;
  onAction: () => void = () => {};

  build() {
    Column({ space: 10 }) {
      Text(this.icon)
        .fontSize(48)
        .margin({ bottom: 2 })
      Text(this.title)
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor(Theme.text(this.night))
      if (this.message.length > 0) {
        Text(this.message)
          .fontSize(12)
          .fontColor(Theme.secondary(this.night))
          .lineHeight(18)
          .textAlign(TextAlign.Center)
          .padding({ left: 28, right: 28 })
      }
      if (this.actionText.length > 0) {
        Button(this.actionText)
          .height(36)
          .fontSize(13)
          .padding({ left: 22, right: 22 })
          .backgroundColor(Theme.primary())
          .fontColor(Theme.onPrimary())
          .borderRadius(18)
          .margin({ top: 6 })
          .onClick(() => this.onAction())
      }
    }
    .width('100%')
    .padding({ top: 36, bottom: 36 })
    .alignItems(HorizontalAlign.Center)
    .justifyContent(FlexAlign.Center)
  }
}

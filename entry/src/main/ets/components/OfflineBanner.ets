import { Theme } from '../common/Theme';

/**
 * V8.0 B-07 断网降级提示。
 * 普通流式布局，不悬浮、不覆盖底部“提交订单”按钮；由 Menu 页控制关闭与重试。
 */
@Component
export struct OfflineBanner {
  @Prop night: boolean = false;
  @Prop message: string = '网络不佳，当前展示离线菜单';
  onClose: () => void = () => {};
  onRetry: () => void = () => {};

  build() {
    Row({ space: 8 }) {
      Text('📶')
        .fontSize(14)
      Text(this.message)
        .fontSize(12)
        .fontColor(this.night ? '#FFFFD8B8' : '#FF9A4A12')
        .lineHeight(17)
        .layoutWeight(1)
      Text('重试')
        .fontSize(12)
        .fontWeight(FontWeight.Medium)
        .fontColor(Theme.primary())
        .padding({ left: 8, right: 8, top: 4, bottom: 4 })
        .onClick(() => this.onRetry())
      Text('✕')
        .fontSize(14)
        .fontColor(this.night ? '#FFFFD8B8' : '#FF9A4A12')
        .padding({ left: 6, right: 2, top: 4, bottom: 4 })
        .onClick(() => this.onClose())
    }
    .width('100%')
    .padding({ left: 12, right: 8, top: 8, bottom: 8 })
    .backgroundColor(this.night ? '#FF3A2A20' : '#FFFFF0E9')
    .borderRadius(12)
  }
}

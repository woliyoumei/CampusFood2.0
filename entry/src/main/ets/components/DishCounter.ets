import { Theme } from '../common/Theme';

// 7.3.2 @Link：计数器与订单页数量双向同步
@Component
export struct DishCounter {
  @Link count: number;
  @Prop night: boolean = false;

  build() {
    Row({ space: 16 }) {
      Button('−')
        .width(40)
        .height(40)
        .fontSize(24)
        .backgroundColor(Theme.softCard(this.night))
        .fontColor(Theme.text(this.night))
        .borderRadius(20)
        .onClick(() => {
          if (this.count > 0) {
            this.count -= 1;
          }
        })
      Text(this.count.toString())
        .fontSize(24)
        .fontWeight(FontWeight.Bold)
        .fontColor(Theme.text(this.night))
        .width(40)
        .textAlign(TextAlign.Center)
      Button('＋')
        .width(40)
        .height(40)
        .fontSize(22)
        .backgroundColor(Theme.primary())
        .fontColor(Theme.onPrimary())
        .borderRadius(20)
        .onClick(() => {
          this.count += 1;
        })
    }
    .alignItems(VerticalAlign.Center)
  }
}

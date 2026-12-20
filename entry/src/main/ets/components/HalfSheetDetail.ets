import { Dish } from '../common/DataModels';
import { Theme } from '../common/Theme';
import { CartService } from '../state/CartService';

/**
 * A-05 半屏选规格面板（bindSheet 的内容）。
 * 辣度/份量/加料三个状态通过 @Link 与父页面保持双向同步；
 * 父页面在 onConfirm 中读取同一份状态并回填购物车，页面栈不变。
 */
@Component
export struct HalfSheetDetail {
  @Prop dish: Dish = new Dish('', '', 0);
  @Prop night: boolean = false;
  @Link spice: string;
  @Link portion: string;
  @Link addon: string;
  onConfirm: () => void = () => {};

  private chipBackground(selected: boolean): string {
    return selected ? Theme.primary() : Theme.softCard(this.night);
  }

  private chipTextColor(selected: boolean): string {
    return selected ? Theme.onPrimary() : Theme.text(this.night);
  }

  private totalPrice(): number {
    return CartService.priceWithSpec(this.dish.price, this.portion, this.addon);
  }

  build() {
    Column({ space: 14 }) {
      Scroll() {
        Column({ space: 16 }) {
          Row({ space: 12 }) {
            Column({ space: 4 }) {
              Text(this.dish.name)
                .fontSize(17)
                .fontWeight(FontWeight.Bold)
                .fontColor(Theme.text(this.night))
              Text('基础价 ¥' + this.dish.price.toFixed(2) + ' · 规格加价实时计算')
                .fontSize(11)
                .fontColor(Theme.secondary(this.night))
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)
          }
          .width('100%')

          Column({ space: 8 }) {
            Text('辣度')
              .fontSize(13)
              .fontWeight(FontWeight.Medium)
              .fontColor(Theme.text(this.night))
              .width('100%')
            Row({ space: 8 }) {
              ForEach(['不辣', '微辣', '中辣'], (item: string) => {
                Text(item)
                  .fontSize(12)
                  .fontColor(this.chipTextColor(this.spice === item))
                  .backgroundColor(this.chipBackground(this.spice === item))
                  .borderRadius(14)
                  .padding({ left: 14, right: 14, top: 7, bottom: 7 })
                  .onClick(() => {
                    this.spice = item;
                  })
              }, (item: string): string => item)
            }
            .width('100%')
          }
          .width('100%')

          Column({ space: 8 }) {
            Text('份量')
              .fontSize(13)
              .fontWeight(FontWeight.Medium)
              .fontColor(Theme.text(this.night))
              .width('100%')
            Row({ space: 8 }) {
              ForEach(['标准份', '大份'], (item: string) => {
                Text(item === '大份' ? '大份 +¥2' : item)
                  .fontSize(12)
                  .fontColor(this.chipTextColor(this.portion === item))
                  .backgroundColor(this.chipBackground(this.portion === item))
                  .borderRadius(14)
                  .padding({ left: 14, right: 14, top: 7, bottom: 7 })
                  .onClick(() => {
                    this.portion = item;
                  })
              }, (item: string): string => item)
            }
            .width('100%')
          }
          .width('100%')

          Column({ space: 8 }) {
            Text('加料')
              .fontSize(13)
              .fontWeight(FontWeight.Medium)
              .fontColor(Theme.text(this.night))
              .width('100%')
            Row({ space: 8 }) {
              ForEach(['不加料', '加卤蛋', '加腐竹'], (item: string) => {
                Text(item === '加卤蛋' ? '加卤蛋 +¥2' : (item === '加腐竹' ? '加腐竹 +¥3' : item))
                  .fontSize(12)
                  .fontColor(this.chipTextColor(this.addon === item))
                  .backgroundColor(this.chipBackground(this.addon === item))
                  .borderRadius(14)
                  .padding({ left: 12, right: 12, top: 7, bottom: 7 })
                  .onClick(() => {
                    this.addon = item;
                  })
              }, (item: string): string => item)
            }
            .width('100%')
          }
          .width('100%')

          Row() {
            Text('当前规格：' + this.spice + ' / ' + this.portion + ' / ' + this.addon)
              .fontSize(11)
              .fontColor(Theme.secondary(this.night))
              .layoutWeight(1)
          }
          .width('100%')
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
      }
      .layoutWeight(1)
      .width('100%')
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.Spring)

      Row({ space: 12 }) {
        Column({ space: 2 }) {
          Text('规格合计')
            .fontSize(11)
            .fontColor(Theme.secondary(this.night))
          Text('¥' + this.totalPrice().toFixed(2))
            .fontSize(23)
            .fontWeight(FontWeight.Bold)
            .fontColor(Theme.primary())
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        Button(this.dish.soldOut ? '已售罄' : '加入购物车')
          .height(44)
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .padding({ left: 24, right: 24 })
          .backgroundColor(this.dish.soldOut ? Theme.secondary(this.night) : Theme.primary())
          .fontColor(Theme.onPrimary())
          .borderRadius(22)
          .enabled(!this.dish.soldOut)
          .onClick(() => {
            if (!this.dish.soldOut) {
              this.onConfirm();
            }
          })
      }
      .width('100%')
    }
    .width('100%')
    .height('100%')
    .padding({ left: 18, right: 18, top: 8, bottom: 16 })
    .backgroundColor(Theme.card(this.night))
  }
}

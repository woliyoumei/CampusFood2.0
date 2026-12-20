import { router } from '@kit.ArkUI';
import { Shop } from '../common/DataModels';
import { KEY_LAST_SHOP } from '../common/Constants';
import { Theme } from '../common/Theme';

// 7.3.6 @Track：Shop 的 name/rating/visited 精准刷新，卡片不会被无关字段拖累
@Component
export struct ShopCard {
  @ObjectLink shop: Shop;
  @Prop night: boolean = false;

  build() {
    // 严格按 7.3.6：卡片只消费 name / rating 两个 @Track 字段，
    // tag、visited 等其它字段变化不会触发本卡片重绘。
    Row({ space: 14 }) {
      Column() {
        Text(Theme.shopIcon(this.shop.name))
          .fontSize(30)
      }
      .width(56)
      .height(56)
      .borderRadius(16)
      .backgroundColor(Theme.shopTint(this.shop.name))
      .justifyContent(FlexAlign.Center)

      Column({ space: 6 }) {
        Text(this.shop.name)
          .fontSize(17)
          .fontWeight(FontWeight.Medium)
          .fontColor(Theme.text(this.night))
        Text('★ ' + this.shop.rating.toFixed(1))
          .fontSize(13)
          .fontWeight(FontWeight.Medium)
          .fontColor(Theme.warning())
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      Button('进店')
        .fontSize(13)
        .fontWeight(FontWeight.Medium)
        .height(34)
        .padding({ left: 16, right: 16 })
        .backgroundColor(Theme.primary())
        .fontColor(Theme.onPrimary())
        .borderRadius(17)
        .onClick(() => {
          this.shop.visited = true;
          AppStorage.setOrCreate(KEY_LAST_SHOP, this.shop.id);
          // V8.0：进店后先看在线菜单，菜单页再用共享元素进入菜品详情。
          router.pushUrl({
            url: 'pages/Menu',
            params: { shopId: this.shop.id, shopName: this.shop.name }
          });
        })
    }
    .width('100%')
    .padding(14)
    .backgroundColor(Theme.card(this.night))
    .borderRadius(16)
    .border({ width: 1, color: Theme.divider(this.night) })
    .shadow({ radius: 10, color: '#12000000', offsetX: 0, offsetY: 3 })
    .margin({ bottom: 12 })
  }
}

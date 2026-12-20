import { router } from '@kit.ArkUI';
import { DataRepository } from '../common/DataRepository';
import { Shop } from '../common/DataModels';
import { KEY_LAST_SHOP } from '../common/Constants';
import { Theme } from '../common/Theme';
import { StarRating } from '../components/StarRating';

let sharedStorage: LocalStorage = LocalStorage.getShared();

@Entry(sharedStorage)
@Component
struct SearchPage {
  // 7.4.1 @LocalStorageProp：只读同步首页关键词
  @LocalStorageProp('searchKeyword') keyword: string = '';
  @StorageLink('nightMode') nightMode: boolean = false;
  @StorageLink('lastShopId') lastShopId: string = '';
  @State results: Shop[] = [];

  aboutToAppear(): void {
    this.refresh();
  }

  onPageShow(): void {
    this.refresh();
  }

  private refresh(): void {
    const all: Shop[] = DataRepository.shops();
    if (this.keyword.length === 0) {
      this.results = all;
      return;
    }
    const matched: Shop[] = [];
    for (let i: number = 0; i < all.length; i++) {
      if (all[i].name.indexOf(this.keyword) >= 0 || all[i].tag.indexOf(this.keyword) >= 0) {
        matched.push(all[i]);
      }
    }
    this.results = matched;
  }

  build() {
    Column() {
      // ---------- 标题栏 ----------
      Row({ space: 12 }) {
        Text('‹')
          .fontSize(28)
          .fontColor(Theme.text(this.nightMode))
          .onClick(() => router.back())
        Column({ space: 2 }) {
          Text('搜索结果')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor(Theme.text(this.nightMode))
          Text('关键词：' + this.keyword)
            .fontSize(12)
            .fontColor(Theme.secondary(this.nightMode))
        }
        .alignItems(HorizontalAlign.Start)
        Blank()
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 18, bottom: 14 })

      // ---------- 结果计数 ----------
      Row() {
        Text('共找到 ' + this.results.length + ' 家')
          .fontSize(13)
          .fontColor(Theme.primary())
          .backgroundColor(Theme.primarySoft(this.nightMode))
          .borderRadius(14)
          .padding({ left: 12, right: 12, top: 4, bottom: 4 })
      }
      .width('100%')
      .padding({ left: 16, bottom: 10 })

      Scroll() {
        Column() {
          ForEach(this.results, (shop: Shop) => {
            Column({ space: 12 }) {
              Row({ space: 12 }) {
                Column() {
                  Text(Theme.shopIcon(shop.name))
                    .fontSize(26)
                }
                .width(48)
                .height(48)
                .borderRadius(12)
                .backgroundColor(Theme.shopTint(shop.name))
                .justifyContent(FlexAlign.Center)

                Column({ space: 4 }) {
                  Text(shop.name)
                    .fontSize(16)
                    .fontWeight(FontWeight.Medium)
                    .fontColor(Theme.text(this.nightMode))
                  StarRating({ rating: shop.rating, night: this.nightMode })
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)
              }
              .width('100%')

              if (shop.id === this.lastShopId) {
                Text('🕐 继续查看')
                  .fontSize(12)
                  .fontColor(Theme.success())
                  .alignSelf(ItemAlign.Start)
              }

              Row() {
                Text(shop.tag)
                  .fontSize(11)
                  .fontColor(Theme.primary())
                  .backgroundColor(Theme.primarySoft(this.nightMode))
                  .borderRadius(8)
                  .padding({ left: 8, right: 8, top: 2, bottom: 2 })
                Blank()
                Button('进详情 ›')
                  .fontSize(12)
                  .height(30)
                  .padding({ left: 14, right: 14 })
                  .backgroundColor(Theme.primary())
                  .fontColor(Theme.onPrimary())
                  .borderRadius(15)
                  .onClick(() => {
                    AppStorage.setOrCreate(KEY_LAST_SHOP, shop.id);
                    // V8.0：搜索结果进店后进入在线菜单，而不是 V7 的固定菜品订单页。
                    router.pushUrl({
                      url: 'pages/Menu',
                      params: { shopId: shop.id, shopName: shop.name }
                    });
                  })
              }
              .width('100%')
            }
            .width('100%')
            .padding(14)
            .backgroundColor(Theme.card(this.nightMode))
            .borderRadius(16)
            .border({ width: 1, color: Theme.divider(this.nightMode) })
            .margin({ bottom: 12 })
          }, (shop: Shop): string => shop.id)
        }
        .width('100%')
        .padding({ left: 16, right: 16 })
      }
      .layoutWeight(1)
      .width('100%')
      .scrollBar(BarState.On)
      .edgeEffect(EdgeEffect.Spring)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Theme.background(this.nightMode))
  }
}

import { router } from '@kit.ArkUI';
import { DataRepository } from '../common/DataRepository';
import { Shop } from '../common/DataModels';
import { Logger } from '../common/Logger';
import { Theme } from '../common/Theme';
import { ShopCard } from '../components/ShopCard';

let sharedStorage: LocalStorage = LocalStorage.getShared();

@Entry(sharedStorage)
@Component
struct HomePage {
  // 7.4.1 LocalStorage：首页可写，搜索页只读；7.5 @Watch 关键词变化自动搜索
  @LocalStorageLink('searchKeyword') @Watch('onKeywordChanged') keyword: string = '';
  @StorageLink('cartCount') cartCount: number = 0;
  @StorageLink('commentCount') commentCount: number = 0;
  // 7.2 @State：点赞数，值变界面变
  @State likeCount: number = 0;
  @StorageLink('nightMode') nightMode: boolean = false;
  @StorageLink('lastShopId') @Watch('onLastShopChanged') lastShopId: string = '';
  @State shops: Shop[] = DataRepository.shops();

  // 7.5 @Watch：关键词含“烩面”时自动跳搜索页
  onKeywordChanged(): void {
    if (this.keyword.indexOf('烩面') >= 0) {
      router.pushUrl({ url: 'pages/SearchPage' });
    }
    Logger.info('HomePage @Watch 自动搜索关键词=' + this.keyword);
  }

  // 7.5 @Watch：上次浏览店铺变化自动落库（AppStorage 已接 PersistentStorage）
  onLastShopChanged(): void {
    Logger.info('HomePage @Watch 自动落库继续查看 lastShopId=' + this.lastShopId);
  }

  private lastShopName(): string {
    for (let i: number = 0; i < this.shops.length; i++) {
      if (this.shops[i].id === this.lastShopId) {
        return this.shops[i].name;
      }
    }
    return '暂无';
  }

  build() {
    Column() {
      // ---------- 顶部渐变头图 ----------
      Stack({ alignContent: Alignment.TopStart }) {
        Column()
          .width('100%')
          .height(168)
          .linearGradient({
            angle: 135,
            colors: [['#FFFF9A5C', 0.0], ['#FFFF6B35', 1.0]]
          })
        Circle()
          .width(150)
          .height(150)
          .fill('#22FFFFFF')
          .position({ x: 235, y: -55 })
        Circle()
          .width(96)
          .height(96)
          .fill('#18FFFFFF')
          .position({ x: 158, y: 92 })
        Row({ space: 8 }) {
          Column({ space: 6 }) {
            Row({ space: 6 }) {
              Text('🍜')
                .fontSize(22)
              Text('觅食')
                .fontSize(24)
                .fontWeight(FontWeight.Bold)
                .fontColor('#FFFFFFFF')
            }
            Text('V8.0 · 动画与数据在线化')
              .fontSize(11)
              .fontColor('#FFFFFFFF')
              .opacity(0.9)
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)

          Column({ space: 5 }) {
            Row({ space: 10 }) {
              Column({ space: 2 }) {
                Text(this.cartCount.toString())
                  .fontSize(16)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#FFFFFFFF')
                Text('购物车 ›')
                  .fontSize(10)
                  .fontColor('#FFFFFFFF')
                  .opacity(0.9)
              }
              // V8.0：首页头图上的购物车角标可直接进入新的购物车页，与 @StorageLink 同步。
              .onClick(() => {
                router.pushUrl({ url: 'pages/Cart' }).catch((err: Error) => {
                  Logger.warn('HomePage 打开购物车失败：' + err.message);
                });
              })
              Column({ space: 2 }) {
                Text(this.commentCount.toString())
                  .fontSize(16)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#FFFFFFFF')
                Text('评论')
                  .fontSize(10)
                  .fontColor('#FFFFFFFF')
                  .opacity(0.9)
              }
            }
            // 7.2 @State：点一下就变，值变界面变
            Text('👍 赞 ' + this.likeCount.toString() + ' · 点一下')
              .fontSize(11)
              .fontColor('#FFFFFFFF')
              .backgroundColor('#33FFFFFF')
              .borderRadius(12)
              .padding({ left: 8, right: 8, top: 3, bottom: 3 })
              .onClick(() => {
                this.likeCount += 1;
                Logger.info('HomePage @State 点赞数=' + this.likeCount);
              })
          }
          .alignItems(HorizontalAlign.End)
        }
        .width('100%')
        .padding({ left: 20, right: 20, top: 26 })
      }
      .width('100%')
      .height(168)

      // ---------- 搜索卡片（上移压住头图） ----------
      Column() {
        TextInput({ placeholder: '输入“烩面”自动搜索', text: this.keyword })
          .width('100%')
          .height(44)
          // TextInput 默认为 Normal 类型支持中文；预览器输入法打不出中文时，点下方热词即可
          .backgroundColor(Theme.softCard(this.nightMode))
          .fontColor(Theme.text(this.nightMode))
          .placeholderColor(Theme.placeholder(this.nightMode))
          .borderRadius(22)
          .padding({ left: 18, right: 18 })
          .onChange((value: string) => {
            // 只改关键词，跳转交给 @Watch('onKeywordChanged') 自动完成
            this.keyword = value;
          })
        // 中文热词：预览器输入法打不出中文时，点一下即可填入并自动搜索
        Row({ space: 8 }) {
          Text('热词：')
            .fontSize(11)
            .fontColor(Theme.secondary(this.nightMode))
          ForEach(['烩面', '奶茶', '烧烤'], (word: string) => {
            Text(word)
              .fontSize(11)
              .fontColor(Theme.primary())
              .backgroundColor(Theme.primarySoft(this.nightMode))
              .borderRadius(10)
              .padding({ left: 9, right: 9, top: 3, bottom: 3 })
              .onClick(() => {
                this.keyword = word;
              })
          }, (word: string): string => word)
        }
        .width('100%')
        .margin({ top: 8 })
      }
      .width('92%')
      .padding(10)
      .backgroundColor(Theme.card(this.nightMode))
      .borderRadius(26)
      .shadow({ radius: 12, color: '#1AFF6B35', offsetX: 0, offsetY: 4 })
      .margin({ top: -26 })

      // ---------- 继续查看 ----------
      Row({ space: 8 }) {
        Text('🕐')
          .fontSize(14)
        Text('继续查看：')
          .fontSize(13)
          .fontColor(Theme.secondary(this.nightMode))
        Text(this.lastShopName())
          .fontSize(13)
          .fontWeight(FontWeight.Medium)
          .fontColor(Theme.primary())
      }
      .width('92%')
      .padding({ left: 14, right: 14, top: 10, bottom: 10 })
      .backgroundColor(Theme.primarySoft(this.nightMode))
      .borderRadius(12)
      .margin({ top: 16 })

      // ---------- 附近店铺 ----------
      Row() {
        Text('附近好店')
          .fontSize(17)
          .fontWeight(FontWeight.Bold)
          .fontColor(Theme.text(this.nightMode))
        Blank()
        Text('共 ' + this.shops.length + ' 家')
          .fontSize(12)
          .fontColor(Theme.secondary(this.nightMode))
      }
      .width('92%')
      .margin({ top: 18, bottom: 10 })

      Text('↓ 下滑查看全部 ' + this.shops.length + ' 家好店')
        .fontSize(11)
        .fontColor(Theme.primary())
        .width('92%')
        .margin({ top: 2, bottom: 6 })

      Scroll() {
        Column() {
          ForEach(this.shops, (shop: Shop) => {
            ShopCard({ shop: shop, night: this.nightMode })
          }, (shop: Shop): string => shop.id)

          // 章节知识点小结：让列表稳定超出一屏，预览器可明显上下滑动
          Column({ space: 8 }) {
            Text('本章知识点小结')
              .fontSize(15)
              .fontWeight(FontWeight.Bold)
              .fontColor(Theme.text(this.nightMode))
            Text('· @State 点赞数：值变界面变')
              .fontSize(12).fontColor(Theme.secondary(this.nightMode)).width('100%')
            Text('· @LocalStorageLink 关键词：与搜索页共享')
              .fontSize(12).fontColor(Theme.secondary(this.nightMode)).width('100%')
            Text('· @Watch 关键词含“烩面”自动搜索')
              .fontSize(12).fontColor(Theme.secondary(this.nightMode)).width('100%')
            Text('· ShopCard + @Track：高频字段精准刷新')
              .fontSize(12).fontColor(Theme.secondary(this.nightMode)).width('100%')
          }
          .width('100%')
          .padding(16)
          .backgroundColor(Theme.softCard(this.nightMode))
          .borderRadius(16)
          .margin({ top: 4, bottom: 8 })
          Text('—— 已经到底啦 ——')
            .fontSize(11)
            .fontColor(Theme.secondary(this.nightMode))
            .margin({ bottom: 16 })
        }
        .width('100%')
      }
      .layoutWeight(1)
      .width('92%')
      .scrollBar(BarState.On)
      .edgeEffect(EdgeEffect.Spring)

      // ---------- 底部导航 ----------
      Row() {
        Column({ space: 2 }) {
          Text('🔍').fontSize(18)
          Text('搜索').fontSize(11).fontColor(Theme.primary())
        }
        .layoutWeight(1)
        .onClick(() => router.pushUrl({ url: 'pages/SearchPage' }))

        Column({ space: 2 }) {
          Text('🧾').fontSize(18).opacity(0.55)
          Text('订单').fontSize(11).fontColor(Theme.secondary(this.nightMode))
        }
        .layoutWeight(1)
        .onClick(() => router.pushUrl({ url: 'pages/OrderPage' }))

        Column({ space: 2 }) {
          Text('💬').fontSize(18).opacity(0.55)
          Text('评论').fontSize(11).fontColor(Theme.secondary(this.nightMode))
        }
        .layoutWeight(1)
        .onClick(() => router.pushUrl({ url: 'pages/CommentPage' }))

        Column({ space: 2 }) {
          Text('⚙️').fontSize(18).opacity(0.55)
          Text('设置').fontSize(11).fontColor(Theme.secondary(this.nightMode))
        }
        .layoutWeight(1)
        .onClick(() => router.pushUrl({ url: 'pages/SettingPage' }))
      }
      .width('100%')
      .padding({ top: 10, bottom: 14 })
      .backgroundColor(Theme.card(this.nightMode))
      .border({ width: { top: 1 }, color: Theme.divider(this.nightMode) })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Theme.background(this.nightMode))
  }
}

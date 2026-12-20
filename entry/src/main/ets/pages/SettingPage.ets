import { router } from '@kit.ArkUI';
import { Theme } from '../common/Theme';
import { KEY_LAST_SHOP, KEY_NIGHT } from '../common/Constants';
import { Logger } from '../common/Logger';
import { DataRepository } from '../common/DataRepository';
import { BASE_URL } from '../network/ApiConfig';

let sharedStorage: LocalStorage = LocalStorage.getShared();

@Entry(sharedStorage)
@Component
struct SettingPage {
  // 7.4.3 AppStorage + PersistentStorage：夜间模式重启不丢
  @StorageLink('nightMode') nightMode: boolean = false;
  @StorageLink('lastShopId') lastShopId: string = '';

  private lastShopName(): string {
    const shops = DataRepository.shops();
    for (let i: number = 0; i < shops.length; i++) {
      if (shops[i].id === this.lastShopId) {
        return shops[i].name;
      }
    }
    return '暂无';
  }

  build() {
    Column() {
      // ---------- 标题栏 ----------
      Row({ space: 12 }) {
        Text('‹')
          .fontSize(28)
          .fontColor(Theme.text(this.nightMode))
          .onClick(() => router.back())
        Text('设置')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor(Theme.text(this.nightMode))
        Blank()
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 18, bottom: 14 })

      Scroll() {
        Column({ space: 16 }) {
          // ---------- 外观分组 ----------
          Text('外观')
            .fontSize(13)
            .fontColor(Theme.secondary(this.nightMode))
            .alignSelf(ItemAlign.Start)
            .margin({ left: 4 })

          Column({ space: 14 }) {
            Row({ space: 12 }) {
              Text('🌙')
                .fontSize(20)
              Column({ space: 3 }) {
                Text('夜间模式')
                  .fontSize(15)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(Theme.text(this.nightMode))
                Text('已持久化，彻底杀掉 App 后仍保留')
                  .fontSize(11)
                  .fontColor(Theme.secondary(this.nightMode))
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)
              Toggle({ type: ToggleType.Switch, isOn: this.nightMode })
                .selectedColor(Theme.primary())
                .onChange((isOn: boolean) => {
                  this.nightMode = isOn;
                  AppStorage.setOrCreate(KEY_NIGHT, isOn);
                  Logger.info('SettingPage 夜间模式=' + isOn);
                })
            }
            .width('100%')
          }
          .width('100%')
          .padding(16)
          .backgroundColor(Theme.card(this.nightMode))
          .borderRadius(16)
          .border({ width: 1, color: Theme.divider(this.nightMode) })

          // ---------- 数据分组 ----------
          Text('数据')
            .fontSize(13)
            .fontColor(Theme.secondary(this.nightMode))
            .alignSelf(ItemAlign.Start)
            .margin({ left: 4 })

          Column({ space: 14 }) {
            Row({ space: 12 }) {
              Text('🕐')
                .fontSize(20)
              Text('继续查看')
                .fontSize(15)
                .fontWeight(FontWeight.Medium)
                .fontColor(Theme.text(this.nightMode))
              Blank()
              Text(this.lastShopName())
                .fontSize(13)
                .fontColor(Theme.primary())
            }
            .width('100%')

            Divider().color(Theme.divider(this.nightMode))

            Text('提示：V7 已验收能力继续保持——彻底杀掉整个 App 再重新打开，夜间模式和“继续查看”都还在。')
              .fontSize(12)
              .fontColor(Theme.secondary(this.nightMode))
              .lineHeight(18)
              .width('100%')
          }
          .width('100%')
          .padding(16)
          .backgroundColor(Theme.card(this.nightMode))
          .borderRadius(16)
          .border({ width: 1, color: Theme.divider(this.nightMode) })

          // ---------- V8.0 在线点餐入口 ----------
          Text('V8.0 在线点餐')
            .fontSize(13)
            .fontColor(Theme.secondary(this.nightMode))
            .alignSelf(ItemAlign.Start)
            .margin({ left: 4 })

          Column({ space: 12 }) {
            Row({ space: 12 }) {
              Text('🍜')
                .fontSize(20)
              Column({ space: 2 }) {
                Text('在线菜单')
                  .fontSize(15)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(Theme.text(this.nightMode))
                Text('http 加载 · 断网自动兜底')
                  .fontSize(11)
                  .fontColor(Theme.secondary(this.nightMode))
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)
              Button('进入')
                .height(30)
                .fontSize(12)
                .padding({ left: 14, right: 14 })
                .backgroundColor(Theme.primarySoft(this.nightMode))
                .fontColor(Theme.primary())
                .borderRadius(15)
                .onClick(() => {
                  router.pushUrl({ url: 'pages/Menu' }).catch((err: Error) => {
                    Logger.warn('SettingPage 打开菜单失败：' + err.message);
                  });
                })
            }
            .width('100%')

            Divider().color(Theme.divider(this.nightMode))

            Row({ space: 12 }) {
              Text('🛒')
                .fontSize(20)
              Column({ space: 2 }) {
                Text('购物车')
                  .fontSize(15)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(Theme.text(this.nightMode))
                Text('滑入滑出 · rcp 提交订单')
                  .fontSize(11)
                  .fontColor(Theme.secondary(this.nightMode))
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)
              Button('查看')
                .height(30)
                .fontSize(12)
                .padding({ left: 14, right: 14 })
                .backgroundColor(Theme.primarySoft(this.nightMode))
                .fontColor(Theme.primary())
                .borderRadius(15)
                .onClick(() => {
                  router.pushUrl({ url: 'pages/Cart' }).catch((err: Error) => {
                    Logger.warn('SettingPage 打开购物车失败：' + err.message);
                  });
                })
            }
            .width('100%')

            Divider().color(Theme.divider(this.nightMode))

            Row({ space: 12 }) {
              Text('🧾')
                .fontSize(20)
              Column({ space: 2 }) {
                Text('V7 收银台回归')
                  .fontSize(15)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(Theme.text(this.nightMode))
                Text('startAbilityForResult / onNewWant 金额刷新')
                  .fontSize(11)
                  .fontColor(Theme.secondary(this.nightMode))
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)
              Button('打开')
                .height(30)
                .fontSize(12)
                .padding({ left: 14, right: 14 })
                .backgroundColor(Theme.primarySoft(this.nightMode))
                .fontColor(Theme.primary())
                .borderRadius(15)
                .onClick(() => {
                  router.pushUrl({ url: 'pages/OrderPage' }).catch((err: Error) => {
                    Logger.warn('SettingPage 打开 V7 订单页失败：' + err.message);
                  });
                })
            }
            .width('100%')
          }
          .width('100%')
          .padding(16)
          .backgroundColor(Theme.card(this.nightMode))
          .borderRadius(16)
          .border({ width: 1, color: Theme.divider(this.nightMode) })

          // ---------- 版本与联网信息 ----------
          Text('版本与联网')
            .fontSize(13)
            .fontColor(Theme.secondary(this.nightMode))
            .alignSelf(ItemAlign.Start)
            .margin({ left: 4 })

          Column({ space: 8 }) {
            Row() {
              Text('应用版本')
                .fontSize(13)
                .fontColor(Theme.secondary(this.nightMode))
              Blank()
              Text('觅食 V8.0 · 0.8.0')
                .fontSize(13)
                .fontColor(Theme.text(this.nightMode))
            }
            .width('100%')
            Text('服务地址（唯一配置处：network/ApiConfig.ets）')
              .fontSize(11)
              .fontColor(Theme.secondary(this.nightMode))
              .width('100%')
            Text(BASE_URL)
              .fontSize(12)
              .fontColor(Theme.primary())
              .width('100%')
              .copyOption(CopyOptions.LocalDevice)
          }
          .width('100%')
          .padding(16)
          .backgroundColor(Theme.card(this.nightMode))
          .borderRadius(16)
          .border({ width: 1, color: Theme.divider(this.nightMode) })
          .margin({ bottom: 10 })
        }
        .width('100%')
      }
      .layoutWeight(1)
      .width('92%')
      .scrollBar(BarState.On)
      .edgeEffect(EdgeEffect.Spring)

      Button('返回首页')
        .width('92%')
        .height(46)
        .fontSize(15)
        .fontWeight(FontWeight.Medium)
        .backgroundColor(Theme.primary())
        .fontColor(Theme.onPrimary())
        .borderRadius(23)
        .margin({ bottom: 20 })
        .onClick(() => {
          AppStorage.setOrCreate(KEY_LAST_SHOP, this.lastShopId);
          router.pushUrl({ url: 'pages/HomePage' });
        })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Theme.background(this.nightMode))
  }
}

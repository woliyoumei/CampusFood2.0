import { router } from '@kit.ArkUI';
import { TruckFrame } from '../anim/TruckFrame';
import {
  KEY_LAST_ORDER_ADDRESS,
  KEY_LAST_ORDER_ID,
  KEY_LAST_ORDER_ITEMS,
  KEY_LAST_ORDER_OFFLINE,
  KEY_LAST_ORDER_REMARK,
  KEY_LAST_ORDER_TOTAL
} from '../common/Constants';
import { OrderLine } from '../common/DataModels';
import { Logger } from '../common/Logger';
import { Theme } from '../common/Theme';

let sharedStorage: LocalStorage = LocalStorage.getShared();

interface DeliveryRouteParams {
  orderId?: string;
  offline?: boolean;
  total?: number;
  count?: number;
}

/**
 * V8.0 订单提交成功页（A-03 配送逐帧动画）。
 * 订单由 Cart 页用 rcp 提交，2xx 才替换路由进入本页；
 * 服务端返回的订单号、离线标记、总价在这里展示，随后播放 8 帧配送小货车。
 */
@Entry(sharedStorage)
@Component
struct DeliveryPage {
  @State orderId: string = '';
  @State offline: boolean = false;
  @State total: number = 0;
  @State count: number = 0;
  @State lines: OrderLine[] = [];
  @State address: string = '';
  @State remark: string = '';
  @StorageLink('nightMode') nightMode: boolean = false;

  aboutToAppear(): void {
    const params: DeliveryRouteParams = router.getParams() as DeliveryRouteParams;
    if (params !== undefined && params !== null) {
      if (params.orderId !== undefined) {
        this.orderId = params.orderId;
      }
      if (params.offline !== undefined) {
        this.offline = params.offline;
      }
      if (params.total !== undefined) {
        this.total = params.total;
      }
      if (params.count !== undefined) {
        this.count = params.count;
      }
    }
    if (this.orderId.length === 0) {
      this.orderId = AppStorage.get<string>(KEY_LAST_ORDER_ID) ?? '';
    }
    this.offline = this.offline || (AppStorage.get<boolean>(KEY_LAST_ORDER_OFFLINE) ?? false);
    if (this.total <= 0) {
      this.total = AppStorage.get<number>(KEY_LAST_ORDER_TOTAL) ?? 0;
    }
    this.address = AppStorage.get<string>(KEY_LAST_ORDER_ADDRESS) ?? '';
    this.remark = AppStorage.get<string>(KEY_LAST_ORDER_REMARK) ?? '';
    const rawItems: string = AppStorage.get<string>(KEY_LAST_ORDER_ITEMS) ?? '[]';
    try {
      this.lines = JSON.parse(rawItems) as OrderLine[];
    } catch (err) {
      Logger.warn('DeliveryPage 解析订单条目失败：' + JSON.stringify(err));
      this.lines = [];
    }
    if (this.count <= 0) {
      let count: number = 0;
      for (let i: number = 0; i < this.lines.length; i++) {
        count += this.lines[i].quantity;
      }
      this.count = count;
    }
  }

  private lineTotal(line: OrderLine): number {
    return line.unitPrice * line.quantity;
  }

  build() {
    Column() {
      // ---------- 标题栏 ----------
      Row({ space: 10 }) {
        Text('🏠')
          .fontSize(20)
          .padding({ left: 4, right: 4, top: 4, bottom: 4 })
          .onClick(() => {
            router.replaceUrl({ url: 'pages/HomePage' }).catch((err: Error) => {
              Logger.warn('DeliveryPage 返回首页失败：' + err.message);
            });
          })
        Column({ space: 2 }) {
          Text('订单已提交')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor(Theme.text(this.nightMode))
          Text(this.offline ? '离线订单 · 主流程已走通' : 'rcp 已收到服务端回执')
            .fontSize(11)
            .fontColor(this.offline ? Theme.warning() : Theme.success())
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
        Text('订单详情')
          .fontSize(12)
          .fontColor(Theme.secondary(this.nightMode))
      }
      .width('92%')
      .padding({ top: 16, bottom: 10 })

      Scroll() {
        Column({ space: 12 }) {
          if (this.offline) {
            Text('网络不可用，已生成离线订单并保存在本机；恢复网络后可在真实服务中重新提交。')
              .fontSize(12)
              .fontColor(this.nightMode ? '#FFFFD8B8' : '#FF9A4A12')
              .lineHeight(18)
              .width('100%')
              .padding(12)
              .backgroundColor(this.nightMode ? '#FF3A2A20' : '#FFFFF0E9')
              .borderRadius(12)
          }

          // ---------- 配送帧动画 ----------
          TruckFrame({ night: this.nightMode })

          // ---------- 订单回执 ----------
          Column({ space: 8 }) {
            Row() {
              Text('订单号')
                .fontSize(12)
                .fontColor(Theme.secondary(this.nightMode))
              Blank()
              Text(this.orderId.length > 0 ? this.orderId : '未生成')
                .fontSize(12)
                .fontWeight(FontWeight.Medium)
                .fontColor(Theme.text(this.nightMode))
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
            }
            .width('100%')
            Row() {
              Text('提交结果')
                .fontSize(12)
                .fontColor(Theme.secondary(this.nightMode))
              Blank()
              Text(this.offline ? '本地离线回执' : 'HTTP 2xx · 服务端已留痕')
                .fontSize(12)
                .fontColor(this.offline ? Theme.warning() : Theme.success())
            }
            .width('100%')
            Row() {
              Text('件数')
                .fontSize(12)
                .fontColor(Theme.secondary(this.nightMode))
              Blank()
              Text(this.count.toString() + ' 件')
                .fontSize(12)
                .fontColor(Theme.text(this.nightMode))
            }
            .width('100%')
            Row() {
              Text('应付金额')
                .fontSize(12)
                .fontColor(Theme.secondary(this.nightMode))
              Blank()
              Text('¥' + this.total.toFixed(2))
                .fontSize(20)
                .fontWeight(FontWeight.Bold)
                .fontColor(Theme.primary())
            }
            .width('100%')
          }
          .width('100%')
          .padding(14)
          .backgroundColor(Theme.card(this.nightMode))
          .borderRadius(16)
          .border({ width: 1, color: Theme.divider(this.nightMode) })

          // ---------- 订单条目 ----------
          Column({ space: 8 }) {
            Text('订单内容')
              .fontSize(14)
              .fontWeight(FontWeight.Bold)
              .fontColor(Theme.text(this.nightMode))
              .width('100%')
            if (this.lines.length === 0) {
              Text('订单条目已提交，详情从服务端订单记录中查看')
                .fontSize(12)
                .fontColor(Theme.secondary(this.nightMode))
                .width('100%')
            } else {
              ForEach(this.lines, (line: OrderLine) => {
                Row({ space: 8 }) {
                  Column({ space: 2 }) {
                    Text(line.name)
                      .fontSize(13)
                      .fontColor(Theme.text(this.nightMode))
                    Text(line.spec)
                      .fontSize(10)
                      .fontColor(Theme.secondary(this.nightMode))
                  }
                  .alignItems(HorizontalAlign.Start)
                  .layoutWeight(1)
                  Text('×' + line.quantity.toString())
                    .fontSize(12)
                    .fontColor(Theme.secondary(this.nightMode))
                  Text('¥' + this.lineTotal(line).toFixed(2))
                    .fontSize(13)
                    .fontWeight(FontWeight.Medium)
                    .fontColor(Theme.text(this.nightMode))
                }
                .width('100%')
              }, (line: OrderLine): string => line.dishId + '|' + line.spec)
            }
          }
          .width('100%')
          .padding(14)
          .backgroundColor(Theme.card(this.nightMode))
          .borderRadius(16)
          .border({ width: 1, color: Theme.divider(this.nightMode) })

          // ---------- 配送信息 ----------
          Column({ space: 6 }) {
            Text('配送信息')
              .fontSize(14)
              .fontWeight(FontWeight.Bold)
              .fontColor(Theme.text(this.nightMode))
              .width('100%')
            Text('地址：' + (this.address.length > 0 ? this.address : '东校区 · 3 号宿舍楼 502'))
              .fontSize(12)
              .fontColor(Theme.secondary(this.nightMode))
              .width('100%')
            if (this.remark.length > 0) {
              Text('备注：' + this.remark)
                .fontSize(12)
                .fontColor(Theme.secondary(this.nightMode))
                .width('100%')
            }
          }
          .width('100%')
          .padding(14)
          .backgroundColor(Theme.card(this.nightMode))
          .borderRadius(16)
          .border({ width: 1, color: Theme.divider(this.nightMode) })

          Row({ space: 10 }) {
            Button('继续点餐')
              .layoutWeight(1)
              .height(42)
              .fontSize(14)
              .backgroundColor(Theme.primarySoft(this.nightMode))
              .fontColor(Theme.primary())
              .borderRadius(21)
              .onClick(() => {
                router.replaceUrl({ url: 'pages/Menu' }).catch((err: Error) => {
                  Logger.warn('DeliveryPage 打开菜单失败：' + err.message);
                });
              })
            Button('返回首页')
              .layoutWeight(1)
              .height(42)
              .fontSize(14)
              .backgroundColor(Theme.primary())
              .fontColor(Theme.onPrimary())
              .borderRadius(21)
              .onClick(() => {
                router.replaceUrl({ url: 'pages/HomePage' }).catch((err: Error) => {
                  Logger.warn('DeliveryPage 打开首页失败：' + err.message);
                });
              })
          }
          .width('100%')
          .margin({ bottom: 20 })
        }
        .width('92%')
      }
      .layoutWeight(1)
      .width('100%')
      .scrollBar(BarState.Auto)
      .edgeEffect(EdgeEffect.Spring)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Theme.background(this.nightMode))
  }
}

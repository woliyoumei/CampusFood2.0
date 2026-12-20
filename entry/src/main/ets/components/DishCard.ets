import { Dish } from '../common/DataModels';
import { DishAssets } from '../common/DishAssets';
import { Theme } from '../common/Theme';
import { Logger } from '../common/Logger';
import { dishSharedId, dishSharedOptions } from '../anim/DishTransition';

// 使用本地结构类型，避免直接引用 API 18 才有的具名 PopupStateChangeParam；
// PopupOptions.onStateChange 从 API 10 起就回调 { isVisible: boolean }。
interface PopupVisibleEvent {
  isVisible: boolean;
}

/**
 * V8.0 菜单菜品卡片。
 * 承载：A-01 加购按钮回弹、A-07 bindContextMenu/bindMenu、A-08 bindPopup、A-10 sharedTransition。
 */
@Component
export struct DishCard {
  @Prop dish: Dish = new Dish('', '', 0);
  @Prop night: boolean = false;
  @Prop favorite: boolean = false;
  // V1 装饰器不允许修饰函数类型；V8 中父子组件回调使用普通成员变量传递。
  onAdd: () => void = () => {};
  onSpec: () => void = () => {};
  onOpenDetail: () => void = () => {};
  onFavorite: () => void = () => {};
  onFindSimilar: () => void = () => {};
  onReport: () => void = () => {};
  @State addScale: number = 1;
  @State showRestock: boolean = false;
  @State showNewTip: boolean = false;
  private returnTimer: number = -1;

  aboutToDisappear(): void {
    if (this.returnTimer !== -1) {
      clearTimeout(this.returnTimer);
      this.returnTimer = -1;
    }
  }

  // A-01：按钮按下缩小、松开回弹。缩放赋值同样写在 animateTo 的闭包内。
  private playAddPress(): void {
    if (this.returnTimer !== -1) {
      clearTimeout(this.returnTimer);
      this.returnTimer = -1;
    }
    animateTo({
      duration: 160,
      curve: Curve.EaseOut,
      playMode: PlayMode.Normal
    }, () => {
      this.addScale = 0.9;
    });
    this.returnTimer = setTimeout(() => {
      animateTo({
        duration: 190,
        curve: Curve.EaseInOut,
        playMode: PlayMode.Normal
      }, () => {
        this.addScale = 1;
      });
      this.returnTimer = -1;
    }, 150);
    this.onAdd();
  }

  private favoriteText(): string {
    return this.favorite ? '取消收藏' : '收藏';
  }

  @Builder
  contextMenuBuilder() {
    Menu() {
      MenuItem({ content: this.favoriteText() })
        .onClick(() => {
          this.onFavorite();
        })
      MenuItem({ content: '找相似' })
        .onClick(() => {
          this.onFindSimilar();
        })
      MenuItem({ content: '举报' })
        .onClick(() => {
          this.onReport();
        })
    }
  }

  @Builder
  moreMenuBuilder() {
    Menu() {
      MenuItem({ content: this.favoriteText() })
        .onClick(() => {
          this.onFavorite();
        })
      MenuItem({ content: '找相似' })
        .onClick(() => {
          this.onFindSimilar();
        })
      MenuItem({ content: '举报' })
        .onClick(() => {
          this.onReport();
        })
    }
  }

  build() {
    Column({ space: 10 }) {
      Row({ space: 12 }) {
        // A-10：列表端共享元素，id 规则与 Detail 页面完全一致，必须都是 dish_img_ + dish.id。
        Image(DishAssets.image(this.dish.image))
          .width(108)
          .height(100)
          .borderRadius(14)
          .objectFit(ImageFit.Cover)
          .sharedTransition(dishSharedId(this.dish.id), dishSharedOptions())
          .onClick(() => this.onOpenDetail())

        Column({ space: 6 }) {
          Row({ space: 6 }) {
            Text(this.dish.name)
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor(Theme.text(this.night))
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .layoutWeight(1)
              .onClick(() => this.onOpenDetail())
            // A-07 收藏写入 AppStorage 后，卡片上给出即时可见的收藏标记。
            if (this.favorite) {
              Text('♥')
                .fontSize(12)
                .fontColor(Theme.primary())
                .padding({ left: 2, right: 2 })
            }
            Text('···')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor(Theme.secondary(this.night))
              .padding({ left: 4, right: 4, top: 2, bottom: 2 })
              .bindMenu(this.moreMenuBuilder(), {
                placement: Placement.Bottom,
                arrowOffset: 18,
                enableArrow: true
              })
          }
          .width('100%')

          Row({ space: 6 }) {
            Text('★ ' + this.dish.rating.toFixed(1))
              .fontSize(12)
              .fontColor(Theme.warning())
            if (this.dish.isNew) {
              Text('新品')
                .fontSize(10)
                .fontColor('#FF2B7A45')
                .backgroundColor('#FFE4F6E9')
                .borderRadius(8)
                .padding({ left: 6, right: 6, top: 2, bottom: 2 })
                .bindPopup(this.showNewTip, {
                  message: '新品上市：' + this.dish.description,
                  placement: Placement.Bottom,
                  showInSubWindow: false,
                  enableArrow: true,
                  autoCancel: true,
                  popupColor: Theme.card(this.night),
                  messageOptions: {
                    textColor: Theme.text(this.night),
                    font: { size: 12, weight: FontWeight.Medium }
                  },
                  onStateChange: (event: PopupVisibleEvent) => {
                    if (!event.isVisible) {
                      this.showNewTip = false;
                    }
                  }
                })
                .onClick(() => {
                  this.showRestock = false;
                  this.showNewTip = !this.showNewTip;
                })
            }
            if (this.dish.soldOut) {
              Text('补货中')
                .fontSize(10)
                .fontColor('#FF995C18')
                .backgroundColor('#FFFFF0DC')
                .borderRadius(8)
                .padding({ left: 6, right: 6, top: 2, bottom: 2 })
                .bindPopup(this.showRestock, {
                  message: '预计 18:30 补货，可以先看看其他菜品',
                  placement: Placement.Bottom,
                  showInSubWindow: false,
                  enableArrow: true,
                  autoCancel: true,
                  popupColor: Theme.card(this.night),
                  messageOptions: {
                    textColor: Theme.text(this.night),
                    font: { size: 12, weight: FontWeight.Medium }
                  },
                  onStateChange: (event: PopupVisibleEvent) => {
                    if (!event.isVisible) {
                      this.showRestock = false;
                    }
                  }
                })
                .onClick(() => {
                  this.showNewTip = false;
                  this.showRestock = !this.showRestock;
                })
            }
          }
          .width('100%')

          Text(this.dish.description)
            .fontSize(11)
            .fontColor(Theme.secondary(this.night))
            .lineHeight(16)
            .maxLines(2)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .width('100%')

          Row({ space: 8 }) {
            Text('¥' + this.dish.price.toFixed(2))
              .fontSize(19)
              .fontWeight(FontWeight.Bold)
              .fontColor(Theme.primary())
            if (this.dish.stock > 0) {
              Text('余 ' + this.dish.stock.toString())
                .fontSize(10)
                .fontColor(Theme.secondary(this.night))
            } else {
              Text('已售罄')
                .fontSize(10)
                .fontColor(Theme.secondary(this.night))
            }
            Blank()
            Button('选规格')
              .height(28)
              .fontSize(11)
              .padding({ left: 10, right: 10 })
              .backgroundColor(Theme.primarySoft(this.night))
              .fontColor(Theme.primary())
              .borderRadius(14)
              .enabled(!this.dish.soldOut)
              .onClick(() => this.onSpec())
            Button('加购')
              .height(28)
              .fontSize(11)
              .padding({ left: 12, right: 12 })
              .backgroundColor(this.dish.soldOut ? Theme.secondary(this.night) : Theme.primary())
              .fontColor(Theme.onPrimary())
              .borderRadius(14)
              .enabled(!this.dish.soldOut)
              .scale({ x: this.addScale, y: this.addScale })
              .onClick(() => {
                if (!this.dish.soldOut) {
                  this.playAddPress();
                }
              })
          }
          .width('100%')
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
      }
      .width('100%')

      if (this.dish.tags.length > 0) {
        Row({ space: 6 }) {
          ForEach(this.dish.tags, (tag: string) => {
            Text('# ' + tag)
              .fontSize(10)
              .fontColor(Theme.secondary(this.night))
              .backgroundColor(Theme.softCard(this.night))
              .borderRadius(8)
              .padding({ left: 7, right: 7, top: 2, bottom: 2 })
          }, (tag: string): string => tag)
        }
        .width('100%')
      }
    }
    .width('100%')
    .padding(12)
    .backgroundColor(Theme.card(this.night))
    .borderRadius(18)
    .border({ width: 1, color: Theme.divider(this.night) })
    .opacity(this.dish.soldOut ? 0.82 : 1)
    .margin({ bottom: 10 })
    .bindContextMenu(this.contextMenuBuilder(), ResponseType.LongPress, {
      placement: Placement.Bottom,
      arrowOffset: 24,
      enableArrow: true
    })
    .onAppear(() => {
      // 仅用于控制台观察：confirm 长按菜单已经挂载
      Logger.info('DishCard 菜单挂载 dish=' + this.dish.id);
    })
  }
}

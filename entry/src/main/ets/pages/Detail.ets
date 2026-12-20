import { common } from '@kit.AbilityKit';
import { promptAction, router } from '@kit.ArkUI';
import { CartBounceBadge } from '../anim/CartBounce';
import { dishSharedId, dishSharedOptions } from '../anim/DishTransition';
import { LoadingSpin } from '../anim/LoadingSpin';
import { DataRepository } from '../common/DataRepository';
import { Dish, ReviewModel } from '../common/DataModels';
import { DishAssets } from '../common/DishAssets';
import { Logger } from '../common/Logger';
import { Theme } from '../common/Theme';
import { HalfSheetDetail } from '../components/HalfSheetDetail';
import { MockData } from '../network/MockData';
import { AxiosReviewApi } from '../network/AxiosReviewApi';
import { CartService } from '../state/CartService';
import { FavoriteService } from '../state/FavoriteService';

let sharedStorage: LocalStorage = LocalStorage.getShared();

interface DetailRouteParams {
  dishId?: string;
  dish?: Dish;
}

/**
 * V8.0 菜品详情页。
 * A-10 共享元素的承接端：Image 的 id 必须与菜单卡片一致（dish_img_ + dish.id）；
 * B-05 同学评价通过 @ohos/axios 加载，失败时回落到 rawfile/reviews.json。
 */
@Entry(sharedStorage)
@Component
struct Detail {
  @State dish: Dish = DataRepository.dish();
  @State reviews: ReviewModel[] = [];
  @State reviewLoading: boolean = true;
  @State reviewError: boolean = false;
  @State reviewOffline: boolean = false;
  @State showSpec: boolean = false;
  @State spice: string = '微辣';
  @State portion: string = '标准份';
  @State addon: string = '不加料';
  @StorageLink('favoriteIds') favoriteIds: string[] = [];
  @StorageLink('cartCount') cartCount: number = 0;
  @StorageLink('nightMode') nightMode: boolean = false;
  private loadedDishId: string = '';

  aboutToAppear(): void {
    CartService.ensure();
    FavoriteService.ensure();
    this.readRouteParams();
    this.loadReviews();
  }

  private readRouteParams(): void {
    const params: DetailRouteParams = router.getParams() as DetailRouteParams;
    if (params !== undefined && params !== null) {
      if (params.dish !== undefined && params.dish !== null) {
        this.dish = params.dish;
      } else if (params.dishId !== undefined && params.dishId.length > 0) {
        this.dish = new Dish(params.dishId, '菜品详情', 0);
      }
    }
    this.loadedDishId = this.dish.id;
  }

  private async loadReviews(): Promise<void> {
    this.reviewLoading = true;
    this.reviewError = false;
    this.reviewOffline = false;
    const targetId: string = this.loadedDishId;
    try {
      const list: ReviewModel[] = await AxiosReviewApi.getReviews(targetId);
      if (targetId !== this.loadedDishId) {
        return;
      }
      this.reviews = list;
      this.reviewOffline = false;
    } catch (err) {
      Logger.warn('Detail axios 评价加载失败，切换本地评价：' + JSON.stringify(err));
      try {
        const context: common.UIAbilityContext = getContext(this) as common.UIAbilityContext;
        const list: ReviewModel[] = await MockData.loadReviews(context, targetId);
        if (targetId !== this.loadedDishId) {
          return;
        }
        this.reviews = list;
        this.reviewOffline = true;
      } catch (fallbackErr) {
        if (targetId !== this.loadedDishId) {
          return;
        }
        Logger.warn('Detail 本地评价也加载失败：' + JSON.stringify(fallbackErr));
        this.reviews = [];
        this.reviewError = true;
      }
    } finally {
      this.reviewLoading = false;
    }
  }

  private isFavorite(): boolean {
    for (let i: number = 0; i < this.favoriteIds.length; i++) {
      if (this.favoriteIds[i] === this.dish.id) {
        return true;
      }
    }
    return false;
  }

  private toggleFavorite(): void {
    const now: boolean = FavoriteService.toggle(this.dish.id);
    promptAction.showToast({
      message: now ? '已收藏' : '已取消收藏',
      duration: 1200
    });
  }

  private openSpec(): void {
    if (this.dish.soldOut) {
      return;
    }
    this.spice = '微辣';
    this.portion = '标准份';
    this.addon = '不加料';
    this.showSpec = true;
  }

  private confirmSpec(): void {
    CartService.add(this.dish, this.spice, this.portion, this.addon);
    this.showSpec = false;
    promptAction.showToast({
      message: this.dish.name + ' 已加入购物车',
      duration: 1200
    });
  }

  private addDefault(): void {
    if (this.dish.soldOut) {
      return;
    }
    CartService.add(this.dish);
    promptAction.showToast({
      message: this.dish.name + ' 已加入购物车',
      duration: 1200
    });
  }

  @Builder
  specSheetBuilder() {
    HalfSheetDetail({
      dish: this.dish,
      night: this.nightMode,
      spice: $spice,
      portion: $portion,
      addon: $addon,
      onConfirm: () => this.confirmSpec()
    })
  }

  @Builder
  reviewCard(review: ReviewModel) {
    Row({ space: 10 }) {
      Text(review.author.substring(0, 1))
        .width(34)
        .height(34)
        .fontSize(13)
        .fontWeight(FontWeight.Bold)
        .fontColor(Theme.primary())
        .textAlign(TextAlign.Center)
        .backgroundColor(Theme.primarySoft(this.nightMode))
        .borderRadius(17)
        .padding({ top: 8 })
      Column({ space: 4 }) {
        Row({ space: 8 }) {
          Text(review.author)
            .fontSize(13)
            .fontWeight(FontWeight.Medium)
            .fontColor(Theme.text(this.nightMode))
          Text('★ ' + review.rating.toString())
            .fontSize(11)
            .fontColor(Theme.warning())
          Blank()
          Text(review.time)
            .fontSize(10)
            .fontColor(Theme.secondary(this.nightMode))
        }
        .width('100%')
        Text(review.content)
          .fontSize(13)
          .fontColor(Theme.text(this.nightMode))
          .lineHeight(19)
          .width('100%')
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
    }
    .width('100%')
    .padding(12)
    .backgroundColor(Theme.softCard(this.nightMode))
    .borderRadius(14)
    .margin({ bottom: 8 })
  }

  build() {
    Column() {
      // ---------- 标题栏 ----------
      Row({ space: 10 }) {
        Text('‹')
          .fontSize(30)
          .fontColor(Theme.text(this.nightMode))
          .padding({ left: 4, right: 4, top: 2, bottom: 4 })
          .onClick(() => router.back())
        Column({ space: 2 }) {
          Text('菜品详情')
            .fontSize(19)
            .fontWeight(FontWeight.Bold)
            .fontColor(Theme.text(this.nightMode))
          Text('共享元素转场 · 在线评价')
            .fontSize(11)
            .fontColor(Theme.secondary(this.nightMode))
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        CartBounceBadge({
          count: this.cartCount,
          night: this.nightMode,
          onTap: () => {
            router.pushUrl({ url: 'pages/Cart' }).catch((err: Error) => {
              Logger.warn('Detail 打开购物车失败：' + err.message);
            });
          }
        })
      }
      .width('92%')
      .padding({ top: 16, bottom: 8 })

      Scroll() {
        Column({ space: 12 }) {
          // ---------- 大图：A-10 共享元素承接端 ----------
          Image(DishAssets.image(this.dish.image))
            .width('100%')
            .height(230)
            .objectFit(ImageFit.Cover)
            .borderRadius(22)
            .sharedTransition(dishSharedId(this.dish.id), dishSharedOptions())

          // ---------- 基础信息 ----------
          Column({ space: 10 }) {
            Row({ space: 8 }) {
              Text(this.dish.name)
                .fontSize(22)
                .fontWeight(FontWeight.Bold)
                .fontColor(Theme.text(this.nightMode))
                .layoutWeight(1)
              Text(this.isFavorite() ? '♥ 已收藏' : '♡ 收藏')
                .fontSize(12)
                .fontColor(Theme.primary())
                .backgroundColor(Theme.primarySoft(this.nightMode))
                .borderRadius(14)
                .padding({ left: 10, right: 10, top: 6, bottom: 6 })
                .onClick(() => this.toggleFavorite())
            }
            .width('100%')

            Row({ space: 8 }) {
              Text('★ ' + this.dish.rating.toFixed(1))
                .fontSize(13)
                .fontColor(Theme.warning())
              Text('¥' + this.dish.price.toFixed(2))
                .fontSize(22)
                .fontWeight(FontWeight.Bold)
                .fontColor(Theme.primary())
              Blank()
              if (this.dish.soldOut) {
                Text('已售罄 / 补货中')
                  .fontSize(11)
                  .fontColor('#FF995C18')
                  .backgroundColor('#FFFFF0DC')
                  .borderRadius(10)
                  .padding({ left: 9, right: 9, top: 4, bottom: 4 })
              } else if (this.dish.isNew) {
                Text('新品上市')
                  .fontSize(11)
                  .fontColor('#FF2B7A45')
                  .backgroundColor('#FFE4F6E9')
                  .borderRadius(10)
                  .padding({ left: 9, right: 9, top: 4, bottom: 4 })
              }
              Text('余 ' + this.dish.stock.toString())
                .fontSize(11)
                .fontColor(Theme.secondary(this.nightMode))
            }
            .width('100%')

            Row({ space: 6 }) {
              ForEach(this.dish.tags, (tag: string) => {
                Text('# ' + tag)
                  .fontSize(11)
                  .fontColor(Theme.primary())
                  .backgroundColor(Theme.primarySoft(this.nightMode))
                  .borderRadius(9)
                  .padding({ left: 8, right: 8, top: 3, bottom: 3 })
              }, (tag: string): string => tag)
            }
            .width('100%')

            Text(this.dish.description)
              .fontSize(13)
              .fontColor(Theme.secondary(this.nightMode))
              .lineHeight(20)
              .width('100%')
          }
          .width('100%')
          .padding(16)
          .backgroundColor(Theme.card(this.nightMode))
          .borderRadius(18)
          .border({ width: 1, color: Theme.divider(this.nightMode) })

          // ---------- 操作按钮 ----------
          Row({ space: 10 }) {
            Button('选规格')
              .layoutWeight(1)
              .height(44)
              .fontSize(15)
              .backgroundColor(Theme.primarySoft(this.nightMode))
              .fontColor(Theme.primary())
              .borderRadius(22)
              .enabled(!this.dish.soldOut)
              .onClick(() => this.openSpec())
            Button(this.dish.soldOut ? '已售罄' : '加入购物车')
              .layoutWeight(1)
              .height(44)
              .fontSize(15)
              .fontWeight(FontWeight.Medium)
              .backgroundColor(this.dish.soldOut ? Theme.secondary(this.nightMode) : Theme.primary())
              .fontColor(Theme.onPrimary())
              .borderRadius(22)
              .enabled(!this.dish.soldOut)
              .onClick(() => this.addDefault())
          }
          .width('100%')

          // ---------- 评价：B-05 axios ----------
          Column({ space: 8 }) {
            Row() {
              Text('同学评价')
                .fontSize(16)
                .fontWeight(FontWeight.Bold)
                .fontColor(Theme.text(this.nightMode))
              Text('  ' + this.reviews.length.toString() + ' 条')
                .fontSize(12)
                .fontColor(Theme.secondary(this.nightMode))
              Blank()
              Text(this.reviewOffline ? '离线评价' : 'axios 在线')
                .fontSize(10)
                .fontColor(this.reviewOffline ? Theme.warning() : Theme.success())
            }
            .width('100%')

            if (this.reviewOffline) {
              Text('评价接口暂时不可用，当前展示本地缓存评价')
                .fontSize(11)
                .fontColor(Theme.warning())
                .backgroundColor(Theme.primarySoft(this.nightMode))
                .borderRadius(10)
                .padding({ left: 10, right: 10, top: 6, bottom: 6 })
                .width('100%')
            }

            if (this.reviewLoading) {
              LoadingSpin({
                label: '正在加载同学评价…',
                imageSize: 34,
                textColor: Theme.secondary(this.nightMode)
              })
                .padding({ top: 12, bottom: 12 })
            } else if (this.reviewError) {
              Column({ space: 8 }) {
                Text('评价加载失败，请稍后重试')
                  .fontSize(12)
                  .fontColor(Theme.secondary(this.nightMode))
                Button('重试')
                  .height(32)
                  .fontSize(12)
                  .backgroundColor(Theme.primarySoft(this.nightMode))
                  .fontColor(Theme.primary())
                  .borderRadius(16)
                  .onClick(() => this.loadReviews())
              }
              .width('100%')
              .padding({ top: 10, bottom: 10 })
            } else if (this.reviews.length === 0) {
              Text('还没有同学评价，欢迎下单后回来补充')
                .fontSize(12)
                .fontColor(Theme.secondary(this.nightMode))
                .width('100%')
                .padding({ top: 12, bottom: 12 })
            } else {
              ForEach(this.reviews, (review: ReviewModel) => {
                this.reviewCard(review)
              }, (review: ReviewModel): string => review.id)
            }
          }
          .width('100%')
          .padding(16)
          .backgroundColor(Theme.card(this.nightMode))
          .borderRadius(18)
          .border({ width: 1, color: Theme.divider(this.nightMode) })
          .margin({ bottom: 20 })
        }
        .width('92%')
        .padding({ top: 4 })
      }
      .layoutWeight(1)
      .width('100%')
      .scrollBar(BarState.Auto)
      .edgeEffect(EdgeEffect.Spring)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Theme.background(this.nightMode))
    .bindSheet(this.showSpec, this.specSheetBuilder(), {
      height: '58%',
      showClose: true,
      dragBar: true,
      preferType: SheetType.BOTTOM,
      title: {
        title: '选择规格 · ' + this.dish.name,
        subtitle: '辣度 / 份量 / 加料 · 可下拉关闭'
      }
    })
  }
}

import { common } from '@kit.AbilityKit';
import { promptAction, router } from '@kit.ArkUI';
import { CartBounceBadge } from '../anim/CartBounce';
import { DataRepository } from '../common/DataRepository';
import { Dish, Shop } from '../common/DataModels';
import { KEY_MENU_CACHE } from '../common/Constants';
import { Logger } from '../common/Logger';
import { Theme } from '../common/Theme';
import { DishCard } from '../components/DishCard';
import { EmptyBox } from '../components/EmptyBox';
import { HalfSheetDetail } from '../components/HalfSheetDetail';
import { LoadingSpin } from '../anim/LoadingSpin';
import { OfflineBanner } from '../components/OfflineBanner';
import { CartService } from '../state/CartService';
import { FavoriteService } from '../state/FavoriteService';
import { HttpClient } from '../network/HttpClient';

let sharedStorage: LocalStorage = LocalStorage.getShared();

enum PageState {
  LOADING = 'loading',
  DATA = 'data',
  EMPTY = 'empty',
  ERROR = 'error'
}

interface MenuRouteParams {
  shopId?: string;
  shopName?: string;
}

/**
 * V8.0 菜单页。
 * B-03 通过 HttpClient 在线拉取；B-07 失败时 rawfile 兜底；
 * B-09 用同一个 pageState + if 条件渲染严格切换 加载中/有数据/空数据/请求失败 四态。
 */
@Entry(sharedStorage)
@Component
struct MenuPage {
  @State pageState: PageState = PageState.LOADING;
  @State dishes: Dish[] = [];
  @State keywordInput: string = '';
  @State activeKeyword: string = '';
  @State category: string = '全部';
  @State offline: boolean = false;
  @State offlineBannerVisible: boolean = false;
  @State errorMessage: string = '';
  @State showSpec: boolean = false;
  @State selectedDish: Dish = new Dish('d1', '招牌羊肉烩面', 18);
  @State spice: string = '微辣';
  @State portion: string = '标准份';
  @State addon: string = '不加料';
  @StorageLink('cartCount') cartCount: number = 0;
  @StorageLink('nightMode') nightMode: boolean = false;
  @StorageLink('favoriteIds') favoriteIds: string[] = [];
  @StorageLink('lastShopId') lastShopId: string = '';
  private shopId: string = 's1';
  private shopName: string = '校园食堂';
  // 每发起一次请求递增；旧请求晚到时直接丢弃，避免快速切换分类时状态错乱。
  private requestSeq: number = 0;

  aboutToAppear(): void {
    CartService.ensure();
    FavoriteService.ensure();
    this.readRouteParams();
    AppStorage.setOrCreate('lastShopId', this.shopId);
    this.loadMenu();
  }

  onPageShow(): void {
    CartService.ensure();
  }

  private readRouteParams(): void {
    const params: MenuRouteParams = router.getParams() as MenuRouteParams;
    if (params !== undefined && params !== null) {
      if (params.shopId !== undefined && params.shopId.length > 0) {
        this.shopId = params.shopId;
      } else if (this.lastShopId.length > 0) {
        this.shopId = this.lastShopId;
      }
      if (params.shopName !== undefined && params.shopName.length > 0) {
        this.shopName = params.shopName;
      }
    }
    if (this.shopName === '校园食堂') {
      const shops: Shop[] = DataRepository.shops();
      for (let i: number = 0; i < shops.length; i++) {
        if (shops[i].id === this.shopId) {
          this.shopName = shops[i].name;
          break;
        }
      }
    }
  }

  private async loadMenu(): Promise<void> {
    this.requestSeq += 1;
    const seq: number = this.requestSeq;
    this.pageState = PageState.LOADING;
    this.offline = false;
    this.offlineBannerVisible = false;
    try {
      const context: common.UIAbilityContext = getContext(this) as common.UIAbilityContext;
      const result = await HttpClient.loadMenu(context, this.category, this.activeKeyword);
      if (seq !== this.requestSeq) {
        return;
      }
      this.dishes = result.dishes;
      this.offline = result.offline;
      this.offlineBannerVisible = result.offline;
      // 只有无分类/无关键词的完整菜单才更新推荐缓存，避免把搜索结果当成全部菜品。
      if (this.category === '全部' && this.activeKeyword.length === 0) {
        AppStorage.setOrCreate(KEY_MENU_CACHE, result.dishes);
      }
      if (result.dishes.length === 0) {
        this.pageState = PageState.EMPTY;
      } else {
        this.pageState = PageState.DATA;
      }
      Logger.info('Menu 状态切换 -> ' + this.pageState + '，offline=' + this.offline);
    } catch (err) {
      if (seq !== this.requestSeq) {
        return;
      }
      Logger.warn('Menu 在线与离线数据都加载失败：' + JSON.stringify(err));
      this.dishes = [];
      this.offline = false;
      this.offlineBannerVisible = false;
      this.errorMessage = '菜单服务暂时不可用，请检查服务器或稍后重试';
      this.pageState = PageState.ERROR;
    }
  }

  private search(): void {
    this.activeKeyword = this.keywordInput.trim();
    this.loadMenu();
  }

  private chooseHotword(word: string): void {
    this.keywordInput = word;
    this.activeKeyword = word;
    this.loadMenu();
  }

  private chooseCategory(category: string): void {
    this.category = category;
    this.loadMenu();
  }

  private openSpec(dish: Dish): void {
    if (dish.soldOut) {
      return;
    }
    this.selectedDish = dish;
    // 每次打开都从默认规格开始，避免沿用上一道菜的选择。
    this.spice = '微辣';
    this.portion = '标准份';
    this.addon = '不加料';
    this.showSpec = true;
  }

  private confirmSpec(): void {
    CartService.add(this.selectedDish, this.spice, this.portion, this.addon);
    this.showSpec = false;
    promptAction.showToast({
      message: this.selectedDish.name + ' 已加入购物车',
      duration: 1200
    });
  }

  private isFavorite(dishId: string): boolean {
    for (let i: number = 0; i < this.favoriteIds.length; i++) {
      if (this.favoriteIds[i] === dishId) {
        return true;
      }
    }
    return false;
  }

  private onFavorite(dish: Dish): void {
    const nowFavorite: boolean = FavoriteService.toggle(dish.id);
    promptAction.showToast({
      message: nowFavorite ? '已收藏，长按卡片可再次切换' : '已取消收藏',
      duration: 1200
    });
  }

  // A-07 “找相似”的真实行为：以菜品名开头两个字为关键词重新拉取菜单。
  private onFindSimilar(dish: Dish): void {
    const word: string = dish.name.length > 2 ? dish.name.substring(0, 2) : dish.name;
    this.keywordInput = word;
    this.activeKeyword = word;
    this.category = '全部';
    promptAction.showToast({
      message: '正在查找与“' + dish.name + '”相似的菜品',
      duration: 1200
    });
    this.loadMenu();
  }

  private onReport(dish: Dish): void {
    promptAction.showToast({
      message: '已记录对“' + dish.name + '”的举报，感谢反馈',
      duration: 1200
    });
  }

  @Builder
  specSheetBuilder() {
    HalfSheetDetail({
      dish: this.selectedDish,
      night: this.nightMode,
      spice: $spice,
      portion: $portion,
      addon: $addon,
      onConfirm: () => this.confirmSpec()
    })
  }

  @Builder
  headerBuilder() {
    Row({ space: 10 }) {
      Text('‹')
        .fontSize(30)
        .fontColor(Theme.text(this.nightMode))
        .padding({ left: 4, right: 4, top: 2, bottom: 4 })
        .onClick(() => router.back())
      Column({ space: 2 }) {
        Text(this.shopName)
          .fontSize(19)
          .fontWeight(FontWeight.Bold)
          .fontColor(Theme.text(this.nightMode))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Text(this.offline ? 'V8.0 菜单 · 离线兜底' : 'V8.0 菜单 · 在线加载')
          .fontSize(11)
          .fontColor(this.offline ? Theme.warning() : Theme.secondary(this.nightMode))
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      // B-03：服务端改价/售罄后点一下即可重新加载菜单，验证在线数据生效。
      Text('↻')
        .fontSize(22)
        .fontWeight(FontWeight.Bold)
        .fontColor(Theme.primary())
        .padding({ left: 8, right: 8, top: 4, bottom: 6 })
        .onClick(() => this.loadMenu())

      CartBounceBadge({
        count: this.cartCount,
        night: this.nightMode,
        onTap: () => {
          router.pushUrl({ url: 'pages/Cart' }).catch((err: Error) => {
            Logger.warn('Menu 打开购物车失败：' + err.message);
          });
        }
      })
    }
    .width('92%')
    .padding({ top: 16, bottom: 8 })
  }

  @Builder
  searchBuilder() {
    Column({ space: 8 }) {
      Row({ space: 8 }) {
        TextInput({ placeholder: '搜索菜品，例如：番茄鸡蛋 面', text: this.keywordInput })
          .layoutWeight(1)
          .height(40)
          .fontSize(13)
          .backgroundColor(Theme.card(this.nightMode))
          .fontColor(Theme.text(this.nightMode))
          .placeholderColor(Theme.placeholder(this.nightMode))
          .borderRadius(20)
          .padding({ left: 14, right: 14 })
          .onChange((value: string) => {
            this.keywordInput = value;
          })
          .onSubmit(() => {
            this.search();
          })
        Button('搜索')
          .height(40)
          .fontSize(13)
          .padding({ left: 14, right: 14 })
          .backgroundColor(Theme.primary())
          .fontColor(Theme.onPrimary())
          .borderRadius(20)
          .onClick(() => this.search())
      }
      .width('100%')

      Row({ space: 6 }) {
        Text('试试：')
          .fontSize(11)
          .fontColor(Theme.secondary(this.nightMode))
        ForEach(['番茄鸡蛋 面', '羊肉', '酸梅汤'], (word: string) => {
          Text(word)
            .fontSize(11)
            .fontColor(Theme.primary())
            .backgroundColor(Theme.primarySoft(this.nightMode))
            .borderRadius(10)
            .padding({ left: 8, right: 8, top: 3, bottom: 3 })
            .onClick(() => this.chooseHotword(word))
        }, (word: string): string => word)
      }
      .width('100%')
    }
    .width('100%')
  }

  @Builder
  categoryBuilder() {
    Row({ space: 8 }) {
      ForEach(['全部', '面食', '小吃', '饮品'], (item: string) => {
        Text(item)
          .fontSize(12)
          .fontWeight(this.category === item ? FontWeight.Medium : FontWeight.Normal)
          .fontColor(this.category === item ? Theme.onPrimary() : Theme.text(this.nightMode))
          .backgroundColor(this.category === item ? Theme.primary() : Theme.card(this.nightMode))
          .borderRadius(16)
          .padding({ left: 15, right: 15, top: 7, bottom: 7 })
          .border({ width: 1, color: this.category === item ? Theme.primary() : Theme.divider(this.nightMode) })
          .onClick(() => this.chooseCategory(item))
      }, (item: string): string => item)
    }
    .width('100%')
  }

  @Builder
  contentBuilder() {
    if (this.pageState === PageState.LOADING) {
      Column() {
        LoadingSpin({
          label: '正在加载今日菜单…',
          textColor: Theme.secondary(this.nightMode)
        })
      }
      .width('100%')
      .layoutWeight(1)
      .justifyContent(FlexAlign.Center)
      .alignItems(HorizontalAlign.Center)
    } else if (this.pageState === PageState.ERROR) {
      Column() {
        EmptyBox({
          icon: '📡',
          title: '菜单加载失败',
          message: this.errorMessage,
          actionText: '重试',
          night: this.nightMode,
          onAction: () => this.loadMenu()
        })
      }
      .width('100%')
      .layoutWeight(1)
      .justifyContent(FlexAlign.Center)
    } else if (this.pageState === PageState.EMPTY) {
      Column({ space: 8 }) {
        if (this.offlineBannerVisible) {
          OfflineBanner({
            night: this.nightMode,
            onClose: () => {
              this.offlineBannerVisible = false;
            },
            onRetry: () => this.loadMenu()
          })
            .margin({ top: 4 })
        }
        EmptyBox({
          icon: this.activeKeyword.length > 0 ? '🔍' : '🍽️',
          title: this.activeKeyword.length > 0 ? '没有找到相关菜品' : '菜单暂时为空',
          message: this.activeKeyword.length > 0 ? '换个关键词，或清空分类后再试一次' : '点击刷新重新向服务端拉取菜单',
          actionText: '重新加载',
          night: this.nightMode,
          onAction: () => this.loadMenu()
        })
      }
      .width('100%')
      .layoutWeight(1)
      .justifyContent(FlexAlign.Center)
    } else {
      Column({ space: 8 }) {
        if (this.offlineBannerVisible) {
          OfflineBanner({
            night: this.nightMode,
            onClose: () => {
              this.offlineBannerVisible = false;
            },
            onRetry: () => this.loadMenu()
          })
        }
        List() {
          ForEach(this.dishes, (dish: Dish) => {
            ListItem() {
              DishCard({
                dish: dish,
                night: this.nightMode,
                favorite: this.isFavorite(dish.id),
                onAdd: () => {
                  CartService.add(dish);
                },
                onSpec: () => this.openSpec(dish),
                onOpenDetail: () => {
                  router.pushUrl({
                    url: 'pages/Detail',
                    params: { dishId: dish.id, dish: dish }
                  }).catch((err: Error) => {
                    Logger.warn('Menu 打开详情失败：' + err.message);
                  });
                },
                onFavorite: () => this.onFavorite(dish),
                onFindSimilar: () => this.onFindSimilar(dish),
                onReport: () => this.onReport(dish)
              })
            }
          }, (dish: Dish): string => dish.id)
          ListItem() {
            Text('—— 已经到底啦，共 ' + this.dishes.length.toString() + ' 道菜 ——')
              .fontSize(11)
              .fontColor(Theme.secondary(this.nightMode))
              .width('100%')
              .textAlign(TextAlign.Center)
              .padding({ top: 8, bottom: 20 })
          }
        }
        .width('100%')
        .layoutWeight(1)
        .scrollBar(BarState.Auto)
        .edgeEffect(EdgeEffect.Spring)
      }
      .width('100%')
      .layoutWeight(1)
    }
  }

  build() {
    Column({ space: 0 }) {
      this.headerBuilder()
      Column({ space: 10 }) {
        this.searchBuilder()
        this.categoryBuilder()
      }
      .width('92%')
      .padding({ bottom: 8 })

      this.contentBuilder()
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
        title: '选择规格 · ' + this.selectedDish.name,
        subtitle: '辣度 / 份量 / 加料 · 可下拉关闭'
      }
    })
  }
}

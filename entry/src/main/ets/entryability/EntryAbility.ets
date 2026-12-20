import { AbilityConstant, UIAbility, Want } from '@kit.AbilityKit';
import { window } from '@kit.ArkUI';
import { AppState } from '../common/AppState';
import { KEY_COUNTDOWN_ACTIVE, KEY_SEARCH } from '../common/Constants';
import { Logger } from '../common/Logger';
import { CartService } from '../state/CartService';
import { FavoriteService } from '../state/FavoriteService';

export default class EntryAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    AppState.isRealDevice = true;
    AppState.init();
    Logger.info('EntryAbility onCreate：状态和持久化初始化完成（真机模式）');
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    Logger.info('EntryAbility onWindowStageCreate：加载开屏页');
    // 7.4.3 persistProp：夜间模式与“继续查看”重启不丢，必须在 loadContent 之前挂载。
    AppState.initPersistent();
    // V8.0 购物车以条目为事实源；避免 V7 持久化的旧角标与空条目列表不一致。
    CartService.resetOnLaunch();
    FavoriteService.ensure();
    // 7.4.1 LocalStorage：首页输入关键词，与搜索页共享；Splash 也拿到同一个共享实例。
    let pageStorage: LocalStorage = new LocalStorage();
    pageStorage.setOrCreate(KEY_SEARCH, '');
    // V8.0 冷启动入口：先展示 3 秒开屏广告，再进入首页（A-06）。
    windowStage.loadContent('pages/Splash', pageStorage, (err: Error) => {
      if (err.message.length > 0) {
        Logger.warn('loadContent Splash 失败：' + err.message);
      }
    });
  }

  // 7.1.2 前后台切换：后台暂停倒计时，回到前台恢复。
  onForeground(): void {
    Logger.info('EntryAbility onForeground：恢复倒计时');
    AppState.setCountdownActive(true);
  }

  onBackground(): void {
    Logger.info('EntryAbility onBackground：暂停倒计时');
    AppState.setCountdownActive(false);
  }

  onDestroy(): void {
    AppState.setCountdownActive(false);
  }
}

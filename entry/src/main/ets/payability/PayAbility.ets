import { AbilityConstant, UIAbility, Want } from '@kit.AbilityKit';
import { window } from '@kit.ArkUI';
import { DISH_PRICE, KEY_CART, KEY_PAY_AMOUNT } from '../common/Constants';
import { Logger } from '../common/Logger';

export default class PayAbility extends UIAbility {
  private amount: number = 0;

  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    if (want.parameters) {
      const value: Object | undefined = want.parameters['amount'];
      if (typeof value === 'number') {
        this.amount = value;
      }
    }
    AppStorage.setOrCreate(KEY_PAY_AMOUNT, this.amount);
    Logger.info('PayAbility onCreate：收银台独立窗口，金额=' + this.amount);
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    windowStage.loadContent('pages/PayPage', (err: Error) => {
      if (err.message.length > 0) {
        Logger.warn('loadContent PayPage 失败：' + err.message);
      }
    });
  }

  // 7.1.2 onNewWant：PayAbility 是 singleton，二次拉起不重建实例，只触发 onNewWant。
  // 在这里按新 want 的金额刷新 AppStorage，保证与购物车角标一致。
  onNewWant(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    const cart: number = AppStorage.get<number>(KEY_CART) ?? 0;
    this.amount = cart * DISH_PRICE;
    if (want.parameters) {
      const value: Object | undefined = want.parameters['amount'];
      if (typeof value === 'number') {
        this.amount = value;
      }
    }
    AppStorage.setOrCreate(KEY_PAY_AMOUNT, this.amount);
    Logger.info('PayAbility onNewWant：二次拉起刷新金额=' + this.amount);
  }

  onDestroy(): void {
    Logger.info('PayAbility onDestroy');
  }
}

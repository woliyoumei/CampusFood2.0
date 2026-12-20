import { KEY_FAVORITES } from '../common/Constants';

/** V8.0 A-07：长按菜单中的“收藏”写入既有 AppStorage 状态层。 */
export class FavoriteService {
  static ensure(): void {
    if (AppStorage.get<string[]>(KEY_FAVORITES) === undefined) {
      AppStorage.setOrCreate(KEY_FAVORITES, [] as string[]);
    }
  }

  static ids(): string[] {
    return AppStorage.get<string[]>(KEY_FAVORITES) ?? [] as string[];
  }

  static contains(dishId: string): boolean {
    const ids: string[] = FavoriteService.ids();
    for (let i: number = 0; i < ids.length; i++) {
      if (ids[i] === dishId) {
        return true;
      }
    }
    return false;
  }

  /** 返回切换后是否已收藏，供页面展示明确反馈。 */
  static toggle(dishId: string): boolean {
    FavoriteService.ensure();
    const ids: string[] = FavoriteService.ids().slice();
    let removed: boolean = false;
    for (let i: number = 0; i < ids.length; i++) {
      if (ids[i] === dishId) {
        ids.splice(i, 1);
        removed = true;
        break;
      }
    }
    if (!removed) {
      ids.push(dishId);
    }
    AppStorage.setOrCreate(KEY_FAVORITES, ids);
    return !removed;
  }
}

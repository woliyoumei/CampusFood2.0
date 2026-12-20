import { common } from '@kit.AbilityKit';
import { util } from '@kit.ArkTS';
import { Dish, ReviewModel } from '../common/DataModels';
import { Logger } from '../common/Logger';
import { DishDto, DtoMapper, ReviewDto } from './NetworkTypes';

/**
 * B-07 离线兜底：只从 resources/rawfile/menu.json 与 reviews.json 读取，
 * 返回的仍是 Dish / ReviewModel，和在线数据走同一套 ForEach 与同一套组件。
 */
export class MockData {
  private static async readText(context: common.UIAbilityContext, fileName: string): Promise<string> {
    const bytes: Uint8Array = await context.resourceManager.getRawFileContent(fileName);
    const decoder: util.TextDecoder = util.TextDecoder.create('utf-8', { ignoreBOM: true });
    return decoder.decodeToString(bytes);
  }

  static async loadMenu(context: common.UIAbilityContext, category: string = '全部',
    keyword: string = ''): Promise<Dish[]> {
    const text: string = await MockData.readText(context, 'menu.json');
    const raw: DishDto[] = JSON.parse(text) as DishDto[];
    const result: Dish[] = [];
    const compactKeyword: string = DtoMapper.compact(keyword);
    for (let i: number = 0; i < raw.length; i++) {
      const dto: DishDto = raw[i];
      const categoryMatched: boolean = category.length === 0 || category === '全部' || dto.category === category;
      if (!categoryMatched) {
        continue;
      }
      if (compactKeyword.length > 0) {
        const searchable: string = DtoMapper.compact(dto.name + dto.description + dto.tags.join(''));
        if (searchable.indexOf(compactKeyword) < 0) {
          continue;
        }
      }
      result.push(DtoMapper.toDish(dto));
    }
    Logger.info('MockData.loadMenu：rawfile 兜底菜单 ' + result.length + ' 条');
    return result;
  }

  static async loadReviews(context: common.UIAbilityContext, dishId: string): Promise<ReviewModel[]> {
    const text: string = await MockData.readText(context, 'reviews.json');
    const raw: ReviewDto[] = JSON.parse(text) as ReviewDto[];
    const result: ReviewModel[] = [];
    for (let i: number = 0; i < raw.length; i++) {
      if (raw[i].dishId === dishId) {
        result.push(DtoMapper.toReview(raw[i]));
      }
    }
    Logger.info('MockData.loadReviews：rawfile 兜底评价 ' + result.length + ' 条');
    return result;
  }
}

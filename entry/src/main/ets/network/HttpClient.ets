import { common } from '@kit.AbilityKit';
import { http } from '@kit.NetworkKit';
import { util } from '@kit.ArkTS';
import { Dish } from '../common/DataModels';
import { Logger } from '../common/Logger';
import { API_PATHS, BASE_URL, MAX_RESPONSE_BYTES, REQUEST_TIMEOUT_MS } from './ApiConfig';
import { MockData } from './MockData';
import { DishDto, DtoMapper, MenuLoadResult } from './NetworkTypes';

/**
 * B-03：菜单在线加载，Network Kit 的 http 对象。
 * - createHttp() 每次请求创建独立实例，finally 中 destroy()，不复用请求任务。
 * - 2 秒超时 + 5MB 响应体保护（超限改走分页/文件下载，这里先拒绝并提示）。
 * - 失败时统一落到 MockData，页面只需消费 MenuLoadResult。
 */
export class HttpClient {
  static async fetchMenu(category: string = '全部', keyword: string = ''): Promise<Dish[]> {
    const params: string[] = [];
    // B-08：中文、空格、符号必须先 encodeURIComponent 再拼到 URL。
    if (category.length > 0 && category !== '全部') {
      params.push('category=' + encodeURIComponent(category));
    }
    if (keyword.trim().length > 0) {
      params.push('keyword=' + encodeURIComponent(keyword.trim()));
    }
    const query: string = params.length > 0 ? '?' + params.join('&') : '';
    const url: string = BASE_URL + API_PATHS.menu + query;

    const request: http.HttpRequest = http.createHttp();
    let timer: number = -1;
    // SDK 超时参数保持 2000ms；页面级竞速提前 100ms 结束，给 rawfile 兜底留出余量，
    // 保证“关服务器后 2 秒内落到离线菜单”的验收指标。
    const raceTimeout: number = REQUEST_TIMEOUT_MS - 100;
    try {
      const options: http.HttpRequestOptions = {
        method: http.RequestMethod.GET,
        expectDataType: http.HttpDataType.STRING,
        connectTimeout: REQUEST_TIMEOUT_MS,
        readTimeout: REQUEST_TIMEOUT_MS,
        usingCache: false,
        header: { 'Accept': 'application/json' }
      };
      const requestTask: Promise<http.HttpResponse> = request.request(url, options);
      const timeoutTask: Promise<http.HttpResponse> = new Promise<http.HttpResponse>((resolve, reject) => {
        timer = setTimeout(() => {
          reject(new Error('菜单请求超过 ' + raceTimeout.toString() + 'ms'));
        }, raceTimeout);
      });
      const response: http.HttpResponse = await Promise.race([requestTask, timeoutTask]);
      clearTimeout(timer);
      timer = -1;
      Logger.info('HttpClient 菜单响应状态码=' + response.responseCode.toString());
      if (response.responseCode < 200 || response.responseCode >= 300) {
        throw new Error('菜单接口返回非 2xx：' + response.responseCode.toString());
      }
      const text: string = response.result as string;
      // B-08：http 请求仅支持接收 5MB 以内数据；超出上限需要分页或文件下载。
      const encoder: util.TextEncoder = util.TextEncoder.create('utf-8');
      const byteLength: number = encoder.encodeInto(text).length;
      if (byteLength > MAX_RESPONSE_BYTES) {
        throw new Error('菜单响应体超过 5MB，请改用分页拉取');
      }
      const raw: DishDto[] = JSON.parse(text) as DishDto[];
      const dishes: Dish[] = [];
      for (let i: number = 0; i < raw.length; i++) {
        dishes.push(DtoMapper.toDish(raw[i]));
      }
      Logger.info('HttpClient 菜单加载成功，共 ' + dishes.length + ' 条');
      return dishes;
    } finally {
      if (timer !== -1) {
        clearTimeout(timer);
      }
      request.destroy();
      Logger.info('HttpClient 菜单请求结束，HttpRequest.destroy() 已调用');
    }
  }

  /** 页面调用的唯一入口：在线失败时 2 秒内回落 rawfile，并用 offline 标记提示用户。 */
  static async loadMenu(context: common.UIAbilityContext, category: string = '全部',
    keyword: string = ''): Promise<MenuLoadResult> {
    try {
      const dishes: Dish[] = await HttpClient.fetchMenu(category, keyword);
      return new MenuLoadResult(dishes, false);
    } catch (err) {
      Logger.warn('HttpClient.loadMenu 在线失败，切换离线兜底：' + JSON.stringify(err));
      const offlineDishes: Dish[] = await MockData.loadMenu(context, category, keyword);
      return new MenuLoadResult(offlineDishes, true);
    }
  }
}

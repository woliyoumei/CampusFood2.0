import axios, { AxiosInstance, AxiosResponse } from '@ohos/axios';
import { ReviewModel } from '../common/DataModels';
import { Logger } from '../common/Logger';
import { API_PATHS, BASE_URL, REQUEST_TIMEOUT_MS } from './ApiConfig';
import { DtoMapper, ReviewDto } from './NetworkTypes';

/**
 * B-05：评价体系接入 @ohos/axios 2.2.4。
 * create() 把 BASE_URL / 超时 / Accept 头集中到统一实例，避免每个请求重复配置。
 */
export class AxiosReviewApi {
  private static readonly client: AxiosInstance = axios.create({
    baseURL: BASE_URL,
    timeout: REQUEST_TIMEOUT_MS,
    // @ohos/axios 2.2.4 的适配器默认把响应交给 http 并按 Content-Type 返回；
    // 显式设为 object 可让 http 层的 expectDataType=OBJECT 直接解析 JSON 数组。
    responseType: 'object',
    maxContentLength: 5 * 1024 * 1024,
    headers: {
      'Accept': 'application/json'
    }
  });

  static async getReviews(dishId: string): Promise<ReviewModel[]> {
    // B-08：dishId 同样经 encodeURIComponent 处理，避免特殊字符破坏查询串。
    const url: string = API_PATHS.review + '?dishId=' + encodeURIComponent(dishId);
    const response: AxiosResponse<ReviewDto[]> = await AxiosReviewApi.client.get<ReviewDto[]>(url);
    Logger.info('AxiosReviewApi 评价响应状态码=' + response.status.toString() +
      '，dishId=' + dishId);
    if (response.status < 200 || response.status >= 300) {
      throw new Error('评价接口返回非 2xx：' + response.status.toString());
    }
    const raw: ReviewDto[] = response.data;
    const reviews: ReviewModel[] = [];
    for (let i: number = 0; i < raw.length; i++) {
      reviews.push(DtoMapper.toReview(raw[i]));
    }
    Logger.info('AxiosReviewApi 评价加载成功，共 ' + reviews.length + ' 条');
    return reviews;
  }
}

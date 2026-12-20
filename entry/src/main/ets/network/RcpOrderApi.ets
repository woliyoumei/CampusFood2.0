import { rcp } from '@kit.RemoteCommunicationKit';
import { OrderRequest } from '../common/DataModels';
import { Logger } from '../common/Logger';
import { API_PATHS, BASE_URL, REQUEST_TIMEOUT_MS } from './ApiConfig';
import { OrderReplyDto, OrderSubmitResult } from './NetworkTypes';

/**
 * B-04：用 Remote Communication Kit（rcp）提交订单。
 * 与本项目另两类请求的分工：
 *   http  -> 菜单（Network Kit，GET + 缓存/响应体控制）
 *   rcp   -> 订单（会话式，POST JSON，适合后续扩展 put/delete/upload/download）
 *   axios -> 评价（三方库，拦截器与统一实例配置更方便）
 */
export class RcpOrderApi {
  static async submitOrder(order: OrderRequest): Promise<OrderSubmitResult> {
    let session: rcp.Session | null = null;
    const url: string = BASE_URL + API_PATHS.order;
    try {
      const activeSession: rcp.Session = rcp.createSession({
        requestConfiguration: {
          transfer: {
            timeout: {
              connectMs: REQUEST_TIMEOUT_MS,
              transferMs: REQUEST_TIMEOUT_MS
            }
          }
        },
        headers: {
          'content-type': 'application/json',
          'accept': 'application/json'
        }
      });
      session = activeSession;
      const response: rcp.Response = await activeSession.post(url, JSON.stringify(order));
      const statusCode: number = response.statusCode;
      Logger.info('RcpOrderApi 订单响应状态码=' + statusCode.toString());
      if (statusCode < 200 || statusCode >= 300) {
        // 非 2xx 必须给出失败提示且不跳页，不能伪装成离线成功。
        return new OrderSubmitResult(false, false, '', '服务端返回 ' + statusCode.toString() + '，订单未提交',
          statusCode);
      }
      const reply: OrderReplyDto | null = response.toJSON() as OrderReplyDto | null;
      let orderId: string = '';
      if (reply !== null && reply.orderId !== undefined) {
        orderId = reply.orderId;
      }
      if (orderId.length === 0) {
        orderId = 'MISHI-' + Date.now().toString();
      }
      return new OrderSubmitResult(true, false, orderId, '订单已提交到服务端', statusCode);
    } catch (err) {
      // 服务器未启动 / 断网 / 请求超时 / createSession 异常：走离线订单，主流程不断。
      Logger.warn('RcpOrderApi 网络异常，生成离线订单：' + JSON.stringify(err));
      const localOrderId: string = 'OFFLINE-' + Date.now().toString();
      return new OrderSubmitResult(true, true, localOrderId, '网络不可用，已生成离线订单', 0);
    } finally {
      if (session !== null) {
        session.close();
        Logger.info('RcpOrderApi 会话结束，Session.close() 已调用');
      }
    }
  }
}

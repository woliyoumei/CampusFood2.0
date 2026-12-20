/**
 * V8.0 网络地址唯一出处（B-02）。
 * 真机调试时只改这一处：把 BASE_URL 改成“启动服务器.bat”日志里打印的局域网地址。
 * 当前值取自开发机 WLAN 地址，模拟器/真机都需要与电脑处于同一局域网。
 */
export const BASE_URL: string = 'http://192.168.170.225:3000';

// B-08 / 五节规范：超时阈值 2000ms，单个响应体上限 5MB。
export const REQUEST_TIMEOUT_MS: number = 2000;
export const MAX_RESPONSE_BYTES: number = 5 * 1024 * 1024;

// 接口路径也集中维护，页面与组件中不出现任何硬编码地址。
export interface ApiPaths {
  student: string;
  menu: string;
  review: string;
  order: string;
}

export const API_PATHS: ApiPaths = {
  student: '/student',
  menu: '/menu',
  review: '/review',
  order: '/order'
};

/**
 * A-10 共享元素转场。
 * 列表端与详情端必须使用完全相同的 id；这里统一生成“业务前缀 + 菜品 id”，
 * 禁止裸用数字或不一致的前缀，否则两端无法匹配，图片会先消失再出现。
 */
export function dishSharedId(dishId: string): string {
  return 'dish_img_' + dishId;
}

/**
 * Exchange 与 Static 的取舍：
 * - Exchange：共享元素在新旧页面间“搬家”，支持位置、尺寸和样式交换，符合本需求；
 * - Static：只做位置移动，不参与样式与尺寸交换，更接近淡入式跳转。
 * 本项目选 Exchange；motionPath 仅在 Exchange 下生效，这里不设置运动路径。
 */
export function dishSharedOptions(): sharedTransitionOptions {
  return {
    duration: 380,
    curve: Curve.EaseInOut,
    type: SharedTransitionEffectType.Exchange
  };
}

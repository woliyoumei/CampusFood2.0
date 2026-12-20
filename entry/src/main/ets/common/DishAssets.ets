/** 菜品插画键 -> 资源映射，避免在 JSON 里存 Resource，也避免页面写 if/else 找图。 */
export class DishAssets {
  static image(key: string): Resource {
    if (key === 'tomato') {
      return $r('app.media.dish_tomato');
    }
    if (key === 'beef') {
      return $r('app.media.dish_beef');
    }
    if (key === 'tofu') {
      return $r('app.media.dish_tofu');
    }
    if (key === 'drink') {
      return $r('app.media.dish_drink');
    }
    if (key === 'egg') {
      return $r('app.media.dish_egg');
    }
    return $r('app.media.dish_ramen');
  }
}

import { CommentModel, Dish, Shop } from './DataModels';
import { DISH_PRICE } from './Constants';

export class DataRepository {
  // 评论只在首次进入时创建，页面来回切换不会丢失用户刚发的评论
  private static commentCache: CommentModel[] | null = null;

  static shops(): Shop[] {
    return [
      new Shop('s1', '老张烩面馆', 4.8, '人气'),
      new Shop('s2', '校园烩面铺', 4.6, '新品'),
      new Shop('s3', '夜市烩面摊', 4.5, '夜宵'),
      new Shop('s4', '南门小馆', 4.2, '简餐'),
      new Shop('s5', '食堂一楼面馆', 4.3, '快餐'),
      new Shop('s6', '西门麻辣烫', 4.4, '夜宵'),
      new Shop('s7', '图书馆咖啡', 4.7, '饮品'),
      new Shop('s8', '操场旁煎饼', 4.1, '早餐')
    ];
  }

  static comments(): CommentModel[] {
    if (DataRepository.commentCache === null) {
      DataRepository.commentCache = [
        new CommentModel('c1', '小明', 5, '老张烩面馆的羊肉烩面汤浓，排队也快。', 12),
        new CommentModel('c2', '阿哲', 4, '校园烩面铺的辣油偏重，建议少辣。', 7),
        new CommentModel('c3', '小林', 5, '夜市烩面摊的烩面加份腐竹必点！', 9),
        new CommentModel('c4', '小雅', 4, '南门小馆的盖饭分量足，中午去正好。', 6),
        new CommentModel('c5', '阿杰', 5, '食堂一楼面馆的番茄鸡蛋面，性价比很高。', 8),
        new CommentModel('c6', '小满', 4, '西门麻辣烫的微辣锅底很香，晚上人不多。', 5),
        new CommentModel('c7', '小北', 5, '图书馆咖啡的拿铁不错，自习前来一杯。', 11)
      ];
    }
    return DataRepository.commentCache;
  }

  static dish(): Dish {
    return new Dish('d1', '招牌羊肉烩面', DISH_PRICE);
  }

  static recommendDishes(): Dish[] {
    return [
      new Dish('d2', '番茄鸡蛋面', 15),
      new Dish('d3', '秘制腐竹', 6),
      new Dish('d4', '冰镇酸梅汤', 8),
      new Dish('d5', '香煎鸡蛋', 3)
    ];
  }
}

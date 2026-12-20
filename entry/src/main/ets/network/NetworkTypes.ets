import { Dish, ReviewModel } from '../common/DataModels';

// 接口返回的原始 DTO，字段名与 V3.0 的 Dish / Review 模型保持一致。
export interface DishDto {
  id: string;
  name: string;
  price: number;
  rating: number;
  image: string;
  stock: number;
  soldOut: boolean;
  isNew: boolean;
  category: string;
  description: string;
  tags: string[];
  shopId: string;
}

export interface ReviewDto {
  id: string;
  dishId: string;
  author: string;
  rating: number;
  content: string;
  time: string;
}

export interface StudentDto {
  name: string;
  age: number;
}

// 订单回执 DTO；服务端返回 HTTP 2xx 时才会读取 orderId。
export interface OrderReplyDto {
  orderId: string;
  statusCode: number;
  message: string;
  createdAt: string;
}

export class MenuLoadResult {
  dishes: Dish[];
  offline: boolean;

  constructor(dishes: Dish[], offline: boolean) {
    this.dishes = dishes;
    this.offline = offline;
  }
}

export class OrderSubmitResult {
  success: boolean;
  offline: boolean;
  orderId: string;
  message: string;
  statusCode: number;

  constructor(success: boolean, offline: boolean, orderId: string, message: string, statusCode: number) {
    this.success = success;
    this.offline = offline;
    this.orderId = orderId;
    this.message = message;
    this.statusCode = statusCode;
  }
}

export class DtoMapper {
  static toDish(dto: DishDto): Dish {
    return new Dish(dto.id, dto.name, dto.price, dto.rating, dto.image, dto.stock,
      dto.soldOut, dto.isNew, dto.category, dto.description, dto.tags, dto.shopId);
  }

  static toReview(dto: ReviewDto): ReviewModel {
    return new ReviewModel(dto.id, dto.dishId, dto.author, dto.rating, dto.content, dto.time);
  }

  /** 去掉普通空格和全角空格后再匹配，保证“番茄鸡蛋 面”也能命中“番茄鸡蛋面”。 */
  static compact(text: string): string {
    return text.split(' ').join('').split('　').join('').trim().toLowerCase();
  }
}

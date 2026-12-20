// 7.3.6 @Track：只让高频字段触发对应 UI 刷新
@Observed
export class Shop {
  @Track id: string;
  @Track name: string;
  @Track rating: number;
  @Track tag: string;
  @Track visited: boolean;

  constructor(id: string, name: string, rating: number, tag: string) {
    this.id = id;
    this.name = name;
    this.rating = rating;
    this.tag = tag;
    this.visited = false;
  }
}

// 最深层级：回复对象本身也要被 @Observed，才能被底层 @ObjectLink 双向观测
@Observed
export class ReplyInfo {
  @Track text: string;
  @Track liked: boolean;

  constructor(text: string) {
    this.text = text;
    this.liked = false;
  }
}

// 7.3.4 @Observed + @ObjectLink：评论对象内部属性变化实时刷新
@Observed
export class CommentModel {
  @Track id: string;
  @Track author: string;
  @Track rating: number;
  @Track content: string;
  @Track likes: number;
  @Track reply: ReplyInfo;

  constructor(id: string, author: string, rating: number, content: string, likes: number) {
    this.id = id;
    this.author = author;
    this.rating = rating;
    this.content = content;
    this.likes = likes;
    this.reply = new ReplyInfo('深层回复：这家值得再去一次');
  }
}

// V3.0 已有的 Dish 模型在 V8.0 中补齐在线菜单字段；
// 前三个构造参数保持兼容，旧的 DataRepository / OrderPage 无需改动即可继续使用。
export class Dish {
  id: string;
  name: string;
  price: number;
  rating: number;
  // 对应 resources/base/media 中的菜品插画键，由 DishAssets 映射为 Resource
  image: string;
  stock: number;
  soldOut: boolean;
  isNew: boolean;
  category: string;
  description: string;
  tags: string[];
  shopId: string;

  constructor(id: string, name: string, price: number, rating: number = 4.8,
    image: string = 'ramen', stock: number = 20, soldOut: boolean = false,
    isNew: boolean = false, category: string = '面食', description: string = '',
    tags: string[] = [], shopId: string = 's1') {
    this.id = id;
    this.name = name;
    this.price = price;
    this.rating = rating;
    this.image = image;
    this.stock = stock;
    this.soldOut = soldOut;
    this.isNew = isNew;
    this.category = category;
    this.description = description;
    this.tags = tags;
    this.shopId = shopId;
  }
}

// V8.0 购物车条目：同一道菜、不同规格拆分为不同条目，key 用于 ForEach 稳定复用。
export class CartItem {
  key: string;
  dishId: string;
  name: string;
  image: string;
  unitPrice: number;
  quantity: number;
  spec: string;

  constructor(key: string, dishId: string, name: string, image: string,
    unitPrice: number, quantity: number, spec: string) {
    this.key = key;
    this.dishId = dishId;
    this.name = name;
    this.image = image;
    this.unitPrice = unitPrice;
    this.quantity = quantity;
    this.spec = spec;
  }
}

// 评价：接口返回结构与 rawfile/reviews.json 的兜底结构完全一致。
export class ReviewModel {
  id: string;
  dishId: string;
  author: string;
  rating: number;
  content: string;
  time: string;

  constructor(id: string, dishId: string, author: string, rating: number,
    content: string, time: string) {
    this.id = id;
    this.dishId = dishId;
    this.author = author;
    this.rating = rating;
    this.content = content;
    this.time = time;
  }
}

// rcp 提交订单时的订单行。
export class OrderLine {
  dishId: string;
  name: string;
  unitPrice: number;
  quantity: number;
  spec: string;

  constructor(dishId: string, name: string, unitPrice: number, quantity: number, spec: string) {
    this.dishId = dishId;
    this.name = name;
    this.unitPrice = unitPrice;
    this.quantity = quantity;
    this.spec = spec;
  }
}

// 订单请求体；createdAt 由客户端生成，服务端会再次生成订单号与时间。
export class OrderRequest {
  items: OrderLine[];
  total: number;
  address: string;
  remark: string;
  createdAt: string;

  constructor(items: OrderLine[], total: number, address: string, remark: string) {
    this.items = items;
    this.total = total;
    this.address = address;
    this.remark = remark;
    this.createdAt = new Date().toISOString();
  }
}

import { CommentModel } from '../common/DataModels';
import { StarRating } from './StarRating';
import { Theme } from '../common/Theme';

// 7.3.5 @Require：评论组件必须传入评论对象，否则编译期报错
// 7.3.6 @Track：只订阅 author / rating 两个高频展示字段
@Component
export struct CommentCard {
  @Require @Prop comment: CommentModel;
  @Prop night: boolean = false;
  @Prop avatarTint: string = '#FFFFEDE4';

  build() {
    Row({ space: 10 }) {
      Column() {
        Text(this.comment.author.substring(0, 1))
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor(Theme.primary())
      }
      .width(36)
      .height(36)
      .borderRadius(18)
      .backgroundColor(this.avatarTint)
      .justifyContent(FlexAlign.Center)

      Text(this.comment.author)
        .fontSize(15)
        .fontWeight(FontWeight.Medium)
        .fontColor(Theme.text(this.night))
      Blank()
      StarRating({ rating: this.comment.rating, night: this.night })
    }
    .width('100%')
  }
}

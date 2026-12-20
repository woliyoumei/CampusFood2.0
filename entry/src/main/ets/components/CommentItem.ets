import { CommentModel } from '../common/DataModels';
import { CommentCard } from './CommentCard';
import { ReplyGroup } from './ReplyGroup';
import { Theme } from '../common/Theme';

// 7.3.4 @ObjectLink：评论对象内部 likes / content 变化实时刷新，
// 并把嵌套 reply 继续传给 ReplyGroup，最深一层用 @Consume 同步昵称
// 7.3.5 必传校验由 CommentCard 的 @Require @Prop comment 完成（@ObjectLink 不可再叠加装饰器）
@Component
export struct CommentItem {
  @ObjectLink comment: CommentModel;
  @Consume('likeKey') likeCount: number;
  @Prop night: boolean = false;

  build() {
    Column({ space: 10 }) {
      CommentCard({ comment: this.comment, night: this.night, avatarTint: Theme.avatarTint(this.comment.id.length) })
      Text(this.comment.content)
        .fontSize(14)
        .fontColor(Theme.text(this.night))
        .lineHeight(21)
        .width('100%')
      Row({ space: 10 }) {
        Text('👍 ' + this.comment.likes.toString())
          .fontSize(13)
          .fontColor(Theme.primary())
        Blank()
        Button('点赞')
          .fontSize(12)
          .height(28)
          .padding({ left: 14, right: 14 })
          .backgroundColor(Theme.primarySoft(this.night))
          .fontColor(Theme.primary())
          .borderRadius(14)
          .onClick(() => {
            this.comment.likes += 1;
            this.likeCount += 1;
          })
      }
      .width('100%')
      ReplyGroup({ reply: this.comment.reply, night: this.night })
    }
    .width('100%')
    .padding(14)
    .backgroundColor(Theme.card(this.night))
    .borderRadius(14)
    .border({ width: 1, color: Theme.divider(this.night) })
    .shadow({ radius: 10, color: '#12000000', offsetX: 0, offsetY: 3 })
    .margin({ bottom: 12 })
  }
}

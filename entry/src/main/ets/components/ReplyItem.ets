import { ReplyInfo } from '../common/DataModels';
import { Theme } from '../common/Theme';

// 最深层级昵称同步：
// @Consume('nickKey') 接收评论页 @Provide 的登录昵称，跨 CommentItem/ReplyGroup 两层到达回复项；
// @ObjectLink 把嵌套 ReplyInfo 的点赞双向写回 CommentModel.reply。
@Component
export struct ReplyItem {
  @ObjectLink reply: ReplyInfo;
  @Consume('nickKey') nickname: string;
  @Consume('likeKey') likeCount: number;
  @Prop night: boolean = false;

  build() {
    Column({ space: 8 }) {
      Row({ space: 6 }) {
        Text('↳')
          .fontSize(13)
          .fontColor(Theme.primary())
        Text(this.reply.text + (this.reply.liked ? ' · 已深层点赞' : ''))
          .fontSize(12)
          .fontColor(Theme.secondary(this.night))
          .layoutWeight(1)
      }
      .width('100%')

      Row({ space: 8 }) {
        Text('回复者 ' + this.nickname + ' ｜ 全页赞 ' + this.likeCount.toString())
          .fontSize(11)
          .fontColor(Theme.secondary(this.night))
          .layoutWeight(1)
        Button(this.reply.liked ? '已深赞' : '深层点赞')
          .fontSize(11)
          .height(26)
          .padding({ left: 10, right: 10 })
          .backgroundColor(this.reply.liked ? Theme.primary() : Theme.primarySoft(this.night))
          .fontColor(this.reply.liked ? Theme.onPrimary() : Theme.primary())
          .borderRadius(13)
          .onClick(() => {
            this.reply.liked = !this.reply.liked;
            this.likeCount += this.reply.liked ? 1 : -1;
          })
      }
      .width('100%')
    }
    .width('100%')
    .padding(10)
    .backgroundColor(Theme.softCard(this.night))
    .borderRadius(10)
    .margin({ top: 10 })
  }
}

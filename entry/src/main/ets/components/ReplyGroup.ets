import { ReplyInfo } from '../common/DataModels';
import { ReplyItem } from './ReplyItem';

// 中间层：继续用 @ObjectLink 持有同一个嵌套对象，把双向绑定传到最深一层
@Component
export struct ReplyGroup {
  @ObjectLink reply: ReplyInfo;
  @Prop night: boolean = false;

  build() {
    Column() {
      ReplyItem({ reply: this.reply, night: this.night })
    }
    .width('100%')
  }
}

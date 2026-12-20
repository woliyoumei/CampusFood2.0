import { router } from '@kit.ArkUI';
import { CommentModel } from '../common/DataModels';
import { DataRepository } from '../common/DataRepository';
import { Theme } from '../common/Theme';
import { Logger } from '../common/Logger';
import { KEY_COMMENT_COUNT, KEY_LIKE_COUNT } from '../common/Constants';
import { CommentItem } from '../components/CommentItem';

let sharedStorage: LocalStorage = LocalStorage.getShared();

@Entry(sharedStorage)
@Component
struct CommentPage {
  // 7.3.3 @Provide：昵称与点赞总数跨 CommentItem / ReplyGroup / ReplyItem 三层同步
  // 7.3.3 @Provide：昵称与点赞总数跨 CommentItem / ReplyGroup / ReplyItem 三层同步
  @Provide('nickKey') nickname: string = '我';
  @Provide('likeKey') @Watch('onLikeChanged') likeCount: number = 0;
  @StorageLink('nightMode') nightMode: boolean = false;
  @StorageLink('commentCount') commentCount: number = 0;
  @State comments: CommentModel[] = [];
  @State draft: string = '';
  @State likeTip: string = '';
  @State loadTip: string = '';

  // 7.1.1 aboutToAppear：评论数据只在进入页面时加载一次
  aboutToAppear(): void {
    this.comments = DataRepository.comments();
    AppStorage.setOrCreate(KEY_COMMENT_COUNT, this.comments.length);
    this.loadTip = '评论数据已加载 ' + this.comments.length + ' 条';
    Logger.info('CommentPage aboutToAppear：加载评论');
  }

  // 7.1.1 onPageShow：每次回到本页刷新评论总数
  onPageShow(): void {
    this.commentCount = this.comments.length;
    AppStorage.setOrCreate(KEY_COMMENT_COUNT, this.commentCount);
    Logger.info('CommentPage onPageShow：刷新评论总数=' + this.commentCount);
  }

  // 7.1.1 onDidBuild：首屏渲染完成埋点
  onDidBuild(): void {
    Logger.info('CommentPage onDidBuild：页面渲染埋点');
  }

  // 7.1.1 onBackPress：有未提交草稿时拦截返回
  onBackPress(): boolean {
    if (this.draft.trim().length > 0) {
      AlertDialog.show({
        title: '草稿未提交',
        message: '当前还有未提交的评论，确定要离开吗？',
        autoCancel: false,
        primaryButton: {
          value: '放弃草稿',
          action: () => {
            this.draft = '';
            router.back();
          }
        },
        secondaryButton: {
          value: '继续编辑',
          action: () => {
            Logger.info('CommentPage 继续编辑草稿');
          }
        }
      });
      return true;
    }
    return false;
  }

  // 7.5 @Watch：点赞数变化触发提示并同步到全局
  onLikeChanged(): void {
    this.likeTip = '点赞数已更新为 ' + this.likeCount.toString();
    AppStorage.setOrCreate(KEY_LIKE_COUNT, this.likeCount);
    Logger.info('CommentPage @Watch 点赞变化=' + this.likeCount);
  }

  // 7.3.3 换个号：只改 @Provide 的昵称，最深一层 ReplyItem 的 @Consume 会同步刷新
  private switchAccount(): void {
    this.nickname = this.nickname === '我' ? '同学B' : '我';
    Logger.info('CommentPage 换号 → 登录昵称=' + this.nickname + '，@Consume 跨层同步');
  }

  private submit(): void {
    if (this.draft.trim().length === 0) {
      return;
    }
    const id: string = 'c' + (this.comments.length + 1).toString();
    this.comments.unshift(new CommentModel(id, '我', 5, this.draft.trim(), 0));
    this.draft = '';
    this.commentCount = this.comments.length;
    AppStorage.setOrCreate(KEY_COMMENT_COUNT, this.commentCount);
  }

  build() {
    Column() {
      // ---------- 标题栏 ----------
      Row({ space: 12 }) {
        Text('‹')
          .fontSize(28)
          .fontColor(Theme.text(this.nightMode))
          .onClick(() => router.back())
        Column({ space: 2 }) {
          Text('评论列表')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor(Theme.text(this.nightMode))
          Text(this.loadTip + ' ｜ 共 ' + this.commentCount.toString() + ' 条')
            .fontSize(11)
            .fontColor(Theme.secondary(this.nightMode))
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
        Column({ space: 2 }) {
          Text('👤 ' + this.nickname)
            .fontSize(11)
            .fontColor(Theme.primary())
          Text('换个号')
            .fontSize(11)
            .fontColor(Theme.primary())
            .border({ width: 1, color: Theme.primary() })
            .borderRadius(10)
            .padding({ left: 8, right: 8, top: 2, bottom: 2 })
            .onClick(() => this.switchAccount())
        }
        .alignItems(HorizontalAlign.End)
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 18, bottom: 12 })

      if (this.likeTip.length > 0) {
        Row({ space: 6 }) {
          Text('👍')
            .fontSize(13)
          Text(this.likeTip)
            .fontSize(12)
            .fontColor(Theme.primary())
        }
        .width('92%')
        .padding({ left: 12, right: 12, top: 8, bottom: 8 })
        .backgroundColor(Theme.primarySoft(this.nightMode))
        .borderRadius(10)
        .margin({ bottom: 8 })
      }

      Text('↓ 下滑查看全部 ' + this.comments.length + ' 条评论（含深层回复）')
        .fontSize(11)
        .fontColor(Theme.primary())
        .width('92%')
        .margin({ top: 2, bottom: 6 })

      Scroll() {
        Column() {
          ForEach(this.comments, (item: CommentModel) => {
            CommentItem({ comment: item, night: this.nightMode })
          }, (item: CommentModel): string => item.id)

          Column({ space: 8 }) {
            Text('本模块知识点')
              .fontSize(15)
              .fontWeight(FontWeight.Bold)
              .fontColor(Theme.text(this.nightMode))
            Text('· aboutToAppear 加载一次 / onPageShow 刷新总数')
              .fontSize(12).fontColor(Theme.secondary(this.nightMode)).width('100%')
            Text('· onDidBuild 埋点 / onBackPress 草稿拦截')
              .fontSize(12).fontColor(Theme.secondary(this.nightMode)).width('100%')
            Text('· @Observed + @ObjectLink 评论内部属性实时刷新')
              .fontSize(12).fontColor(Theme.secondary(this.nightMode)).width('100%')
            Text('· @Provide + @Consume 昵称跨层到最深回复项')
              .fontSize(12).fontColor(Theme.secondary(this.nightMode)).width('100%')
            Text('· @Require 必传评论对象 / 星级 @Prop 只读')
              .fontSize(12).fontColor(Theme.secondary(this.nightMode)).width('100%')
          }
          .width('100%')
          .padding(16)
          .backgroundColor(Theme.softCard(this.nightMode))
          .borderRadius(14)
          .margin({ top: 4, bottom: 8 })
          Text('—— 已经到底啦 ——')
            .fontSize(11)
            .fontColor(Theme.secondary(this.nightMode))
            .margin({ bottom: 16 })
        }
        .width('100%')
      }
      .layoutWeight(1)
      .width('92%')
      .scrollBar(BarState.On)
      .edgeEffect(EdgeEffect.Spring)

      // ---------- 中文快捷短语：预览器打不出中文时点一下填入草稿 ----------
      Row({ space: 8 }) {
        Text('快捷评论：')
          .fontSize(11)
          .fontColor(Theme.secondary(this.nightMode))
        ForEach(['很好吃！', '下次再来', '推荐给大家'], (word: string) => {
          Text(word)
            .fontSize(11)
            .fontColor(Theme.primary())
            .backgroundColor(Theme.primarySoft(this.nightMode))
            .borderRadius(10)
            .padding({ left: 9, right: 9, top: 3, bottom: 3 })
            .onClick(() => {
              this.draft = word;
            })
        }, (word: string): string => word)
      }
      .width('92%')
      .margin({ bottom: 6 })

      // ---------- 输入栏 ----------
      Row({ space: 10 }) {
        TextInput({ placeholder: '写点什么……', text: this.draft })
          .layoutWeight(1)
          .height(42)
          // 默认为 Normal 类型支持中文；预览器打不出中文时点上方快捷短语
          .backgroundColor(Theme.softCard(this.nightMode))
          .fontColor(Theme.text(this.nightMode))
          .placeholderColor(Theme.placeholder(this.nightMode))
          .borderRadius(21)
          .padding({ left: 16, right: 16 })
          .onChange((value: string) => {
            this.draft = value;
          })
        Button('发送')
          .fontSize(14)
          .height(42)
          .padding({ left: 18, right: 18 })
          .backgroundColor(Theme.primary())
          .fontColor(Theme.onPrimary())
          .borderRadius(21)
          .onClick(() => this.submit())
      }
      .width('92%')
      .padding({ top: 12, bottom: 18 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Theme.background(this.nightMode))
  }
}

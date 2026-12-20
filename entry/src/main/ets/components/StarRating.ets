import { Theme } from '../common/Theme';

// 7.3.1 @Prop：星级只读展示，子组件不能改回父组件
@Component
export struct StarRating {
  @Require @Prop rating: number;
  @Prop night: boolean = false;

  build() {
    Row({ space: 1 }) {
      ForEach([1, 2, 3, 4, 5], (star: number) => {
        Text(star <= Math.round(this.rating) ? '★' : '☆')
          .fontSize(15)
          .fontColor(star <= Math.round(this.rating) ? Theme.warning() : Theme.divider(this.night))
      }, (star: number): string => star.toString())
      Text(this.rating.toFixed(1))
        .fontSize(13)
        .fontWeight(FontWeight.Medium)
        .fontColor(Theme.secondary(this.night))
        .margin({ left: 5 })
    }
  }
}

/**
 * 空状态占位组件
 */
@Component
export struct EmptyState {
  @Prop icon: string = '📝';
  @Prop message: string = '暂无数据';

  build() {
    Column() {
      Text(this.icon)
        .fontSize(64)
        .margin({ bottom: 16 })

      Text(this.message)
        .fontSize(15)
        .fontColor('#999999')
        .textAlign(TextAlign.Center)
    }
    .width('100%')
    .height('60%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }
}

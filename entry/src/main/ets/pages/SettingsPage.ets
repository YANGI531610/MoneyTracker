import { router } from '@kit.ArkUI';

@Component
export struct SettingsPage {
  build() {
    Column() {
      Text('设置')
        .fontSize(18)
        .fontWeight(600)
        .fontColor('#333333')
        .width('100%')
        .padding({ left: 16, top: 16, bottom: 12 })
        .backgroundColor(Color.White)

      // 分类管理
      Row() {
        Text('📂')
          .fontSize(22)
          .margin({ right: 12 })

        Column() {
          Text('分类管理')
            .fontSize(15)
            .fontColor('#333333')
          Text('管理支出和收入分类')
            .fontSize(12)
            .fontColor('#999999')
            .margin({ top: 2 })
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        Text('›')
          .fontSize(20)
          .fontColor('#CCCCCC')
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 14, bottom: 14 })
      .backgroundColor(Color.White)
      .borderRadius(10)
      .margin({ top: 8, left: 16, right: 16 })
      .onClick(() => {
        router.pushUrl({ url: 'pages/CategoryManagePage' });
      })

      // 关于
      Row() {
        Text('ℹ️')
          .fontSize(22)
          .margin({ right: 12 })

        Column() {
          Text('关于')
            .fontSize(15)
            .fontColor('#333333')
          Text('语音记账 v1.0.0')
            .fontSize(12)
            .fontColor('#999999')
            .margin({ top: 2 })
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        Text('›')
          .fontSize(20)
          .fontColor('#CCCCCC')
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 14, bottom: 14 })
      .backgroundColor(Color.White)
      .borderRadius(10)
      .margin({ top: 1, left: 16, right: 16 })

      Blank()
      Text('语音记账 v1.0.0')
        .fontSize(12)
        .fontColor('#CCCCCC')
        .margin({ bottom: 20 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }
}

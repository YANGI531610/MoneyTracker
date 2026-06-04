import { router } from '@kit.ArkUI';

/**
 * 设置页
 */
@Component
export struct SettingsPage {
  build() {
    Column() {
      // 标题
      Text('设置')
        .fontSize(18)
        .fontWeight(600)
        .fontColor('#333333')
        .width('100%')
        .padding({ left: 16, top: 16, bottom: 12 })
        .backgroundColor(Color.White)

      // 功能列表
      List({ space: 0 }) {
        // 分类管理
        ListItem() {
          this.settingItem('📂', '分类管理', '管理支出和收入分类', () => {
            router.pushUrl({
              url: 'pages/CategoryManagePage'
            });
          })
        }

        Divider().color('#F5F5F5').margin({ left: 56 })

        // 关于
        ListItem() {
          this.settingItem('ℹ️', '关于', '语音记账 v1.0.0')
        }
      }
      .width('100%')
      .backgroundColor(Color.White)
      .borderRadius(10)
      .margin({ top: 8, left: 16, right: 16 })

      // 底部信息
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

  @Builder
  settingItem(icon: string, title: string, desc: string, onClick?: () => void) {
    Row() {
      Text(icon)
        .fontSize(22)
        .margin({ right: 12 })

      Column() {
        Text(title)
          .fontSize(15)
          .fontColor('#333333')
        Text(desc)
          .fontSize(12)
          .fontColor('#999999')
          .margin({ top: 2 })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      if (onClick) {
        Text('›')
          .fontSize(20)
          .fontColor('#CCCCCC')
      }
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 14, bottom: 14 })
    .onClick(() => {
      if (onClick) onClick();
    })
  }
}

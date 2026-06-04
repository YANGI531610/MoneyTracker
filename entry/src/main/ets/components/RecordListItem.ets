import { RecordWithCategory } from '../model/Record';
import { RecordType } from '../model/RecordType';

/**
 * 账单列表项组件
 * 支持左滑删除
 */
@Component
export struct RecordListItem {
  @Prop record: RecordWithCategory;
  onTap?: () => void;
  onDelete?: () => void;

  // 格式化日期为 MM-DD
  private formatDate(timestamp: number): string {
    const date = new Date(timestamp);
    const month = (date.getMonth() + 1).toString().padStart(2, '0');
    const day = date.getDate().toString().padStart(2, '0');
    return `${month}-${day}`;
  }

  // 格式化金额
  private formatAmount(amount: number, type: RecordType): string {
    const prefix = type === RecordType.INCOME ? '+' : '-';
    return `${prefix}${amount.toFixed(2)}`;
  }

  build() {
    ListItem() {
      Row() {
        // 左侧：分类图标
        Column() {
          Text(this.record.categoryIcon || '📋')
            .fontSize(24)
            .textAlign(TextAlign.Center)
        }
        .width(44)
        .height(44)
        .borderRadius(22)
        .backgroundColor(this.record.categoryColor + '20')
        .justifyContent(FlexAlign.Center)
        .margin({ right: 12 })

        // 中间：分类名 + 日期/备注
        Column() {
          Text(this.record.categoryName)
            .fontSize(15)
            .fontWeight(500)
            .fontColor('#333333')

          Row() {
            Text(this.formatDate(this.record.recordDate))
              .fontSize(12)
              .fontColor('#999999')

            if (this.record.note) {
              Text(this.record.note)
                .fontSize(12)
                .fontColor('#666666')
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
                .margin({ left: 8 })
            }
          }
          .margin({ top: 2 })
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        // 右侧：金额
        Text(this.formatAmount(this.record.amount, this.record.type))
          .fontSize(17)
          .fontWeight(700)
          .fontColor(this.record.type === RecordType.INCOME ? '#4CAF50' : '#FF5252')
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 12, bottom: 12 })
      .backgroundColor(Color.White)
      .borderRadius(10)
      .onClick(() => {
        if (this.onTap) this.onTap();
      })
      .gesture(
        // 长按删除
        LongPressGesture({ repeat: false, duration: 800 })
          .onAction(() => {
            if (this.onDelete) this.onDelete();
          })
      )
    }
  }
}

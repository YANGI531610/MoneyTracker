/**
 * 月份选择器组件
 * 左右箭头切换月份，点击中间文字可选择日期
 */
@Component
export struct MonthSelector {
  @Link currentMonth: string; // 格式: "2026-06"
  onChange?: (month: string) => void;

  // 格式化显示 "2026年6月"
  private get displayText(): string {
    const [year, month] = this.currentMonth.split('-');
    return `${year}年${parseInt(month)}月`;
  }

  // 切换到上一月
  private goPrevMonth(): void {
    const [year, month] = this.currentMonth.split('-').map(Number);
    const date = new Date(year, month - 2, 1); // month-2 = 上个月（因为 Date 月份从0开始）
    this.currentMonth = this.formatMonth(date);
    this.notifyChange();
  }

  // 切换到下一月
  private goNextMonth(): void {
    const [year, month] = this.currentMonth.split('-').map(Number);
    const date = new Date(year, month, 1); // month = 下个月（因为 Date 月份从0开始）
    this.currentMonth = this.formatMonth(date);
    this.notifyChange();
  }

  private formatMonth(date: Date): string {
    const y = date.getFullYear();
    const m = (date.getMonth() + 1).toString().padStart(2, '0');
    return `${y}-${m}`;
  }

  private notifyChange(): void {
    if (this.onChange) {
      this.onChange(this.currentMonth);
    }
  }

  build() {
    Row() {
      // 左箭头
      Text('◀')
        .fontSize(14)
        .fontColor('#666666')
        .padding(8)
        .onClick(() => this.goPrevMonth())

      // 月份文字
      Text(this.displayText)
        .fontSize(17)
        .fontWeight(600)
        .fontColor('#333333')
        .layoutWeight(1)
        .textAlign(TextAlign.Center)

      // 右箭头
      Text('▶')
        .fontSize(14)
        .fontColor('#666666')
        .padding(8)
        .onClick(() => this.goNextMonth())
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 8, bottom: 8 })
    .backgroundColor(Color.White)
  }
}

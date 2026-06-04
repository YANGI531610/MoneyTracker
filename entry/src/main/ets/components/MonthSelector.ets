@Component
export struct MonthSelector {
  @Link currentMonth: string;
  onChange?: (month: string) => void;

  private getDisplayText(): string {
    const parts = this.currentMonth.split('-');
    const year = parts[0];
    const monthNum = parseInt(parts[1]);
    return year + '年' + monthNum + '月';
  }

  private goPrevMonth(): void {
    const parts = this.currentMonth.split('-');
    const yearNum = parseInt(parts[0]);
    const monthNum = parseInt(parts[1]);
    const date = new Date(yearNum, monthNum - 2, 1);
    this.currentMonth = this.formatMonth(date);
    if (this.onChange) {
      this.onChange(this.currentMonth);
    }
  }

  private goNextMonth(): void {
    const parts = this.currentMonth.split('-');
    const yearNum = parseInt(parts[0]);
    const monthNum = parseInt(parts[1]);
    const date = new Date(yearNum, monthNum, 1);
    this.currentMonth = this.formatMonth(date);
    if (this.onChange) {
      this.onChange(this.currentMonth);
    }
  }

  private formatMonth(date: Date): string {
    const y = date.getFullYear();
    const m = (date.getMonth() + 1).toString().padStart(2, '0');
    return y + '-' + m;
  }

  build() {
    Row() {
      Text('◀')
        .fontSize(14)
        .fontColor('#666666')
        .padding(8)
        .onClick(() => { this.goPrevMonth(); })

      Text(this.getDisplayText())
        .fontSize(17)
        .fontWeight(600)
        .fontColor('#333333')
        .layoutWeight(1)
        .textAlign(TextAlign.Center)

      Text('▶')
        .fontSize(14)
        .fontColor('#666666')
        .padding(8)
        .onClick(() => { this.goNextMonth(); })
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 8, bottom: 8 })
    .backgroundColor(Color.White)
  }
}

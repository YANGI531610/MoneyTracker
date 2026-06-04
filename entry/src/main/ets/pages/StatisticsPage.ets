import { StatisticsService, MonthSummary, PieSlice } from '../service/StatisticsService';
import { RecordType } from '../model/RecordType';
import { MonthSelector } from '../components/MonthSelector';
import { PieChart } from '../components/PieChart';
import { EmptyState } from '../components/EmptyState';

/**
 * 月度统计页
 */
@Component
export struct StatisticsPage {
  @StorageLink('currentMonth') currentMonth: string = StatisticsPage.getDefaultMonth();
  @StorageLink('recordsNeedRefresh') @Watch('onRefresh') recordsRefreshFlag: number = 0;
  @State summary: MonthSummary = StatisticsPage.emptySummary();
  @State isLoading: boolean = false;
  @State showExpense: boolean = true; // true=显示支出统计, false=显示收入统计

  static getDefaultMonth(): string {
    const now = new Date();
    const y = now.getFullYear();
    const m = (now.getMonth() + 1).toString().padStart(2, '0');
    return `${y}-${m}`;
  }

  static emptySummary(): MonthSummary {
    return {
      totalIncome: 0,
      totalExpense: 0,
      balance: 0,
      expenseSlices: [],
      incomeSlices: []
    };
  }

  async aboutToAppear(): Promise<void> {
    await this.loadStatistics();
  }

  @Watch('onMonthChange')
  async onMonthChange(): Promise<void> {
    await this.loadStatistics();
  }

  onRefresh(): void {
    this.loadStatistics();
  }

  private async loadStatistics(): Promise<void> {
    this.isLoading = true;
    try {
      this.summary = await StatisticsService.getMonthSummary(this.currentMonth);
    } catch (err) {
      console.error('StatisticsPage loadStatistics error:', JSON.stringify(err));
    } finally {
      this.isLoading = false;
    }
  }

  build() {
    Column() {
      // 月份选择器
      MonthSelector({ currentMonth: $currentMonth })

      if (this.isLoading) {
        LoadingProgress()
          .width(40)
          .height(40)
          .margin({ top: 100 })
      } else {
        Scroll() {
          Column() {
            // 收支概览卡片
            this.summaryCards()

            // 类型切换标签
            Row() {
              Button('支出统计')
                .fontSize(14)
                .fontWeight(this.showExpense ? 600 : 400)
                .fontColor(this.showExpense ? Color.White : '#666666')
                .backgroundColor(this.showExpense ? '#FF5252' : '#F5F5F5')
                .borderRadius(20)
                .height(36)
                .onClick(() => { this.showExpense = true; })

              Button('收入统计')
                .fontSize(14)
                .fontWeight(this.showExpense ? 400 : 600)
                .fontColor(this.showExpense ? '#666666' : Color.White)
                .backgroundColor(this.showExpense ? '#F5F5F5' : '#4CAF50')
                .borderRadius(20)
                .height(36)
                .margin({ left: 12 })
                .onClick(() => { this.showExpense = false; })
            }
            .width('100%')
            .justifyContent(FlexAlign.Center)
            .margin({ top: 16, bottom: 8 })

            // 饼图
            if (this.showExpense) {
              if (this.summary.expenseSlices.length === 0) {
                EmptyState({ icon: '📊', message: '本月暂无支出' })
              } else {
                PieChart({
                  slices: this.summary.expenseSlices,
                  centerText: `¥${this.summary.totalExpense.toFixed(0)}`,
                  title: '支出分类占比'
                })
              }
            } else {
              if (this.summary.incomeSlices.length === 0) {
                EmptyState({ icon: '📊', message: '本月暂无收入' })
              } else {
                PieChart({
                  slices: this.summary.incomeSlices,
                  centerText: `¥${this.summary.totalIncome.toFixed(0)}`,
                  title: '收入分类占比'
                })
              }
            }
          }
          .width('100%')
          .padding({ left: 16, right: 16, bottom: 20 })
          .alignItems(HorizontalAlign.Center)
        }
        .width('100%')
        .layoutWeight(1)
        .scrollable(ScrollDirection.Vertical)
        .edgeEffect(EdgeEffect.Spring)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }

  @Builder
  summaryCards() {
    Row() {
      // 收入
      Column() {
        Text('收入')
          .fontSize(12)
          .fontColor('#999999')
        Text(`¥${this.summary.totalIncome.toFixed(2)}`)
          .fontSize(20)
          .fontWeight(700)
          .fontColor('#4CAF50')
          .margin({ top: 2 })
      }
      .layoutWeight(1)

      Divider().vertical(true).height(36).color('#EEEEEE')

      // 支出
      Column() {
        Text('支出')
          .fontSize(12)
          .fontColor('#999999')
        Text(`¥${this.summary.totalExpense.toFixed(2)}`)
          .fontSize(20)
          .fontWeight(700)
          .fontColor('#FF5252')
          .margin({ top: 2 })
      }
      .layoutWeight(1)

      Divider().vertical(true).height(36).color('#EEEEEE')

      // 结余
      Column() {
        Text('结余')
          .fontSize(12)
          .fontColor('#999999')
        Text(`¥${this.summary.balance.toFixed(2)}`)
          .fontSize(20)
          .fontWeight(700)
          .fontColor(this.summary.balance >= 0 ? '#333333' : '#FF5252')
          .margin({ top: 2 })
      }
      .layoutWeight(1)
    }
    .width('100%')
    .padding({ top: 14, bottom: 14, left: 16, right: 16 })
    .backgroundColor(Color.White)
    .borderRadius(10)
    .margin({ top: 8, bottom: 8 })
  }
}

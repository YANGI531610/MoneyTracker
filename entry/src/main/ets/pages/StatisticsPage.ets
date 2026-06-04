import { StatisticsService, MonthSummary, PieSlice } from '../service/StatisticsService';
import { MonthSelector } from '../components/MonthSelector';
import { PieChart } from '../components/PieChart';
import { EmptyState } from '../components/EmptyState';

@Component
export struct StatisticsPage {
  @StorageLink('currentMonth') currentMonth: string = StatisticsPage.getDefaultMonth();
  @StorageLink('recordsNeedRefresh') recordsRefreshFlag: number = 0;
  @State summary: MonthSummary = StatisticsPage.emptySummary();
  @State isLoading: boolean = false;
  @State showExpense: boolean = true;

  static getDefaultMonth(): string {
    const now = new Date();
    const y = now.getFullYear();
    const m = (now.getMonth() + 1).toString().padStart(2, '0');
    return y + '-' + m;
  }

  static emptySummary(): MonthSummary {
    const empty: MonthSummary = {
      totalIncome: 0,
      totalExpense: 0,
      balance: 0,
      expenseSlices: [],
      incomeSlices: []
    };
    return empty;
  }

  async aboutToAppear(): Promise<void> {
    await this.loadStatistics();
  }

  onPageShow(): void {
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
      MonthSelector({ currentMonth: $currentMonth })

      if (this.isLoading) {
        LoadingProgress()
          .width(40)
          .height(40)
          .margin({ top: 100 })
      } else {
        Scroll() {
          Column() {
            this.summaryCards()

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

            if (this.showExpense) {
              if (this.summary.expenseSlices.length === 0) {
                EmptyState({ icon: '📊', message: '本月暂无支出' })
              } else {
                PieChart({
                  slices: this.summary.expenseSlices,
                  centerText: '¥' + this.summary.totalExpense.toFixed(0),
                  title: '支出分类占比'
                })
              }
            } else {
              if (this.summary.incomeSlices.length === 0) {
                EmptyState({ icon: '📊', message: '本月暂无收入' })
              } else {
                PieChart({
                  slices: this.summary.incomeSlices,
                  centerText: '¥' + this.summary.totalIncome.toFixed(0),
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
      Column() {
        Text('收入')
          .fontSize(12)
          .fontColor('#999999')
        Text('¥' + this.summary.totalIncome.toFixed(2))
          .fontSize(20)
          .fontWeight(700)
          .fontColor('#4CAF50')
          .margin({ top: 2 })
      }
      .layoutWeight(1)

      Divider().vertical(true).height(36).color('#EEEEEE')

      Column() {
        Text('支出')
          .fontSize(12)
          .fontColor('#999999')
        Text('¥' + this.summary.totalExpense.toFixed(2))
          .fontSize(20)
          .fontWeight(700)
          .fontColor('#FF5252')
          .margin({ top: 2 })
      }
      .layoutWeight(1)

      Divider().vertical(true).height(36).color('#EEEEEE')

      Column() {
        Text('结余')
          .fontSize(12)
          .fontColor('#999999')
        Text('¥' + this.summary.balance.toFixed(2))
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

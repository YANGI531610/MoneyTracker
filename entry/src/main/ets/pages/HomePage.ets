import { RecordService } from '../service/RecordService';
import { RecordWithCategory } from '../model/Record';
import { RecordType } from '../model/RecordType';
import { MonthSelector } from '../components/MonthSelector';
import { RecordListItem } from '../components/RecordListItem';
import { EmptyState } from '../components/EmptyState';
import { router } from '@kit.ArkUI';

/**
 * 账单列表页
 */
@Component
export struct HomePage {
  @State records: RecordWithCategory[] = [];
  @StorageLink('currentMonth') currentMonth: string = HomePage.getDefaultMonth();
  @StorageLink('recordsNeedRefresh') @Watch('onRefreshFlagChange') recordsRefreshFlag: number = 0;
  @State totalIncome: number = 0;
  @State totalExpense: number = 0;
  @State isLoading: boolean = false;

  static getDefaultMonth(): string {
    const now = new Date();
    const y = now.getFullYear();
    const m = (now.getMonth() + 1).toString().padStart(2, '0');
    return `${y}-${m}`;
  }

  async aboutToAppear(): Promise<void> {
    await this.loadRecords();
  }

  async onPageShow(): Promise<void> {
    await this.loadRecords();
  }

  // 当月份切换时重新加载
  @Watch('onMonthChange')
  async onMonthChange(): Promise<void> {
    await this.loadRecords();
  }

  onRefreshFlagChange(): void {
    this.loadRecords();
  }

  private async loadRecords(): Promise<void> {
    this.isLoading = true;
    try {
      const result = await RecordService.queryByMonth(this.currentMonth);
      this.records = result.records;
      this.totalIncome = result.totalIncome;
      this.totalExpense = result.totalExpense;
    } catch (err) {
      console.error('HomePage loadRecords error:', JSON.stringify(err));
    } finally {
      this.isLoading = false;
    }
  }

  private async deleteRecord(id: number): Promise<void> {
    try {
      await RecordService.deleteRecord(id);
      // 触发全局刷新
      AppStorage.setOrCreate('recordsNeedRefresh', Date.now());
    } catch (err) {
      console.error('HomePage deleteRecord error:', JSON.stringify(err));
    }
  }

  // 跳转添加记录页
  private goToAddRecord(): void {
    router.pushUrl({
      url: 'pages/AddRecordPage'
    });
  }

  // 跳转语音记账页
  private goToVoiceRecord(): void {
    router.pushUrl({
      url: 'pages/VoiceRecordPage'
    });
  }

  build() {
    Stack() {
      Column() {
        // 月份选择器
        MonthSelector({ currentMonth: $currentMonth })
          .onChange(() => {
            // 月份变更由 @Watch 处理
          })

        // 月度收支概览卡片
        this.summaryCard()

        // 分割线
        Divider()
          .color('#EEEEEE')
          .margin({ left: 16, right: 16 })

        // 记录列表
        if (this.isLoading) {
          LoadingProgress()
            .width(40)
            .height(40)
            .margin({ top: 100 })
        } else if (this.records.length === 0) {
          EmptyState({
            icon: '📝',
            message: '暂无记录\n点击右下角 + 添加'
          })
        } else {
          List({ space: 8 }) {
            ForEach(this.records, (record: RecordWithCategory) => {
              RecordListItem({
                record: record,
                onTap: () => {
                  // 跳转编辑页
                  AppStorage.setOrCreate('selectedRecordId', record.id);
                  router.pushUrl({
                    url: 'pages/EditRecordPage'
                  });
                },
                onDelete: () => {
                  this.deleteRecord(record.id);
                }
              })
            })
          }
          .width('100%')
          .layoutWeight(1)
          .padding({ left: 16, right: 16, top: 8 })
          .backgroundColor('#F5F5F5')
          .onScrollIndex((first: number) => {
            // 可用于下拉刷新
          })
        }
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#F5F5F5')

      // FAB 悬浮按钮
      Stack() {
        Column() {
          Text('+')
            .fontSize(28)
            .fontWeight(FontWeight.Lighter)
            .fontColor(Color.White)
            .textAlign(TextAlign.Center)
        }
        .width(56)
        .height(56)
        .borderRadius(28)
        .backgroundColor('#4CAF50')
        .shadow({
          radius: 8,
          color: '#4CAF5040',
          offsetY: 4
        })
        .onClick(() => this.goToAddRecord())
        .gesture(
          LongPressGesture({ repeat: false, duration: 500 })
            .onAction(() => {
              this.goToVoiceRecord();
            })
        )
      }
      .width('100%')
      .height('100%')
      .alignContent(Alignment.BottomEnd)
      .padding({ right: 20, bottom: 20 })
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  summaryCard() {
    Row() {
      // 支出
      Column() {
        Text('支出')
          .fontSize(13)
          .fontColor('#999999')
        Text(`¥${this.totalExpense.toFixed(2)}`)
          .fontSize(22)
          .fontWeight(700)
          .fontColor('#FF5252')
          .margin({ top: 4 })
      }
      .layoutWeight(1)

      // 分割线
      Divider()
        .vertical(true)
        .height(40)
        .color('#EEEEEE')

      // 收入
      Column() {
        Text('收入')
          .fontSize(13)
          .fontColor('#999999')
        Text(`¥${this.totalIncome.toFixed(2)}`)
          .fontSize(22)
          .fontWeight(700)
          .fontColor('#4CAF50')
          .margin({ top: 4 })
      }
      .layoutWeight(1)

      // 分割线
      Divider()
        .vertical(true)
        .height(40)
        .color('#EEEEEE')

      // 结余
      Column() {
        Text('结余')
          .fontSize(13)
          .fontColor('#999999')
        Text(`¥${(this.totalIncome - this.totalExpense).toFixed(2)}`)
          .fontSize(22)
          .fontWeight(700)
          .fontColor(this.totalIncome - this.totalExpense >= 0 ? '#333333' : '#FF5252')
          .margin({ top: 4 })
      }
      .layoutWeight(1)
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(10)
    .margin({ left: 16, right: 16, top: 8, bottom: 8 })
  }
}

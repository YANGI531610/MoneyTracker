import { router } from '@kit.ArkUI';
import { RecordType, getRecordTypeLabel } from '../model/RecordType';
import { RecordService } from '../service/RecordService';
import { CategoryPicker } from '../components/CategoryPicker';
import { AmountInput } from '../components/AmountInput';
import { promptAction } from '@kit.ArkUI';

/**
 * 添加记账记录页
 */
@Entry
@Component
struct AddRecordPage {
  @State recordType: RecordType = RecordType.EXPENSE;
  @State amount: string = '';
  @State selectedCategoryId: number = 0;
  @State selectedDate: string = this.getTodayStr();
  @State note: string = '';
  @State isSaving: boolean = false;

  // 预设类型：从路由参数传入，可选
  private presetType: RecordType | null = null;

  aboutToAppear(): void {
    // 尝试获取路由传入的预设类型
    const params = router.getParams() as Record<string, Object>;
    if (params && params['type'] !== undefined) {
      this.recordType = params['type'] as RecordType;
    }
  }

  private getTodayStr(): string {
    const now = new Date();
    const y = now.getFullYear();
    const m = (now.getMonth() + 1).toString().padStart(2, '0');
    const d = now.getDate().toString().padStart(2, '0');
    return `${y}-${m}-${d}`;
  }

  private getAmountValue(): number {
    return parseFloat(this.amount) || 0;
  }

  private getDateTimestamp(): number {
    const [y, m, d] = this.selectedDate.split('-').map(Number);
    return new Date(y, m - 1, d).getTime();
  }

  private async handleSave(): Promise<void> {
    // 校验
    const amount = this.getAmountValue();
    if (amount <= 0) {
      promptAction.showToast({ message: '请输入金额', duration: 2000 });
      return;
    }
    if (this.selectedCategoryId <= 0) {
      promptAction.showToast({ message: '请选择分类', duration: 2000 });
      return;
    }

    this.isSaving = true;
    try {
      await RecordService.addRecord(
        amount,
        this.recordType,
        this.selectedCategoryId,
        this.getDateTimestamp(),
        this.note
      );

      // 触发列表刷新
      AppStorage.setOrCreate('recordsNeedRefresh', Date.now());

      promptAction.showToast({ message: '保存成功', duration: 1500 });
      router.back();
    } catch (err) {
      const error = err as Error;
      promptAction.showToast({ message: error.message || '保存失败', duration: 2000 });
    } finally {
      this.isSaving = false;
    }
  }

  build() {
    Column() {
      // 顶部导航栏
      Row() {
        Text('取消')
          .fontSize(16)
          .fontColor('#666666')
          .onClick(() => router.back())

        Text('记一笔')
          .fontSize(17)
          .fontWeight(600)
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        Text('保存')
          .fontSize(16)
          .fontColor(this.isSaving ? '#CCCCCC' : '#4CAF50')
          .onClick(() => {
            if (!this.isSaving) this.handleSave();
          })
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 12, bottom: 12 })
      .backgroundColor(Color.White)

      Divider().color('#EEEEEE')

      Scroll() {
        Column() {
          // 收入/支出切换
          Row() {
            Button(getRecordTypeLabel(RecordType.EXPENSE))
              .fontSize(15)
              .fontWeight(this.recordType === RecordType.EXPENSE ? 600 : 400)
              .fontColor(this.recordType === RecordType.EXPENSE ? Color.White : '#FF5252')
              .backgroundColor(this.recordType === RecordType.EXPENSE ? '#FF5252' : '#FFF0F0')
              .borderRadius(20)
              .height(38)
              .layoutWeight(1)
              .onClick(() => { this.recordType = RecordType.EXPENSE; })

            Button(getRecordTypeLabel(RecordType.INCOME))
              .fontSize(15)
              .fontWeight(this.recordType === RecordType.INCOME ? 600 : 400)
              .fontColor(this.recordType === RecordType.INCOME ? Color.White : '#4CAF50')
              .backgroundColor(this.recordType === RecordType.INCOME ? '#4CAF50' : '#F0FFF0')
              .borderRadius(20)
              .height(38)
              .layoutWeight(1)
              .margin({ left: 12 })
              .onClick(() => { this.recordType = RecordType.INCOME; })
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 16 })

          // 金额输入
          Column() {
            Row() {
              Text('¥')
                .fontSize(36)
                .fontWeight(FontWeight.Bold)
                .fontColor('#333333')
              AmountInput({ amount: $amount, placeholder: '0.00', fontSize: 36 })
            }
            .justifyContent(FlexAlign.Center)
            .width('100%')
            .padding({ top: 20, bottom: 20 })

            Divider().color('#EEEEEE').width('80%')
          }
          .width('100%')
          .alignItems(HorizontalAlign.Center)

          // 分类选择
          Column() {
            Text('选择分类')
              .fontSize(14)
              .fontColor('#666666')
              .width('100%')
              .padding({ left: 16, top: 16, bottom: 8 })

            CategoryPicker({
              selectedCategoryId: $selectedCategoryId,
              recordType: this.recordType
            })
            .padding({ left: 16, right: 16 })
          }
          .width('100%')

          // 日期选择
          Row() {
            Text('日期')
              .fontSize(15)
              .fontColor('#333333')
            Blank()
            TextInput({ text: this.selectedDate })
              .type(InputType.Normal)
              .fontSize(15)
              .textAlign(TextAlign.End)
              .width(140)
              .backgroundColor(Color.Transparent)
              .border({ width: 0 })
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 20 })
          .onClick(() => {
            // 实际应用中这里应该弹出日期选择器
            // DatePickerDialog 需要更详细的配置
          })

          // 备注
          TextArea({ text: this.note, placeholder: '添加备注...' })
            .fontSize(14)
            .maxLength(200)
            .backgroundColor('#F9F9F9')
            .borderRadius(8)
            .padding(12)
            .margin({ left: 16, right: 16, top: 16 })
            .height(80)
            .onChange((value: string) => {
              this.note = value;
            })
        }
        .width('100%')
      }
      .width('100%')
      .layoutWeight(1)
      .scrollable(ScrollDirection.Vertical)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }
}

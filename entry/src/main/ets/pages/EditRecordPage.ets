import { router } from '@kit.ArkUI';
import { RecordType, getRecordTypeLabel } from '../model/RecordType';
import { RecordService } from '../service/RecordService';
import { Record } from '../model/Record';
import { CategoryPicker } from '../components/CategoryPicker';
import { AmountInput } from '../components/AmountInput';
import { promptAction } from '@kit.ArkUI';

/**
 * 编辑记账记录页
 */
@Entry
@Component
struct EditRecordPage {
  @StorageLink('selectedRecordId') selectedRecordId: number = 0;
  @State recordType: RecordType = RecordType.EXPENSE;
  @State amount: string = '';
  @State selectedCategoryId: number = 0;
  @State selectedDate: string = '';
  @State note: string = '';
  @State isSaving: boolean = false;
  @State isLoading: boolean = true;
  @State showDeleteDialog: boolean = false;

  private recordId: number = 0;

  async aboutToAppear(): Promise<void> {
    this.recordId = this.selectedRecordId;
    await this.loadRecord();
  }

  private async loadRecord(): Promise<void> {
    this.isLoading = true;
    try {
      const record: Record | null = await RecordService.queryById(this.recordId);
      if (record) {
        this.recordType = record.type;
        this.amount = record.amount.toString();
        this.selectedCategoryId = record.categoryId;
        this.note = record.note;
        const date = new Date(record.recordDate);
        const y = date.getFullYear();
        const m = (date.getMonth() + 1).toString().padStart(2, '0');
        const d = date.getDate().toString().padStart(2, '0');
        this.selectedDate = `${y}-${m}-${d}`;
      }
    } catch (err) {
      console.error('EditRecordPage loadRecord error:', JSON.stringify(err));
      promptAction.showToast({ message: '加载记录失败', duration: 2000 });
    } finally {
      this.isLoading = false;
    }
  }

  private getAmountValue(): number {
    return parseFloat(this.amount) || 0;
  }

  private getDateTimestamp(): number {
    const [y, m, d] = this.selectedDate.split('-').map(Number);
    return new Date(y, m - 1, d).getTime();
  }

  private async handleSave(): Promise<void> {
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
      await RecordService.updateRecord(
        this.recordId,
        amount,
        this.recordType,
        this.selectedCategoryId,
        this.getDateTimestamp(),
        this.note
      );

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

  private async handleDelete(): Promise<void> {
    this.showDeleteDialog = false;
    try {
      await RecordService.deleteRecord(this.recordId);
      AppStorage.setOrCreate('recordsNeedRefresh', Date.now());
      promptAction.showToast({ message: '已删除', duration: 1500 });
      router.back();
    } catch (err) {
      const error = err as Error;
      promptAction.showToast({ message: error.message || '删除失败', duration: 2000 });
    }
  }

  build() {
    Stack() {
      if (this.isLoading) {
        LoadingProgress()
          .width(40)
          .height(40)
      } else {
        Column() {
          // 顶部导航栏
          Row() {
            Text('取消')
              .fontSize(16)
              .fontColor('#666666')
              .onClick(() => router.back())

            Text('编辑记录')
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
              // 类型切换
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

              // 日期
              Row() {
                Text('日期')
                  .fontSize(15)
                  .fontColor('#333333')
                Blank()
                Text(this.selectedDate)
                  .fontSize(15)
                  .fontColor('#666666')
              }
              .width('100%')
              .padding({ left: 16, right: 16, top: 20 })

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

              // 删除按钮
              Button('删除记录')
                .fontSize(15)
                .fontColor('#FF5252')
                .backgroundColor('#FFF0F0')
                .borderRadius(8)
                .width('90%')
                .height(44)
                .margin({ top: 30 })
                .onClick(() => {
                  this.showDeleteDialog = true;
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

      // 删除确认对话框
      if (this.showDeleteDialog) {
        Column() {
          Column() {
            Text('确认删除')
              .fontSize(17)
              .fontWeight(600)
              .margin({ top: 20, bottom: 8 })

            Text('确定要删除这条记录吗？删除后不可恢复。')
              .fontSize(14)
              .fontColor('#666666')
              .textAlign(TextAlign.Center)
              .padding({ left: 20, right: 20 })
              .margin({ bottom: 20 })

            Divider().color('#EEEEEE')

            Row() {
              Text('取消')
                .fontSize(16)
                .fontColor('#666666')
                .layoutWeight(1)
                .textAlign(TextAlign.Center)
                .padding({ top: 14, bottom: 14 })
                .onClick(() => { this.showDeleteDialog = false; })

              Divider().vertical(true).height(44).color('#EEEEEE')

              Text('删除')
                .fontSize(16)
                .fontColor('#FF5252')
                .fontWeight(600)
                .layoutWeight(1)
                .textAlign(TextAlign.Center)
                .padding({ top: 14, bottom: 14 })
                .onClick(() => this.handleDelete())
            }
          }
          .width('80%')
          .backgroundColor(Color.White)
          .borderRadius(12)
        }
        .width('100%')
        .height('100%')
        .backgroundColor('#00000050')
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
        .onClick(() => { this.showDeleteDialog = false; })
      }
    }
    .width('100%')
    .height('100%')
  }
}

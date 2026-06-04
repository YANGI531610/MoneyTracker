import { router } from '@kit.ArkUI';
import { Category } from '../model/Category';
import { RecordType } from '../model/RecordType';
import { CategoryService } from '../service/CategoryService';
import { promptAction } from '@kit.ArkUI';

/**
 * 分类管理页
 */
@Entry
@Component
struct CategoryManagePage {
  @State categories: Category[] = [];
  @State activeTab: RecordType = RecordType.EXPENSE;
  @State showAddDialog: boolean = false;
  @State newCategoryName: string = '';
  @State isLoading: boolean = false;

  async aboutToAppear(): Promise<void> {
    await this.loadCategories();
  }

  private async loadCategories(): Promise<void> {
    this.isLoading = true;
    try {
      this.categories = await CategoryService.getAll();
    } catch (err) {
      console.error('CategoryManagePage loadCategories error:', JSON.stringify(err));
    } finally {
      this.isLoading = false;
    }
  }

  // 过滤当前 Tab 下的分类
  private getFilteredCategories(): Category[] {
    return this.categories.filter(c => c.type === this.activeTab);
  }

  private async handleDelete(category: Category): Promise<void> {
    if (category.isPreset) {
      promptAction.showToast({ message: '预设分类不可删除', duration: 2000 });
      return;
    }

    try {
      await CategoryService.deleteCategory(category.id);
      promptAction.showToast({ message: '已删除', duration: 1500 });
      await this.loadCategories();
    } catch (err) {
      const error = err as Error;
      promptAction.showToast({ message: error.message || '删除失败', duration: 2000 });
    }
  }

  private async handleAdd(): Promise<void> {
    const name = this.newCategoryName.trim();
    if (!name) {
      promptAction.showToast({ message: '请输入分类名称', duration: 2000 });
      return;
    }

    try {
      await CategoryService.addCategory(name, this.activeTab);
      promptAction.showToast({ message: '添加成功', duration: 1500 });
      this.showAddDialog = false;
      this.newCategoryName = '';
      await this.loadCategories();
    } catch (err) {
      const error = err as Error;
      promptAction.showToast({ message: error.message || '添加失败', duration: 2000 });
    }
  }

  build() {
    Stack() {
      Column() {
        // 顶部栏
        Row() {
          Text('‹')
            .fontSize(24)
            .fontColor('#333333')
            .onClick(() => router.back())

          Text('分类管理')
            .fontSize(17)
            .fontWeight(600)
            .layoutWeight(1)
            .textAlign(TextAlign.Center)

          Text('+')
            .fontSize(22)
            .fontColor('#4CAF50')
            .onClick(() => {
              this.showAddDialog = true;
              this.newCategoryName = '';
            })
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 12, bottom: 12 })
        .backgroundColor(Color.White)

        // 类型切换
        Row() {
          Button('支出分类')
            .fontSize(14)
            .fontWeight(this.activeTab === RecordType.EXPENSE ? 600 : 400)
            .fontColor(this.activeTab === RecordType.EXPENSE ? Color.White : '#666666')
            .backgroundColor(this.activeTab === RecordType.EXPENSE ? '#FF5252' : '#F5F5F5')
            .borderRadius(20)
            .height(34)
            .layoutWeight(1)
            .onClick(() => { this.activeTab = RecordType.EXPENSE; })

          Button('收入分类')
            .fontSize(14)
            .fontWeight(this.activeTab === RecordType.INCOME ? 600 : 400)
            .fontColor(this.activeTab === RecordType.INCOME ? Color.White : '#666666')
            .backgroundColor(this.activeTab === RecordType.INCOME ? '#4CAF50' : '#F5F5F5')
            .borderRadius(20)
            .height(34)
            .layoutWeight(1)
            .margin({ left: 12 })
            .onClick(() => { this.activeTab = RecordType.INCOME; })
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 12, bottom: 8 })
        .backgroundColor(Color.White)

        // 分类列表
        if (this.isLoading) {
          LoadingProgress()
            .width(40)
            .height(40)
            .margin({ top: 60 })
        } else {
          List({ space: 0 }) {
            ForEach(this.getFilteredCategories(), (cat: Category) => {
              ListItem() {
                Row() {
                  // 颜色标识
                  Row()
                    .width(8)
                    .height(32)
                    .backgroundColor(cat.color)
                    .borderRadius(4)
                    .margin({ right: 12 })

                  // 名称
                  Text(cat.name)
                    .fontSize(15)
                    .fontColor('#333333')
                    .layoutWeight(1)

                  // 预设标签
                  if (cat.isPreset) {
                    Text('预设')
                      .fontSize(10)
                      .fontColor('#999999')
                      .backgroundColor('#F5F5F5')
                      .borderRadius(4)
                      .padding({ left: 6, right: 6, top: 2, bottom: 2 })
                      .margin({ right: 8 })
                  }

                  // 删除按钮（非预设分类）
                  if (!cat.isPreset) {
                    Text('删除')
                      .fontSize(13)
                      .fontColor('#FF5252')
                      .onClick(() => this.handleDelete(cat))
                  }
                }
                .width('100%')
                .padding({ left: 16, right: 16, top: 14, bottom: 14 })
                .backgroundColor(Color.White)
              }
            })
          }
          .width('100%')
          .layoutWeight(1)
          .margin({ top: 8 })
          .divider({ strokeWidth: 0.5, color: '#F5F5F5' })
        }
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#F5F5F5')

      // 添加分类对话框
      if (this.showAddDialog) {
        Column() {
          Column() {
            Text('添加分类')
              .fontSize(17)
              .fontWeight(600)
              .margin({ top: 20, bottom: 16 })

            TextInput({ text: this.newCategoryName, placeholder: '输入分类名称' })
              .fontSize(15)
              .maxLength(15)
              .backgroundColor('#F5F5F5')
              .borderRadius(8)
              .padding(12)
              .margin({ left: 20, right: 20 })
              .onChange((value: string) => {
                this.newCategoryName = value;
              })

            Divider().color('#EEEEEE').margin({ top: 16 })

            Row() {
              Text('取消')
                .fontSize(16)
                .fontColor('#666666')
                .layoutWeight(1)
                .textAlign(TextAlign.Center)
                .padding({ top: 14, bottom: 14 })
                .onClick(() => { this.showAddDialog = false; })

              Divider().vertical(true).height(44).color('#EEEEEE')

              Text('确定')
                .fontSize(16)
                .fontColor('#4CAF50')
                .fontWeight(600)
                .layoutWeight(1)
                .textAlign(TextAlign.Center)
                .padding({ top: 14, bottom: 14 })
                .onClick(() => this.handleAdd())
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
        .onClick(() => { this.showAddDialog = false; })
      }
    }
    .width('100%')
    .height('100%')
  }
}

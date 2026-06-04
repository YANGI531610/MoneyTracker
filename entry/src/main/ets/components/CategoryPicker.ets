import { Category } from '../model/Category';
import { RecordType } from '../model/RecordType';
import { CategoryService } from '../service/CategoryService';

/**
 * 分类选择器组件
 * 以网格形式展示，支持选中高亮
 */
@Component
export struct CategoryPicker {
  @Link selectedCategoryId: number;
  @Prop recordType: RecordType = RecordType.EXPENSE;
  @State categories: Category[] = [];

  async aboutToAppear(): Promise<void> {
    await this.loadCategories();
  }

  // 当 recordType 变化时重新加载
  @Watch('onTypeChange')
  async onTypeChange(): Promise<void> {
    await this.loadCategories();
  }

  private async loadCategories(): Promise<void> {
    try {
      this.categories = await CategoryService.getByType(this.recordType);
    } catch (err) {
      console.error('CategoryPicker loadCategories error:', JSON.stringify(err));
    }
  }

  build() {
    Grid() {
      ForEach(this.categories, (cat: Category) => {
        GridItem() {
          Column() {
            // 图标占位（使用 emoji 或文字替代，因为没有实际图标资源）
            Text(cat.icon || '📋')
              .fontSize(28)
              .textAlign(TextAlign.Center)

            Text(cat.name)
              .fontSize(12)
              .fontColor(this.selectedCategoryId === cat.id ? cat.color : '#333333')
              .margin({ top: 4 })
              .textAlign(TextAlign.Center)
          }
          .width('100%')
          .padding({ top: 10, bottom: 10 })
          .borderRadius(8)
          .backgroundColor(this.selectedCategoryId === cat.id ? cat.color + '18' : Color.Transparent)
          .border({
            width: this.selectedCategoryId === cat.id ? 1.5 : 0,
            color: this.selectedCategoryId === cat.id ? cat.color : Color.Transparent
          })
          .onClick(() => {
            this.selectedCategoryId = cat.id;
          })
        }
      })
    }
    .columnsTemplate('1fr 1fr 1fr 1fr')
    .rowsGap(8)
    .columnsGap(8)
    .width('100%')
  }
}

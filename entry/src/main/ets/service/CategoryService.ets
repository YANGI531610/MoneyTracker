import { Category, createCategory } from '../model/Category';
import { RecordType } from '../model/RecordType';
import { CategoryDao } from '../database/CategoryDao';

/**
 * 分类业务逻辑服务
 */
export class CategoryService {
  /**
   * 获取所有分类
   */
  static async getAll(): Promise<Category[]> {
    return await CategoryDao.getAll();
  }

  /**
   * 按类型获取分类
   */
  static async getByType(type: RecordType): Promise<Category[]> {
    return await CategoryDao.getByType(type);
  }

  /**
   * 获取单个分类
   */
  static async getById(id: number): Promise<Category | null> {
    return await CategoryDao.getById(id);
  }

  /**
   * 添加自定义分类
   */
  static async addCategory(
    name: string,
    type: RecordType,
    icon: string = 'ic_other',
    color: string = '#B0B0B0'
  ): Promise<number> {
    // 校验
    const trimmed = name.trim();
    if (!trimmed) {
      throw new Error('分类名称不能为空');
    }
    if (trimmed.length > 15) {
      throw new Error('分类名称不能超过15个字符');
    }

    const category = createCategory(trimmed, type, icon, color, false);
    return await CategoryDao.insert(category);
  }

  /**
   * 更新分类
   */
  static async updateCategory(category: Category): Promise<number> {
    if (!category.name.trim()) {
      throw new Error('分类名称不能为空');
    }
    return await CategoryDao.update(category);
  }

  /**
   * 删除分类
   */
  static async deleteCategory(id: number): Promise<number> {
    const category = await CategoryDao.getById(id);
    if (!category) {
      throw new Error('分类不存在');
    }
    if (category.isPreset) {
      throw new Error('预设分类不可删除');
    }
    return await CategoryDao.delete(id);
  }
}

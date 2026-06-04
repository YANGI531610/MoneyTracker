import { relationalStore } from '@kit.ArkData';
import { Category } from '../model/Category';
import { RecordType } from '../model/RecordType';
import { DatabaseHelper } from './DatabaseHelper';

export class CategoryDao {
  static async getAll(): Promise<Category[]> {
    const store = DatabaseHelper.getStore();
    if (!store) {
      return [];
    }

    const predicates = new relationalStore.RdbPredicates('categories');
    predicates.orderByAsc('sort_order');

    const resultSet = await store.query(predicates);
    const categories = CategoryDao.resultSetToCategories(resultSet);
    resultSet.close();
    return categories;
  }

  static async getByType(type: RecordType): Promise<Category[]> {
    const store = DatabaseHelper.getStore();
    if (!store) {
      return [];
    }

    const predicates = new relationalStore.RdbPredicates('categories');
    predicates.equalTo('type', type);
    predicates.orderByAsc('sort_order');

    const resultSet = await store.query(predicates);
    const categories = CategoryDao.resultSetToCategories(resultSet);
    resultSet.close();
    return categories;
  }

  static async getById(id: number): Promise<Category | null> {
    const store = DatabaseHelper.getStore();
    if (!store) {
      return null;
    }

    const predicates = new relationalStore.RdbPredicates('categories');
    predicates.equalTo('id', id);

    const resultSet = await store.query(predicates);
    if (resultSet.rowCount === 0) {
      resultSet.close();
      return null;
    }

    resultSet.goToFirstRow();
    const category = CategoryDao.rowToCategory(resultSet);
    resultSet.close();
    return category;
  }

  static async insert(category: Category): Promise<number> {
    const store = DatabaseHelper.getStore();
    if (!store) {
      return -1;
    }

    const valueBucket: relationalStore.ValuesBucket = {
      name: category.name,
      type: category.type,
      icon: category.icon,
      color: category.color,
      is_preset: category.isPreset ? 1 : 0,
      sort_order: category.sortOrder,
      created_at: category.createdAt
    };

    return await store.insert('categories', valueBucket);
  }

  static async update(category: Category): Promise<number> {
    const store = DatabaseHelper.getStore();
    if (!store) {
      return 0;
    }

    const valueBucket: relationalStore.ValuesBucket = {
      name: category.name,
      type: category.type,
      icon: category.icon,
      color: category.color,
      sort_order: category.sortOrder
    };

    const predicates = new relationalStore.RdbPredicates('categories');
    predicates.equalTo('id', category.id);

    return await store.update(valueBucket, predicates);
  }

  static async delete(id: number): Promise<number> {
    const store = DatabaseHelper.getStore();
    if (!store) {
      return 0;
    }

    const category = await CategoryDao.getById(id);
    if (category && category.isPreset) {
      return -1;
    }

    const predicates = new relationalStore.RdbPredicates('categories');
    predicates.equalTo('id', id);

    return await store.delete(predicates);
  }

  private static resultSetToCategories(resultSet: relationalStore.ResultSet): Category[] {
    const categories: Category[] = [];
    resultSet.goToFirstRow();
    for (let i = 0; i < resultSet.rowCount; i++) {
      categories.push(CategoryDao.rowToCategory(resultSet));
      resultSet.goToNextRow();
    }
    return categories;
  }

  private static rowToCategory(resultSet: relationalStore.ResultSet): Category {
    const category: Category = {
      id: resultSet.getLong(resultSet.getColumnIndex('id')),
      name: resultSet.getString(resultSet.getColumnIndex('name')),
      type: resultSet.getLong(resultSet.getColumnIndex('type')) as RecordType,
      icon: resultSet.getString(resultSet.getColumnIndex('icon')),
      color: resultSet.getString(resultSet.getColumnIndex('color')),
      isPreset: resultSet.getLong(resultSet.getColumnIndex('is_preset')) === 1,
      sortOrder: resultSet.getLong(resultSet.getColumnIndex('sort_order')),
      createdAt: resultSet.getLong(resultSet.getColumnIndex('created_at'))
    };
    return category;
  }
}

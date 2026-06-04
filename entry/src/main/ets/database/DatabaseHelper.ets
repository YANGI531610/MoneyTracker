import { relationalStore } from '@kit.ArkData';
import { BusinessError } from '@kit.BasicServicesKit';

const DB_NAME = 'MoneyTracker.db';
const DB_VERSION = 1;

// 建表 SQL
const CREATE_CATEGORIES_TABLE = `
  CREATE TABLE IF NOT EXISTS categories (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    type INTEGER NOT NULL DEFAULT 0,
    icon TEXT DEFAULT '',
    color TEXT DEFAULT '#B0B0B0',
    is_preset INTEGER DEFAULT 0,
    sort_order INTEGER DEFAULT 0,
    created_at INTEGER NOT NULL
  )
`;

const CREATE_CATEGORIES_INDEX = `
  CREATE INDEX IF NOT EXISTS idx_categories_type ON categories(type)
`;

const CREATE_RECORDS_TABLE = `
  CREATE TABLE IF NOT EXISTS records (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    amount REAL NOT NULL,
    type INTEGER NOT NULL,
    category_id INTEGER NOT NULL,
    record_date INTEGER NOT NULL,
    note TEXT DEFAULT '',
    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL,
    FOREIGN KEY (category_id) REFERENCES categories(id)
  )
`;

const CREATE_RECORDS_DATE_INDEX = `
  CREATE INDEX IF NOT EXISTS idx_records_date ON records(record_date)
`;

const CREATE_RECORDS_CATEGORY_INDEX = `
  CREATE INDEX IF NOT EXISTS idx_records_category ON records(category_id)
`;

// 预设支出分类
const PRESET_EXPENSE_CATEGORIES: Array<[string, string, string]> = [
  ['餐饮', 'ic_food', '#FF6B6B'],
  ['交通', 'ic_transport', '#4ECDC4'],
  ['购物', 'ic_shopping', '#45B7D1'],
  ['娱乐', 'ic_entertain', '#96CEB4'],
  ['居住', 'ic_housing', '#FFEAA7'],
  ['通讯', 'ic_phone', '#DDA0DD'],
  ['医疗', 'ic_medical', '#98D8C8'],
  ['其他', 'ic_other', '#B0B0B0'],
];

// 预设收入分类
const PRESET_INCOME_CATEGORIES: Array<[string, string, string]> = [
  ['工资', 'ic_salary', '#4CAF50'],
  ['兼职', 'ic_parttime', '#8BC34A'],
  ['理财', 'ic_finance', '#CDDC39'],
  ['其他', 'ic_other_inc', '#B0B0B0'],
];

let store: relationalStore.RdbStore | null = null;

/**
 * 数据库辅助类 — 初始化、建表、预设数据
 */
export class DatabaseHelper {
  /**
   * 获取 RDB Store 实例（单例）
   */
  static getStore(): relationalStore.RdbStore | null {
    return store;
  }

  /**
   * 初始化数据库
   */
  static async init(context: Context): Promise<void> {
    const config: relationalStore.StoreConfig = {
      name: DB_NAME,
      securityLevel: relationalStore.SecurityLevel.S1
    };

    try {
      store = await relationalStore.getRdbStore(context, config);

      // 建表
      await store.executeSql(CREATE_CATEGORIES_TABLE);
      await store.executeSql(CREATE_CATEGORIES_INDEX);
      await store.executeSql(CREATE_RECORDS_TABLE);
      await store.executeSql(CREATE_RECORDS_DATE_INDEX);
      await store.executeSql(CREATE_RECORDS_CATEGORY_INDEX);

      // 检查是否需要插入预设数据
      await DatabaseHelper.seedPresetCategories();
    } catch (err) {
      const error = err as BusinessError;
      console.error(`DatabaseHelper init failed: ${error.code} ${error.message}`);
      throw error;
    }
  }

  /**
   * 插入预设分类（仅在首次启动时）
   */
  private static async seedPresetCategories(): Promise<void> {
    if (!store) return;

    const predicates = new relationalStore.RdbPredicates('categories');
    const resultSet = await store.query(predicates);
    const count = resultSet.rowCount;
    resultSet.close();

    // 如果已有数据，跳过
    if (count > 0) return;

    const now = Date.now();
    const insertSql = `
      INSERT INTO categories (name, type, icon, color, is_preset, sort_order, created_at)
      VALUES (?, ?, ?, ?, 1, ?, ?)
    `;

    // 插入支出分类
    for (let i = 0; i < PRESET_EXPENSE_CATEGORIES.length; i++) {
      const [name, icon, color] = PRESET_EXPENSE_CATEGORIES[i];
      const bindArgs: Array<relationalStore.ValueType> = [
        name, 0, icon, color, i, now
      ];
      await store.executeSql(insertSql, bindArgs);
    }

    // 插入收入分类
    for (let i = 0; i < PRESET_INCOME_CATEGORIES.length; i++) {
      const [name, icon, color] = PRESET_INCOME_CATEGORIES[i];
      const bindArgs: Array<relationalStore.ValueType> = [
        name, 1, icon, color, i, now
      ];
      await store.executeSql(insertSql, bindArgs);
    }
  }
}

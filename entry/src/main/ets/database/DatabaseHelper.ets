import { relationalStore } from '@kit.ArkData';

const DB_NAME = 'MoneyTracker.db';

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
const PRESET_EXPENSE_CATEGORIES: string[][] = [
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
const PRESET_INCOME_CATEGORIES: string[][] = [
  ['工资', 'ic_salary', '#4CAF50'],
  ['兼职', 'ic_parttime', '#8BC34A'],
  ['理财', 'ic_finance', '#CDDC39'],
  ['其他', 'ic_other_inc', '#B0B0B0'],
];

let store: relationalStore.RdbStore | null = null;

export class DatabaseHelper {
  static getStore(): relationalStore.RdbStore | null {
    return store;
  }

  static async init(context: Context): Promise<void> {
    const config: relationalStore.StoreConfig = {
      name: DB_NAME,
      securityLevel: relationalStore.SecurityLevel.S1
    };

    store = await relationalStore.getRdbStore(context, config);

    await store.executeSql(CREATE_CATEGORIES_TABLE);
    await store.executeSql(CREATE_CATEGORIES_INDEX);
    await store.executeSql(CREATE_RECORDS_TABLE);
    await store.executeSql(CREATE_RECORDS_DATE_INDEX);
    await store.executeSql(CREATE_RECORDS_CATEGORY_INDEX);

    await DatabaseHelper.seedPresetCategories();
  }

  private static async seedPresetCategories(): Promise<void> {
    if (!store) {
      return;
    }

    const predicates = new relationalStore.RdbPredicates('categories');
    const resultSet = await store.query(predicates);
    const count = resultSet.rowCount;
    resultSet.close();

    if (count > 0) {
      return;
    }

    const now: number = Date.now();
    const groups: string[][][] = [PRESET_EXPENSE_CATEGORIES, PRESET_INCOME_CATEGORIES];
    const values: string[] = [];
    const bindArgs: relationalStore.ValueType[] = [];
    for (let type: number = 0; type < groups.length; type++) {
      const categories: string[][] = groups[type];
      for (let i: number = 0; i < categories.length; i++) {
        const row: string[] = categories[i];
        values.push('(?, ?, ?, ?, 1, ?, ?)');
        bindArgs.push(row[0], type, row[1], row[2], i, now);
      }
    }

    const insertSql: string = `
      INSERT INTO categories (name, type, icon, color, is_preset, sort_order, created_at)
      VALUES ${values.join(', ')}
    `;
    await store.executeSql(insertSql, bindArgs);
  }
}

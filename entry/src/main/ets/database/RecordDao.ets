import { relationalStore } from '@kit.ArkData';
import { Record, RecordWithCategory } from '../model/Record';
import { DatabaseHelper } from './DatabaseHelper';

interface MonthSummaryResult {
  totalIncome: number;
  totalExpense: number;
}

export class RecordDao {
  static async queryByMonth(monthStr: string): Promise<RecordWithCategory[]> {
    const store = DatabaseHelper.getStore();
    if (!store) {
      return [];
    }

    const parts = monthStr.split('-');
    const year = parseInt(parts[0]);
    const month = parseInt(parts[1]);
    const startTime = new Date(year, month - 1, 1).getTime();
    const endTime = new Date(year, month, 1).getTime();

    const sql = `
      SELECT r.*, c.name AS category_name, c.icon AS category_icon, c.color AS category_color
      FROM records r
      LEFT JOIN categories c ON r.category_id = c.id
      WHERE r.record_date >= ? AND r.record_date < ?
      ORDER BY r.record_date DESC, r.created_at DESC
    `;
    const bindArgs: relationalStore.ValueType[] = [startTime, endTime];

    const resultSet = await store.querySql(sql, bindArgs);
    const records = RecordDao.resultSetToRecordsWithCategory(resultSet);
    resultSet.close();
    return records;
  }

  static async queryByCategoryAndMonth(
    categoryId: number,
    monthStr: string
  ): Promise<Record[]> {
    const store = DatabaseHelper.getStore();
    if (!store) {
      return [];
    }

    const parts = monthStr.split('-');
    const year = parseInt(parts[0]);
    const month = parseInt(parts[1]);
    const startTime = new Date(year, month - 1, 1).getTime();
    const endTime = new Date(year, month, 1).getTime();

    const predicates = new relationalStore.RdbPredicates('records');
    predicates.equalTo('category_id', categoryId)
      .and()
      .greaterThanOrEqualTo('record_date', startTime)
      .and()
      .lessThan('record_date', endTime)
      .orderByDesc('record_date');

    const resultSet = await store.query(predicates);
    const records = RecordDao.resultSetToRecords(resultSet);
    resultSet.close();
    return records;
  }

  static async queryById(id: number): Promise<Record | null> {
    const store = DatabaseHelper.getStore();
    if (!store) {
      return null;
    }

    const predicates = new relationalStore.RdbPredicates('records');
    predicates.equalTo('id', id);

    const resultSet = await store.query(predicates);
    if (resultSet.rowCount === 0) {
      resultSet.close();
      return null;
    }

    resultSet.goToFirstRow();
    const record = RecordDao.rowToRecord(resultSet);
    resultSet.close();
    return record;
  }

  static async insert(record: Record): Promise<number> {
    const store = DatabaseHelper.getStore();
    if (!store) {
      return -1;
    }

    const valueBucket: relationalStore.ValuesBucket = {
      amount: record.amount,
      type: record.type,
      category_id: record.categoryId,
      record_date: record.recordDate,
      note: record.note,
      created_at: record.createdAt,
      updated_at: record.updatedAt
    };

    return await store.insert('records', valueBucket);
  }

  static async update(record: Record): Promise<number> {
    const store = DatabaseHelper.getStore();
    if (!store) {
      return 0;
    }

    const valueBucket: relationalStore.ValuesBucket = {
      amount: record.amount,
      type: record.type,
      category_id: record.categoryId,
      record_date: record.recordDate,
      note: record.note,
      updated_at: record.updatedAt
    };

    const predicates = new relationalStore.RdbPredicates('records');
    predicates.equalTo('id', record.id);

    return await store.update(valueBucket, predicates);
  }

  static async delete(id: number): Promise<number> {
    const store = DatabaseHelper.getStore();
    if (!store) {
      return 0;
    }

    const predicates = new relationalStore.RdbPredicates('records');
    predicates.equalTo('id', id);

    return await store.delete(predicates);
  }

  static async getMonthSummary(monthStr: string): Promise<MonthSummaryResult> {
    const store = DatabaseHelper.getStore();
    if (!store) {
      return { totalIncome: 0, totalExpense: 0 };
    }

    const parts = monthStr.split('-');
    const year = parseInt(parts[0]);
    const month = parseInt(parts[1]);
    const startTime = new Date(year, month - 1, 1).getTime();
    const endTime = new Date(year, month, 1).getTime();

    const sql = `
      SELECT
        COALESCE(SUM(CASE WHEN type = 1 THEN amount ELSE 0 END), 0) AS total_income,
        COALESCE(SUM(CASE WHEN type = 0 THEN amount ELSE 0 END), 0) AS total_expense
      FROM records
      WHERE record_date >= ? AND record_date < ?
    `;
    const bindArgs: relationalStore.ValueType[] = [startTime, endTime];

    const resultSet = await store.querySql(sql, bindArgs);
    let totalIncome = 0;
    let totalExpense = 0;

    if (resultSet.rowCount > 0) {
      resultSet.goToFirstRow();
      totalIncome = resultSet.getDouble(resultSet.getColumnIndex('total_income'));
      totalExpense = resultSet.getDouble(resultSet.getColumnIndex('total_expense'));
    }

    resultSet.close();
    const result: MonthSummaryResult = {
      totalIncome: totalIncome,
      totalExpense: totalExpense
    };
    return result;
  }

  // ===== 私有辅助方法 =====

  private static resultSetToRecords(resultSet: relationalStore.ResultSet): Record[] {
    const records: Record[] = [];
    resultSet.goToFirstRow();
    for (let i = 0; i < resultSet.rowCount; i++) {
      records.push(RecordDao.rowToRecord(resultSet));
      resultSet.goToNextRow();
    }
    return records;
  }

  private static rowToRecord(resultSet: relationalStore.ResultSet): Record {
    const record: Record = {
      id: resultSet.getLong(resultSet.getColumnIndex('id')),
      amount: resultSet.getDouble(resultSet.getColumnIndex('amount')),
      type: resultSet.getLong(resultSet.getColumnIndex('type')),
      categoryId: resultSet.getLong(resultSet.getColumnIndex('category_id')),
      recordDate: resultSet.getLong(resultSet.getColumnIndex('record_date')),
      note: resultSet.getString(resultSet.getColumnIndex('note')),
      createdAt: resultSet.getLong(resultSet.getColumnIndex('created_at')),
      updatedAt: resultSet.getLong(resultSet.getColumnIndex('updated_at'))
    };
    return record;
  }

  private static resultSetToRecordsWithCategory(
    resultSet: relationalStore.ResultSet
  ): RecordWithCategory[] {
    const records: RecordWithCategory[] = [];
    resultSet.goToFirstRow();
    for (let i = 0; i < resultSet.rowCount; i++) {
      const item: RecordWithCategory = {
        id: resultSet.getLong(resultSet.getColumnIndex('id')),
        amount: resultSet.getDouble(resultSet.getColumnIndex('amount')),
        type: resultSet.getLong(resultSet.getColumnIndex('type')),
        categoryId: resultSet.getLong(resultSet.getColumnIndex('category_id')),
        recordDate: resultSet.getLong(resultSet.getColumnIndex('record_date')),
        note: resultSet.getString(resultSet.getColumnIndex('note')),
        createdAt: resultSet.getLong(resultSet.getColumnIndex('created_at')),
        updatedAt: resultSet.getLong(resultSet.getColumnIndex('updated_at')),
        categoryName: resultSet.getString(resultSet.getColumnIndex('category_name')),
        categoryIcon: resultSet.getString(resultSet.getColumnIndex('category_icon')),
        categoryColor: resultSet.getString(resultSet.getColumnIndex('category_color'))
      };
      records.push(item);
      resultSet.goToNextRow();
    }
    return records;
  }
}

import { relationalStore } from '@kit.ArkData';
import { Record, RecordWithCategory } from '../model/Record';
import { DatabaseHelper } from './DatabaseHelper';

/**
 * 记账记录数据访问对象
 */
export class RecordDao {
  /**
   * 按月份查询记录（含分类信息），按日期倒序
   * monthStr 格式: "2026-06"
   */
  static async queryByMonth(monthStr: string): Promise<RecordWithCategory[]> {
    const store = DatabaseHelper.getStore();
    if (!store) return [];

    // 计算该月的起止时间戳
    const [year, month] = monthStr.split('-').map(Number);
    const startTime = new Date(year, month - 1, 1).getTime();
    const endTime = new Date(year, month, 1).getTime(); // 下月1日0点

    const sql = `
      SELECT r.*, c.name AS category_name, c.icon AS category_icon, c.color AS category_color
      FROM records r
      LEFT JOIN categories c ON r.category_id = c.id
      WHERE r.record_date >= ? AND r.record_date < ?
      ORDER BY r.record_date DESC, r.created_at DESC
    `;
    const bindArgs: Array<relationalStore.ValueType> = [startTime, endTime];

    const resultSet = await store.querySql(sql, bindArgs);
    const records = RecordDao.resultSetToRecordsWithCategory(resultSet);
    resultSet.close();
    return records;
  }

  /**
   * 按分类和月份查询记录
   */
  static async queryByCategoryAndMonth(
    categoryId: number,
    monthStr: string
  ): Promise<Record[]> {
    const store = DatabaseHelper.getStore();
    if (!store) return [];

    const [year, month] = monthStr.split('-').map(Number);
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

  /**
   * 按 ID 查询单条记录
   */
  static async queryById(id: number): Promise<Record | null> {
    const store = DatabaseHelper.getStore();
    if (!store) return null;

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

  /**
   * 插入新记录
   */
  static async insert(record: Record): Promise<number> {
    const store = DatabaseHelper.getStore();
    if (!store) return -1;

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

  /**
   * 更新记录
   */
  static async update(record: Record): Promise<number> {
    const store = DatabaseHelper.getStore();
    if (!store) return 0;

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

  /**
   * 删除记录
   */
  static async delete(id: number): Promise<number> {
    const store = DatabaseHelper.getStore();
    if (!store) return 0;

    const predicates = new relationalStore.RdbPredicates('records');
    predicates.equalTo('id', id);

    return await store.delete(predicates);
  }

  /**
   * 获取某月的总收入和总支出
   */
  static async getMonthSummary(monthStr: string): Promise<{ totalIncome: number; totalExpense: number }> {
    const store = DatabaseHelper.getStore();
    if (!store) return { totalIncome: 0, totalExpense: 0 };

    const [year, month] = monthStr.split('-').map(Number);
    const startTime = new Date(year, month - 1, 1).getTime();
    const endTime = new Date(year, month, 1).getTime();

    const sql = `
      SELECT
        COALESCE(SUM(CASE WHEN type = 1 THEN amount ELSE 0 END), 0) AS total_income,
        COALESCE(SUM(CASE WHEN type = 0 THEN amount ELSE 0 END), 0) AS total_expense
      FROM records
      WHERE record_date >= ? AND record_date < ?
    `;
    const bindArgs: Array<relationalStore.ValueType> = [startTime, endTime];

    const resultSet = await store.querySql(sql, bindArgs);
    let totalIncome = 0;
    let totalExpense = 0;

    if (resultSet.rowCount > 0) {
      resultSet.goToFirstRow();
      totalIncome = resultSet.getDouble(resultSet.getColumnIndex('total_income'));
      totalExpense = resultSet.getDouble(resultSet.getColumnIndex('total_expense'));
    }

    resultSet.close();
    return { totalIncome, totalExpense };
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
    return {
      id: resultSet.getLong(resultSet.getColumnIndex('id')),
      amount: resultSet.getDouble(resultSet.getColumnIndex('amount')),
      type: resultSet.getLong(resultSet.getColumnIndex('type')),
      categoryId: resultSet.getLong(resultSet.getColumnIndex('category_id')),
      recordDate: resultSet.getLong(resultSet.getColumnIndex('record_date')),
      note: resultSet.getString(resultSet.getColumnIndex('note')),
      createdAt: resultSet.getLong(resultSet.getColumnIndex('created_at')),
      updatedAt: resultSet.getLong(resultSet.getColumnIndex('updated_at'))
    };
  }

  private static resultSetToRecordsWithCategory(
    resultSet: relationalStore.ResultSet
  ): RecordWithCategory[] {
    const records: RecordWithCategory[] = [];
    resultSet.goToFirstRow();
    for (let i = 0; i < resultSet.rowCount; i++) {
      records.push({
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
      });
      resultSet.goToNextRow();
    }
    return records;
  }
}

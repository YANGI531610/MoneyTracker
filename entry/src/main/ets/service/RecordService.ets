import { Record, RecordWithCategory, createRecord } from '../model/Record';
import { RecordType } from '../model/RecordType';
import { RecordDao } from '../database/RecordDao';

/**
 * 记账记录业务逻辑服务
 */
export class RecordService {
  /**
   * 按月份查询记录列表
   */
  static async queryByMonth(monthStr: string): Promise<{
    records: RecordWithCategory[];
    totalIncome: number;
    totalExpense: number;
  }> {
    const records = await RecordDao.queryByMonth(monthStr);
    const summary = await RecordDao.getMonthSummary(monthStr);
    return {
      records,
      totalIncome: summary.totalIncome,
      totalExpense: summary.totalExpense
    };
  }

  /**
   * 按 ID 查询单条记录
   */
  static async queryById(id: number): Promise<Record | null> {
    return await RecordDao.queryById(id);
  }

  /**
   * 添加记账记录
   */
  static async addRecord(
    amount: number,
    type: RecordType,
    categoryId: number,
    recordDate: number,
    note: string = ''
  ): Promise<number> {
    // 校验金额
    if (amount <= 0) {
      throw new Error('金额必须大于0');
    }
    if (amount > 99999999.99) {
      throw new Error('金额超出限制');
    }

    // 归一化日期（去掉时分秒，只保留日期）
    const normalizedDate = RecordService.normalizeDate(recordDate);

    const record = createRecord(amount, type, categoryId, normalizedDate, note.trim());
    return await RecordDao.insert(record);
  }

  /**
   * 更新记账记录
   */
  static async updateRecord(
    id: number,
    amount: number,
    type: RecordType,
    categoryId: number,
    recordDate: number,
    note: string = ''
  ): Promise<number> {
    if (amount <= 0) {
      throw new Error('金额必须大于0');
    }

    const normalizedDate = RecordService.normalizeDate(recordDate);

    await RecordDao.update({
      id,
      amount,
      type,
      categoryId,
      recordDate: normalizedDate,
      note: note.trim(),
      createdAt: 0, // 不会用到
      updatedAt: Date.now()
    });

    return id;
  }

  /**
   * 删除记录
   */
  static async deleteRecord(id: number): Promise<number> {
    return await RecordDao.delete(id);
  }

  /**
   * 将日期归一化到当天 0 点
   */
  private static normalizeDate(timestamp: number): number {
    const date = new Date(timestamp);
    return new Date(date.getFullYear(), date.getMonth(), date.getDate()).getTime();
  }
}

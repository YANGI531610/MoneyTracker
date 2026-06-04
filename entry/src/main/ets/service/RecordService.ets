import { Record, RecordWithCategory, createRecord } from '../model/Record';
import { RecordType } from '../model/RecordType';
import { RecordDao } from '../database/RecordDao';

interface QueryByMonthResult {
  records: RecordWithCategory[];
  totalIncome: number;
  totalExpense: number;
}

export class RecordService {
  static async queryByMonth(monthStr: string): Promise<QueryByMonthResult> {
    const records = await RecordDao.queryByMonth(monthStr);
    const summary = await RecordDao.getMonthSummary(monthStr);
    const result: QueryByMonthResult = {
      records: records,
      totalIncome: summary.totalIncome,
      totalExpense: summary.totalExpense
    };
    return result;
  }

  static async queryById(id: number): Promise<Record | null> {
    return await RecordDao.queryById(id);
  }

  static async addRecord(
    amount: number,
    type: RecordType,
    categoryId: number,
    recordDate: number,
    note: string = ''
  ): Promise<number> {
    if (amount <= 0) {
      throw new Error('金额必须大于0');
    }
    if (amount > 99999999.99) {
      throw new Error('金额超出限制');
    }

    const normalizedDate = RecordService.normalizeDate(recordDate);
    const record = createRecord(amount, type, categoryId, normalizedDate, note.trim());
    return await RecordDao.insert(record);
  }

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
      id: id,
      amount: amount,
      type: type,
      categoryId: categoryId,
      recordDate: normalizedDate,
      note: note.trim(),
      createdAt: 0,
      updatedAt: Date.now()
    });

    return id;
  }

  static async deleteRecord(id: number): Promise<number> {
    return await RecordDao.delete(id);
  }

  private static normalizeDate(timestamp: number): number {
    const date = new Date(timestamp);
    return new Date(date.getFullYear(), date.getMonth(), date.getDate()).getTime();
  }
}

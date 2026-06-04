import { RecordDao } from '../database/RecordDao';
import { CategoryDao } from '../database/CategoryDao';
import { RecordType } from '../model/RecordType';
import { Category } from '../model/Category';

export interface PieSlice {
  label: string;
  value: number;
  color: string;
  percentage: number;
}

export interface MonthSummary {
  totalIncome: number;
  totalExpense: number;
  balance: number;
  expenseSlices: PieSlice[];
  incomeSlices: PieSlice[];
}

export class StatisticsService {
  static async getMonthSummary(monthStr: string): Promise<MonthSummary> {
    const summary = await RecordDao.getMonthSummary(monthStr);
    const totalIncome = summary.totalIncome;
    const totalExpense = summary.totalExpense;

    const records = await RecordDao.queryByMonth(monthStr);
    const categories = await CategoryDao.getAll();

    // 构建分类映射
    const categoryMap = new Map<number, Category>();
    for (let i = 0; i < categories.length; i++) {
      const cat = categories[i];
      categoryMap.set(cat.id, cat);
    }

    // 按分类分组统计
    const expenseGroupMap = new Map<number, number>();
    const incomeGroupMap = new Map<number, number>();

    for (let i = 0; i < records.length; i++) {
      const record = records[i];
      const groupMap = record.type === RecordType.INCOME ? incomeGroupMap : expenseGroupMap;
      const current = groupMap.get(record.categoryId) || 0;
      groupMap.set(record.categoryId, current + record.amount);
    }

    const expenseSlices = StatisticsService.buildSlices(expenseGroupMap, categoryMap, totalExpense);
    const incomeSlices = StatisticsService.buildSlices(incomeGroupMap, categoryMap, totalIncome);

    const result: MonthSummary = {
      totalIncome: totalIncome,
      totalExpense: totalExpense,
      balance: totalIncome - totalExpense,
      expenseSlices: expenseSlices,
      incomeSlices: incomeSlices
    };
    return result;
  }

  private static buildSlices(
    groupMap: Map<number, number>,
    categoryMap: Map<number, Category>,
    total: number
  ): PieSlice[] {
    const slices: PieSlice[] = [];
    const keys = Array.from(groupMap.keys());

    for (let i = 0; i < keys.length; i++) {
      const categoryId = keys[i];
      const value = groupMap.get(categoryId) || 0;
      const cat = categoryMap.get(categoryId);
      const slice: PieSlice = {
        label: cat ? cat.name : '未知',
        value: value,
        color: cat ? cat.color : '#B0B0B0',
        percentage: total > 0 ? (value / total) * 100 : 0
      };
      slices.push(slice);
    }

    slices.sort((a: PieSlice, b: PieSlice) => b.value - a.value);
    return slices;
  }
}

import { RecordDao } from '../database/RecordDao';
import { CategoryDao } from '../database/CategoryDao';
import { RecordType } from '../model/RecordType';

/**
 * 饼图扇区数据
 */
export interface PieSlice {
  label: string;
  value: number;
  color: string;
  percentage: number;
}

/**
 * 月度统计汇总
 */
export interface MonthSummary {
  totalIncome: number;
  totalExpense: number;
  balance: number;
  expenseSlices: PieSlice[];
  incomeSlices: PieSlice[];
}

/**
 * 统计业务逻辑服务
 */
export class StatisticsService {
  /**
   * 获取月度统计汇总
   */
  static async getMonthSummary(monthStr: string): Promise<MonthSummary> {
    const { totalIncome, totalExpense } = await RecordDao.getMonthSummary(monthStr);
    const records = await RecordDao.queryByMonth(monthStr);
    const categories = await CategoryDao.getAll();

    // 构建分类ID → 分类信息映射
    const categoryMap = new Map<number, typeof categories[0]>();
    for (const cat of categories) {
      categoryMap.set(cat.id, cat);
    }

    // 按分类分组统计
    const expenseGroupMap = new Map<number, number>();
    const incomeGroupMap = new Map<number, number>();

    for (const record of records) {
      const groupMap = record.type === RecordType.INCOME ? incomeGroupMap : expenseGroupMap;
      const current = groupMap.get(record.categoryId) || 0;
      groupMap.set(record.categoryId, current + record.amount);
    }

    // 构建饼图数据
    const expenseSlices = StatisticsService.buildSlices(expenseGroupMap, categoryMap, totalExpense);
    const incomeSlices = StatisticsService.buildSlices(incomeGroupMap, categoryMap, totalIncome);

    return {
      totalIncome,
      totalExpense,
      balance: totalIncome - totalExpense,
      expenseSlices,
      incomeSlices
    };
  }

  /**
   * 将分组数据转为饼图扇区数组
   */
  private static buildSlices(
    groupMap: Map<number, number>,
    categoryMap: Map<number, { name: string; color: string }>,
    total: number
  ): PieSlice[] {
    const slices: PieSlice[] = [];

    for (const [categoryId, value] of groupMap) {
      const cat = categoryMap.get(categoryId);
      slices.push({
        label: cat ? cat.name : '未知',
        value,
        color: cat ? cat.color : '#B0B0B0',
        percentage: total > 0 ? (value / total) * 100 : 0
      });
    }

    // 按金额降序排列
    slices.sort((a, b) => b.value - a.value);
    return slices;
  }
}

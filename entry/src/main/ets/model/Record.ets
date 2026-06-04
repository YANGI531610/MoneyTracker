import { RecordType } from './RecordType';

/**
 * 记账记录数据模型
 */
export interface Record {
  id: number;
  amount: number;
  type: RecordType;
  categoryId: number;
  recordDate: number; // 记账日期时间戳（精确到天）
  note: string;
  createdAt: number;
  updatedAt: number;
}

/**
 * 列表展示用的记录，包含分类信息
 */
export interface RecordWithCategory extends Record {
  categoryName: string;
  categoryIcon: string;
  categoryColor: string;
}

/**
 * 创建记录对象的工厂函数
 */
export function createRecord(
  amount: number,
  type: RecordType,
  categoryId: number,
  recordDate: number,
  note: string = ''
): Record {
  const now = Date.now();
  return {
    id: 0,
    amount,
    type,
    categoryId,
    recordDate,
    note,
    createdAt: now,
    updatedAt: now
  };
}

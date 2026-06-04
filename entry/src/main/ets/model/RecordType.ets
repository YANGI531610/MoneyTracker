/**
 * 记账类型枚举
 */
export enum RecordType {
  EXPENSE = 0, // 支出
  INCOME = 1   // 收入
}

/**
 * 获取类型的中文名称
 */
export function getRecordTypeLabel(type: RecordType): string {
  return type === RecordType.INCOME ? '收入' : '支出';
}

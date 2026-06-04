import { RecordType } from './RecordType';

/**
 * 记账分类数据模型
 */
export interface Category {
  id: number;
  name: string;
  type: RecordType;
  icon: string;
  color: string;
  isPreset: boolean;
  sortOrder: number;
  createdAt: number;
}

/**
 * 创建分类对象的工厂函数
 */
export function createCategory(
  name: string,
  type: RecordType,
  icon: string = 'ic_other',
  color: string = '#B0B0B0',
  isPreset: boolean = false
): Category {
  return {
    id: 0, // 由数据库自动生成
    name,
    type,
    icon,
    color,
    isPreset,
    sortOrder: 0,
    createdAt: Date.now()
  };
}

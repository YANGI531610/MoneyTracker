import { RecordType } from '../model/RecordType';

export interface ParsedRecord {
  amount: number | null;
  type: RecordType | null;
  categoryId: number | null;
  categoryName: string | null;
  date: number | null;
  note: string;
  confidence: number;
  rawText: string;
}

interface CategoryMatchResult {
  name: string;
  type: RecordType;
}

interface AmountKeywords {
  name: string;
  keywords: string[];
}

interface DateKeyword {
  keyword: string;
  dateFn: () => Date;
}

const EXPENSE_KEYWORDS: AmountKeywords[] = [
  { name: '餐饮', keywords: ['吃', '饭', '早餐', '午餐', '晚餐', '外卖', '奶茶', '咖啡', '火锅', '烧烤', '聚餐', '水果', '零食', '饮料', '面包', '蛋糕', '酒'] },
  { name: '交通', keywords: ['打车', '地铁', '公交', '加油', '停车', '高铁', '机票', '火车', '出租车', '滴滴', '共享单车', '骑行'] },
  { name: '购物', keywords: ['买', '衣服', '鞋子', '淘宝', '京东', '超市', '日用品', '化妆品', '数码', '手机', '电脑', '书', '礼物'] },
  { name: '娱乐', keywords: ['看电影', 'KTV', '唱歌', '游戏', '旅游', '门票', '演唱会', '演出', '酒吧', '健身', '运动'] },
  { name: '居住', keywords: ['房租', '水电', '物业', '维修', '装修', '暖气', '燃气', '搬家'] },
  { name: '通讯', keywords: ['话费', '流量', '网费', '宽带', '电话费'] },
  { name: '医疗', keywords: ['看病', '药', '挂号', '体检', '医院', '诊所'] },
  { name: '其他', keywords: [] },
];

const INCOME_KEYWORDS: AmountKeywords[] = [
  { name: '工资', keywords: ['工资', '薪水', '发工资', '奖金', '年终奖'] },
  { name: '兼职', keywords: ['兼职', '副业', '外包', '接单'] },
  { name: '理财', keywords: ['理财', '利息', '股票', '基金', '分红', '房租收入', '投资收益'] },
  { name: '其他', keywords: [] },
];

const DATE_KEYWORDS: DateKeyword[] = [
  {
    keyword: '今天',
    dateFn: (): Date => new Date()
  },
  {
    keyword: '昨天',
    dateFn: (): Date => {
      const d = new Date();
      d.setDate(d.getDate() - 1);
      return d;
    }
  },
  {
    keyword: '前天',
    dateFn: (): Date => {
      const d = new Date();
      d.setDate(d.getDate() - 2);
      return d;
    }
  },
];

const CHINESE_DIGIT_MAP: Record<string, number> = {
  '一': 1, '二': 2, '两': 2, '三': 3, '四': 4, '五': 5,
  '六': 6, '七': 7, '八': 8, '九': 9, '十': 10
};

export class VoiceParserService {
  static parse(text: string): ParsedRecord {
    const trimmed = text.trim();
    if (!trimmed) {
      const empty: ParsedRecord = {
        amount: null,
        type: null,
        categoryId: null,
        categoryName: null,
        date: null,
        note: '',
        confidence: 0,
        rawText: text
      };
      return empty;
    }

    let confidenceScore = 0;
    const maxScore = 3;

    // 1. 提取金额
    const amountResult = VoiceParserService.extractAmount(trimmed);
    if (amountResult !== null) {
      confidenceScore++;
    }

    // 2. 匹配分类
    const categoryResult = VoiceParserService.matchCategory(trimmed);
    if (categoryResult !== null) {
      confidenceScore++;
    }

    // 3. 推断日期
    const dateResult = VoiceParserService.inferDate(trimmed);
    if (dateResult !== null) {
      confidenceScore++;
    }

    const note = VoiceParserService.extractNote(trimmed);
    const confidence = Math.min(confidenceScore / maxScore, 1.0);

    const result: ParsedRecord = {
      amount: amountResult,
      type: categoryResult ? categoryResult.type : null,
      categoryId: null,
      categoryName: categoryResult ? categoryResult.name : null,
      date: dateResult,
      note: note,
      confidence: confidence,
      rawText: text
    };
    return result;
  }

  private static extractAmount(text: string): number | null {
    // 匹配阿拉伯数字 + 货币单位
    const numPattern = /(\d+(?:\.\d{1,2})?)\s*[块钱元]/;
    const numMatch = text.match(numPattern);
    if (numMatch) {
      const amount = parseFloat(numMatch[1]);
      if (!isNaN(amount) && amount > 0) {
        return amount;
      }
    }

    // 匹配 "花了XX" 等
    const spendPattern = /[花了用付出转][了]?\s*(\d+(?:\.\d{1,2})?)/;
    const spendMatch = text.match(spendPattern);
    if (spendMatch) {
      const amount = parseFloat(spendMatch[1]);
      if (!isNaN(amount) && amount > 0) {
        return amount;
      }
    }

    // 匹配中文数字
    const cnPattern = /([一二两三四五六七八九十百千万]+)\s*[块钱元]/;
    const cnMatch = text.match(cnPattern);
    if (cnMatch) {
      const amount = VoiceParserService.parseChineseNumber(cnMatch[1]);
      if (amount !== null && amount > 0) {
        return amount;
      }
    }

    return null;
  }

  private static parseChineseNumber(cnStr: string): number | null {
    if (cnStr.length === 1) {
      const val = CHINESE_DIGIT_MAP[cnStr];
      return val !== undefined ? val : null;
    }

    if (cnStr.length === 2) {
      const first = cnStr[0];
      const second = cnStr[1];
      const firstVal = CHINESE_DIGIT_MAP[first];

      if (second === '十') {
        return (firstVal !== undefined ? firstVal : 1) * 10;
      }
      if (first === '十') {
        const secondVal = CHINESE_DIGIT_MAP[second];
        return 10 + (secondVal !== undefined ? secondVal : 0);
      }
      if (second === '百') {
        return (firstVal !== undefined ? firstVal : 1) * 100;
      }
      if (second === '千') {
        return (firstVal !== undefined ? firstVal : 1) * 1000;
      }
      if (second === '万') {
        return (firstVal !== undefined ? firstVal : 1) * 10000;
      }
    }

    return null;
  }

  private static matchCategory(text: string): CategoryMatchResult | null {
    // 检查收入
    for (let i = 0; i < INCOME_KEYWORDS.length; i++) {
      const item = INCOME_KEYWORDS[i];
      for (let j = 0; j < item.keywords.length; j++) {
        const kw = item.keywords[j];
        if (text.includes(kw)) {
          const result: CategoryMatchResult = { name: item.name, type: RecordType.INCOME };
          return result;
        }
      }
    }

    // 匹配支出分类
    let bestScore = 0;
    let bestName = '';

    for (let i = 0; i < EXPENSE_KEYWORDS.length; i++) {
      const item = EXPENSE_KEYWORDS[i];
      let score = 0;
      for (let j = 0; j < item.keywords.length; j++) {
        const kw = item.keywords[j];
        if (text.includes(kw)) {
          score += kw.length;
        }
      }
      if (score > bestScore) {
        bestScore = score;
        bestName = item.name;
      }
    }

    const spendWords = ['花', '买', '付', '消费', '支出', '用了'];
    let hasSpendWord = false;
    for (let i = 0; i < spendWords.length; i++) {
      if (text.includes(spendWords[i])) {
        hasSpendWord = true;
        break;
      }
    }

    if (bestScore > 0) {
      const result: CategoryMatchResult = { name: bestName, type: RecordType.EXPENSE };
      return result;
    }

    if (hasSpendWord) {
      const result: CategoryMatchResult = { name: '其他', type: RecordType.EXPENSE };
      return result;
    }

    return null;
  }

  private static inferDate(text: string): number | null {
    for (let i = 0; i < DATE_KEYWORDS.length; i++) {
      const item = DATE_KEYWORDS[i];
      if (text.includes(item.keyword)) {
        const date = item.dateFn();
        return new Date(date.getFullYear(), date.getMonth(), date.getDate()).getTime();
      }
    }

    const datePattern = /(\d{1,2})月(\d{1,2})[日号]/;
    const match = text.match(datePattern);
    if (match) {
      const matchMonth = parseInt(match[1]);
      const matchDay = parseInt(match[2]);
      const now = new Date();
      if (matchMonth >= 1 && matchMonth <= 12 && matchDay >= 1 && matchDay <= 31) {
        return new Date(now.getFullYear(), matchMonth - 1, matchDay).getTime();
      }
    }

    return null;
  }

  private static extractNote(text: string): string {
    let note = text;

    // 去掉金额表达
    note = note.replace(/\d+(?:\.\d{1,2})?\s*[块钱元]/g, '');
    note = note.replace(/[花了用付出转][了]?\s*\d+(?:\.\d{1,2})?/g, '');
    note = note.replace(/[一二两三四五六七八九十百千万]+\s*[块钱元]/g, '');

    // 去掉日期表达
    note = note.replace(/今天|昨天|前天/g, '');
    note = note.replace(/\d{1,2}月\d{1,2}[日号]/g, '');

    // 去掉消费动词
    note = note.replace(/花了?|买了?|付了?|用了?|消费了?|支出/g, '');

    return note.trim();
  }
}

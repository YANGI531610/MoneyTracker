import { RecordType } from '../model/RecordType';

/**
 * 语音解析后的记账数据
 */
export interface ParsedRecord {
  amount: number | null;
  type: RecordType | null;
  categoryId: number | null;
  categoryName: string | null;
  date: number | null;      // 时间戳
  note: string;
  confidence: number;       // 0.0 ~ 1.0
  rawText: string;          // 原始识别文本
}

/**
 * 分类关键词映射（分类名 → 关键词列表）
 * 使用数字ID作为临时映射，运行时从数据库加载
 */
const EXPENSE_KEYWORDS: Array<[string, string[]]> = [
  ['餐饮', ['吃', '饭', '早餐', '午餐', '晚餐', '外卖', '奶茶', '咖啡', '火锅', '烧烤', '聚餐', '水果', '零食', '饮料', '面包', '蛋糕', '酒']],
  ['交通', ['打车', '地铁', '公交', '加油', '停车', '高铁', '机票', '火车', '出租车', '滴滴', '共享单车', '骑行']],
  ['购物', ['买', '衣服', '鞋子', '淘宝', '京东', '超市', '日用品', '化妆品', '数码', '手机', '电脑', '书', '礼物']],
  ['娱乐', ['看电影', 'KTV', '唱歌', '游戏', '旅游', '门票', '演唱会', '演出', '酒吧', '健身', '运动']],
  ['居住', ['房租', '水电', '物业', '维修', '装修', '暖气', '燃气', '搬家']],
  ['通讯', ['话费', '流量', '网费', '宽带', '电话费']],
  ['医疗', ['看病', '药', '挂号', '体检', '医院', '诊所']],
  ['其他', []], // 兜底分类
];

const INCOME_KEYWORDS: Array<[string, string[]]> = [
  ['工资', ['工资', '薪水', '发工资', '奖金', '年终奖']],
  ['兼职', ['兼职', '副业', '外包', '接单']],
  ['理财', ['理财', '利息', '股票', '基金', '分红', '房租收入', '投资收益']],
  ['其他', []], // 兜底分类
];

/**
 * 日期关键词
 */
const DATE_KEYWORDS: Array<[string, (match: RegExpMatchArray) => Date]> = [
  ['今天', () => new Date()],
  ['昨天', () => {
    const d = new Date();
    d.setDate(d.getDate() - 1);
    return d;
  }],
  ['前天', () => {
    const d = new Date();
    d.setDate(d.getDate() - 2);
    return d;
  }],
];

/**
 * 语音文本解析服务
 * 将语音识别的自然语言文本解析为结构化记账数据
 */
export class VoiceParserService {
  /**
   * 解析语音文本
   * @param text 语音识别后的文本
   * @returns 解析结果
   */
  static parse(text: string): ParsedRecord {
    const trimmed = text.trim();
    if (!trimmed) {
      return {
        amount: null,
        type: null,
        categoryId: null,
        categoryName: null,
        date: null,
        note: '',
        confidence: 0,
        rawText: text
      };
    }

    let confidenceScore = 0;
    const maxScore = 3; // 金额、分类、日期各1分

    // 1. 提取金额
    const amountResult = VoiceParserService.extractAmount(trimmed);
    if (amountResult !== null) confidenceScore++;

    // 2. 判断收入/支出 + 匹配分类
    const categoryResult = VoiceParserService.matchCategory(trimmed);
    if (categoryResult !== null) confidenceScore++;

    // 3. 推断日期
    const dateResult = VoiceParserService.inferDate(trimmed);
    if (dateResult !== null) confidenceScore++;

    // 4. 提取备注（去掉已匹配的部分）
    const note = VoiceParserService.extractNote(trimmed);

    return {
      amount: amountResult,
      type: categoryResult?.type ?? null,
      categoryId: null, // 需要后续根据 categoryName 从数据库匹配
      categoryName: categoryResult?.name ?? null,
      date: dateResult,
      note,
      confidence: Math.min(confidenceScore / maxScore, 1.0),
      rawText: text
    };
  }

  /**
   * 提取金额 — 支持 "50块"、"12.5元"、"一百块" 等表达
   */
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

    // 匹配 "花了XX"、"用了XX" 等表达
    const spendPattern = /[花了用付出转][了]?\s*(\d+(?:\.\d{1,2})?)/;
    const spendMatch = text.match(spendPattern);
    if (spendMatch) {
      const amount = parseFloat(spendMatch[1]);
      if (!isNaN(amount) && amount > 0) {
        return amount;
      }
    }

    // 匹配中文数字（简单处理）
    const chineseNumMap: Record<string, number> = {
      '一': 1, '二': 2, '两': 2, '三': 3, '四': 4, '五': 5,
      '六': 6, '七': 7, '八': 8, '九': 9, '十': 10,
      '百': 100, '千': 1000, '万': 10000
    };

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

  /**
   * 解析中文数字（简化版，仅处理常见记账金额）
   */
  private static parseChineseNumber(cnStr: string): number | null {
    // 处理 "五十"、"一百"、"一千"、"一万" 等
    if (cnStr.length === 1) {
      const map: Record<string, number> = {
        '一': 1, '二': 2, '两': 2, '三': 3, '四': 4, '五': 5,
        '六': 6, '七': 7, '八': 8, '九': 9, '十': 10
      };
      return map[cnStr] ?? null;
    }

    // "五十块" → 50
    if (cnStr.length === 2) {
      const first = cnStr[0];
      const second = cnStr[1];

      const digitMap: Record<string, number> = {
        '一': 1, '二': 2, '两': 2, '三': 3, '四': 4, '五': 5,
        '六': 6, '七': 7, '八': 8, '九': 9
      };

      if (second === '十') {
        return (digitMap[first] ?? 1) * 10;
      }
      if (first === '十') {
        return 10 + (digitMap[second] ?? 0);
      }
      if (second === '百') {
        return (digitMap[first] ?? 1) * 100;
      }
      if (second === '千') {
        return (digitMap[first] ?? 1) * 1000;
      }
      if (second === '万') {
        return (digitMap[first] ?? 1) * 10000;
      }
    }

    return null;
  }

  /**
   * 匹配分类 — 通过关键词打分
   * @returns 匹配到的分类名和类型
   */
  private static matchCategory(text: string): { name: string; type: RecordType } | null {
    let bestScore = 0;
    let bestName = '';
    let bestType = RecordType.EXPENSE;

    // 先判断是否有收入关键词
    const incomeKeywords = INCOME_KEYWORDS.find(([_, keywords]) =>
      keywords.some(kw => text.includes(kw))
    );
    if (incomeKeywords) {
      return { name: incomeKeywords[0], type: RecordType.INCOME };
    }

    // 匹配支出分类
    for (const [name, keywords] of EXPENSE_KEYWORDS) {
      let score = 0;
      for (const kw of keywords) {
        if (text.includes(kw)) {
          score += kw.length; // 更长的关键词匹配权重更高
        }
      }
      if (score > bestScore) {
        bestScore = score;
        bestName = name;
      }
    }

    // 如果有消费相关词，默认支出
    const spendWords = ['花', '买', '付', '消费', '支出', '用了'];
    const hasSpendWord = spendWords.some(w => text.includes(w));

    if (bestScore > 0) {
      return { name: bestName, type: RecordType.EXPENSE };
    }

    // 有消费词但没匹配到具体分类，默认"其他支出"
    if (hasSpendWord) {
      return { name: '其他', type: RecordType.EXPENSE };
    }

    return null;
  }

  /**
   * 推断日期 — 支持 "今天"、"昨天"、"X月X日"
   */
  private static inferDate(text: string): number | null {
    // 匹配关键词
    for (const [keyword, dateFn] of DATE_KEYWORDS) {
      if (text.includes(keyword)) {
        const date = dateFn([]);
        return new Date(date.getFullYear(), date.getMonth(), date.getDate()).getTime();
      }
    }

    // 匹配 "X月X日" 或 "X月X号"
    const datePattern = /(\d{1,2})月(\d{1,2})[日号]/;
    const match = text.match(datePattern);
    if (match) {
      const month = parseInt(match[1]);
      const day = parseInt(match[2]);
      const now = new Date();
      if (month >= 1 && month <= 12 && day >= 1 && day <= 31) {
        return new Date(now.getFullYear(), month - 1, day).getTime();
      }
    }

    return null;
  }

  /**
   * 提取备注 — 去掉已匹配的金额和日期信息后的剩余文本
   */
  private static extractNote(text: string): string {
    let note = text;

    // 去掉金额相关表达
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

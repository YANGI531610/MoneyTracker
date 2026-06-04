/**
 * 金额输入组件
 * 限制输入格式：最多9位整数 + 2位小数
 */
@Component
export struct AmountInput {
  @Link amount: string;
  @Prop placeholder: string = '0.00';
  @Prop fontSize: number = 36;

  /**
   * 校验并过滤金额输入
   */
  private validateAmount(input: string): string {
    // 去掉非数字和小数点的字符
    let cleaned = input.replace(/[^\d.]/g, '');

    // 确保只有一个小数点
    const dotIndex = cleaned.indexOf('.');
    if (dotIndex !== -1) {
      const before = cleaned.substring(0, dotIndex + 1);
      const after = cleaned.substring(dotIndex + 1).replace(/\./g, '');
      cleaned = before + after;

      // 限制小数点后2位
      if (after.length > 2) {
        cleaned = before + after.substring(0, 2);
      }
    }

    // 限制整数部分最多9位
    const parts = cleaned.split('.');
    if (parts[0].length > 9) {
      parts[0] = parts[0].substring(0, 9);
      cleaned = parts.join('.');
    }

    return cleaned;
  }

  /**
   * 获取金额数值
   */
  getValue(): number {
    const parsed = parseFloat(this.amount);
    return isNaN(parsed) ? 0 : parsed;
  }

  build() {
    TextInput({ text: this.amount, placeholder: this.placeholder })
      .type(InputType.Number)
      .fontSize(this.fontSize)
      .fontWeight(FontWeight.Bold)
      .textAlign(TextAlign.Center)
      .maxLength(12)
      .backgroundColor(Color.Transparent)
      .border({ width: 0 })
      .onChange((value: string) => {
        this.amount = this.validateAmount(value);
      })
  }
}

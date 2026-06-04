import { PieSlice } from '../service/StatisticsService';

/**
 * 饼图（甜甜圈图）自定义组件
 * 使用 Canvas 绘制
 */
@Component
export struct PieChart {
  @Prop slices: PieSlice[] = [];
  @Prop radius: number = 110;
  @Prop centerText: string = '0';
  @Prop showLegend: boolean = true;
  @Prop title: string = '';

  private settings: RenderingContextSettings = new RenderingContextSettings(true);
  private ctx: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings);

  // 🔑 用状态标记触发重绘
  @State private drawFlag: number = 0;

  @Watch('onSlicesChange')
  onSlicesChange(): void {
    this.drawFlag++;
  }

  /**
   * 绘制饼图
   */
  private drawPieChart(): void {
    const ctx = this.ctx;
    const centerX = this.radius + 30;
    const centerY = this.radius + 20;
    const total = this.slices.reduce((sum, s) => sum + s.value, 0);

    // 清除画布
    ctx.clearRect(0, 0, (this.radius + 30) * 2, (this.radius + 20) * 2);

    // 无数据时显示灰色圆圈
    if (this.slices.length === 0 || total === 0) {
      ctx.beginPath();
      ctx.arc(centerX, centerY, this.radius * 0.7, 0, 2 * Math.PI);
      ctx.fillStyle = '#F0F0F0';
      ctx.fill();
      ctx.closePath();
      this.drawCenterText(centerX, centerY, this.centerText);
      return;
    }

    let startAngle = -Math.PI / 2; // 从12点钟方向开始

    for (const slice of this.slices) {
      const sweepAngle = (slice.value / total) * 2 * Math.PI;

      // 绘制扇形
      ctx.beginPath();
      ctx.moveTo(centerX, centerY);
      ctx.arc(centerX, centerY, this.radius, startAngle, startAngle + sweepAngle);
      ctx.closePath();
      ctx.fillStyle = slice.color;
      ctx.fill();

      // 扇形边框
      ctx.strokeStyle = '#FFFFFF';
      ctx.lineWidth = 2;
      ctx.stroke();

      // 绘制标签线（仅当扇区足够大时）
      if (slice.percentage > 5) {
        this.drawSliceLabel(ctx, centerX, centerY, startAngle, sweepAngle, slice);
      }

      startAngle += sweepAngle;
    }

    // 绘制中心圆（甜甜圈效果）
    ctx.beginPath();
    ctx.arc(centerX, centerY, this.radius * 0.58, 0, 2 * Math.PI);
    ctx.fillStyle = '#FFFFFF';
    ctx.fill();
    ctx.closePath();

    // 绘制中心文字
    this.drawCenterText(centerX, centerY, this.centerText);
  }

  /**
   * 绘制中心文字
   */
  private drawCenterText(cx: number, cy: number, text: string): void {
    const ctx = this.ctx;
    ctx.font = '20px sans-serif';
    ctx.fillStyle = '#333333';
    ctx.textAlign = 'center';
    ctx.textBaseline = 'middle';
    ctx.fillText(text, cx, cy);
  }

  /**
   * 绘制扇区标签
   */
  private drawSliceLabel(
    ctx: CanvasRenderingContext2D,
    cx: number,
    cy: number,
    startAngle: number,
    sweepAngle: number,
    slice: PieSlice
  ): void {
    const midAngle = startAngle + sweepAngle / 2;
    const labelRadius = this.radius * 0.82;
    const labelX = cx + Math.cos(midAngle) * labelRadius;
    const labelY = cy + Math.sin(midAngle) * labelRadius;

    ctx.font = '10px sans-serif';
    ctx.fillStyle = '#FFFFFF';
    ctx.textAlign = 'center';
    ctx.textBaseline = 'middle';
    ctx.fillText(`${Math.round(slice.percentage)}%`, labelX, labelY);
  }

  build() {
    Column() {
      if (this.title) {
        Text(this.title)
          .fontSize(16)
          .fontWeight(600)
          .fontColor('#333333')
          .margin({ bottom: 8 })
      }

      // Canvas 饼图
      Canvas(this.ctx)
        .width((this.radius + 30) * 2)
        .height((this.radius + 20) * 2)
        .onReady(() => {
          this.drawPieChart();
        })
        .onAreaChange(() => {
          this.drawPieChart();
        })

      // 通过额外状态确保数据变更时重绘
      if (this.drawFlag >= 0) {
        // 这个 Text 仅用于触发 build 重绘，不可见
        Text('')
          .width(0)
          .height(0)
      }

      // 图例列表
      if (this.showLegend && this.slices.length > 0) {
        Column() {
          ForEach(this.slices, (item: PieSlice) => {
            Row() {
              // 颜色方块
              Row()
                .width(12)
                .height(12)
                .backgroundColor(item.color)
                .borderRadius(2)
                .margin({ right: 8 })

              // 分类名
              Text(item.label)
                .fontSize(13)
                .fontColor('#333333')
                .layoutWeight(1)

              // 金额
              Text(item.value.toFixed(2))
                .fontSize(13)
                .fontWeight(500)
                .fontColor('#333333')
                .margin({ right: 8 })

              // 百分比
              Text(`${item.percentage.toFixed(1)}%`)
                .fontSize(12)
                .fontColor('#999999')
            }
            .width('100%')
            .padding({ top: 6, bottom: 6 })
          })
        }
        .width('100%')
        .padding({ left: 16, right: 16 })
        .margin({ top: 8 })
      }
    }
    .width('100%')
    .alignItems(HorizontalAlign.Center)
  }
}

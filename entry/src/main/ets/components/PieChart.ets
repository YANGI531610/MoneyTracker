import { PieSlice } from '../service/StatisticsService';

@Component
export struct PieChart {
  @Prop slices: PieSlice[] = [];
  @Prop radius: number = 110;
  @Prop centerText: string = '0';
  @Prop showLegend: boolean = true;
  @Prop title: string = '';

  private settings: RenderingContextSettings = new RenderingContextSettings(true);
  private ctx: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings);

  build() {
    Column() {
      if (this.title) {
        Text(this.title)
          .fontSize(16)
          .fontWeight(600)
          .fontColor('#333333')
          .margin({ bottom: 8 })
      }

      Canvas(this.ctx)
        .width((this.radius + 30) * 2)
        .height((this.radius + 20) * 2)
        .onReady(() => {
          this.drawPieChart();
        })
        .onAreaChange(() => {
          this.drawPieChart();
        })

      if (this.showLegend && this.slices.length > 0) {
        Column() {
          ForEach(this.slices, (item: PieSlice) => {
            Row() {
              Row()
                .width(12)
                .height(12)
                .backgroundColor(item.color)
                .borderRadius(2)
                .margin({ right: 8 })

              Text(item.label)
                .fontSize(13)
                .fontColor('#333333')
                .layoutWeight(1)

              Text(item.value.toFixed(2))
                .fontSize(13)
                .fontWeight(500)
                .fontColor('#333333')
                .margin({ right: 8 })

              Text(item.percentage.toFixed(1) + '%')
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

  private drawPieChart(): void {
    const ctx = this.ctx;
    const centerX = this.radius + 30;
    const centerY = this.radius + 20;
    const total = this.slices.reduce((sum: number, s: PieSlice) => sum + s.value, 0);

    ctx.clearRect(0, 0, (this.radius + 30) * 2, (this.radius + 20) * 2);

    if (this.slices.length === 0 || total === 0) {
      ctx.beginPath();
      ctx.arc(centerX, centerY, this.radius * 0.7, 0, 2 * Math.PI);
      ctx.fillStyle = '#F0F0F0';
      ctx.fill();
      ctx.closePath();
      this.drawCenterText(centerX, centerY, this.centerText);
      return;
    }

    let startAngle = -Math.PI / 2;

    for (let i = 0; i < this.slices.length; i++) {
      const slice = this.slices[i];
      const sweepAngle = (slice.value / total) * 2 * Math.PI;

      ctx.beginPath();
      ctx.moveTo(centerX, centerY);
      ctx.arc(centerX, centerY, this.radius, startAngle, startAngle + sweepAngle);
      ctx.closePath();
      ctx.fillStyle = slice.color;
      ctx.fill();

      ctx.strokeStyle = '#FFFFFF';
      ctx.lineWidth = 2;
      ctx.stroke();

      if (slice.percentage > 5) {
        this.drawSliceLabel(ctx, centerX, centerY, startAngle, sweepAngle, slice);
      }

      startAngle += sweepAngle;
    }

    ctx.beginPath();
    ctx.arc(centerX, centerY, this.radius * 0.58, 0, 2 * Math.PI);
    ctx.fillStyle = '#FFFFFF';
    ctx.fill();
    ctx.closePath();

    this.drawCenterText(centerX, centerY, this.centerText);
  }

  private drawCenterText(cx: number, cy: number, text: string): void {
    const ctx = this.ctx;
    ctx.font = '20px sans-serif';
    ctx.fillStyle = '#333333';
    ctx.textAlign = 'center';
    ctx.textBaseline = 'middle';
    ctx.fillText(text, cx, cy);
  }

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
    ctx.fillText(Math.round(slice.percentage) + '%', labelX, labelY);
  }
}

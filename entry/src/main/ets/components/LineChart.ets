@Component
export struct LineChart {
  @Prop dataPoints: number[] = [];
  @Prop labels: string[] = [];
  @Prop lineColor: string = '#007AFF';
  @Prop unit: string = '';
  private settings: RenderingContextSettings = new RenderingContextSettings(true);
  private canvasContext: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings);

  build() {
    Column() {
      if (this.dataPoints.length > 0) {
        Canvas(this.canvasContext)
          .width('100%')
          .height(200)
          .backgroundColor('#F8F9FA')
          .borderRadius(12)
          .margin({ bottom: 10 })
          .onReady(() => {
            this.drawChart();
          })

        Row() {
          ForEach(this.labels, (label: string) => {
            Text(label)
              .fontSize(11)
              .fontColor('#999999')
              .layoutWeight(1)
              .textAlign(TextAlign.Center)
          }, (item: string, index: number) => index.toString())
        }
        .width('100%')
        .margin({ top: 5 })

        if (this.unit.length > 0) {
          Text(`单位: ${this.unit}`)
            .fontSize(11)
            .fontColor('#CCCCCC')
            .width('100%')
            .textAlign(TextAlign.End)
            .margin({ top: 5 })
        }
      } else {
        Column() {
          Text('暂无数据')
            .fontSize(14)
            .fontColor('#999999')
        }
        .width('100%')
        .height(200)
        .backgroundColor('#F8F9FA')
        .borderRadius(12)
        .justifyContent(FlexAlign.Center)
      }
    }
    .width('100%')
  }

  private drawChart(): void {
    if (this.dataPoints.length < 2) return;

    const width = this.canvasContext.width;
    const height = this.canvasContext.height;
    const paddingLeft: number = 30;
    const paddingRight: number = 20;
    const paddingTop: number = 15;
    const paddingBottom: number = 20;
    const graphWidth = width - paddingLeft - paddingRight;
    const graphHeight = height - paddingTop - paddingBottom;

    this.canvasContext.clearRect(0, 0, width, height);

    const maxValue = Math.max(...this.dataPoints) + 2;
    const minValue = Math.min(...this.dataPoints) - 1;
    const valueRange = maxValue - minValue;

    this.canvasContext.beginPath();
    this.canvasContext.strokeStyle = '#E5E5E5';
    this.canvasContext.fillStyle = '#666666';
    this.canvasContext.font = '11px sans-serif';

    for (let i = 0; i <= 4; i++) {
      const yPercent = i / 4;
      const y = paddingTop + graphHeight * (1 - yPercent);
      const value = minValue + valueRange * yPercent;

      this.canvasContext.beginPath();
      this.canvasContext.moveTo(paddingLeft, y);
      this.canvasContext.lineTo(width - paddingRight, y);
      this.canvasContext.stroke();

      this.canvasContext.fillText(value.toFixed(1), 5, y + 4);
    }

    this.canvasContext.beginPath();
    this.canvasContext.strokeStyle = this.lineColor;
    this.canvasContext.lineWidth = 2;

    const stepX = graphWidth / (this.dataPoints.length - 1);

    for (let i = 0; i < this.dataPoints.length; i++) {
      const x = paddingLeft + i * stepX;
      const yPercent = (this.dataPoints[i] - minValue) / valueRange;
      const y = paddingTop + graphHeight * (1 - yPercent);

      if (i === 0) {
        this.canvasContext.moveTo(x, y);
      } else {
        this.canvasContext.lineTo(x, y);
      }
    }
    this.canvasContext.stroke();

    this.canvasContext.fillStyle = this.lineColor;
    for (let i = 0; i < this.dataPoints.length; i++) {
      const x = paddingLeft + i * stepX;
      const yPercent = (this.dataPoints[i] - minValue) / valueRange;
      const y = paddingTop + graphHeight * (1 - yPercent);

      this.canvasContext.beginPath();
      this.canvasContext.arc(x, y, 4, 0, 2 * Math.PI);
      this.canvasContext.fill();

      this.canvasContext.fillStyle = '#333333';
      this.canvasContext.font = '10px sans-serif';
      this.canvasContext.fillText(this.dataPoints[i].toFixed(1), x - 8, y - 6);
      this.canvasContext.fillStyle = this.lineColor;
    }
  }
}
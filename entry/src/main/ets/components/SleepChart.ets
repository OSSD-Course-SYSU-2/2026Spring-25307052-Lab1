import { HealthRecord } from '../utils/StorageUtil';

@Component
export struct SleepChart {
  @Prop records: HealthRecord[] = [];
  private settings: RenderingContextSettings = new RenderingContextSettings(true);
  private canvasContext: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings);

  build() {
    Column() {
      if (this.records.length >= 2) {
        Canvas(this.canvasContext)
          .width('100%')
          .height(220)
          .backgroundColor('#F8F9FA')
          .borderRadius(16)
          .margin({ bottom: 12 })
          .onReady(() => {
            this.drawChart();
          })

        Row() {
          ForEach(this.records, (record: HealthRecord) => {
            Text(record.date.substring(5))
              .fontSize(11)
              .fontColor('#999999')
              .layoutWeight(1)
              .textAlign(TextAlign.Center)
          })
        }
        .width('100%')
        .margin({ top: 5, bottom: 10 })
      } else {
        Column() {
          Text('😴')
            .fontSize(48)
            .margin({ bottom: 16 })
          Text('需要至少2天数据')
            .fontSize(16)
            .fontColor('#999999')
          Text('才能显示睡眠趋势图')
            .fontSize(14)
            .fontColor('#CCCCCC')
            .margin({ top: 8 })
        }
        .width('100%')
        .height(200)
        .justifyContent(FlexAlign.Center)
        .backgroundColor('#F8F9FA')
        .borderRadius(16)
      }
    }
    .width('100%')
    .backgroundColor(Color.White)
    .borderRadius(16)
    .padding(16)
  }

  private drawChart(): void {
    if (this.records.length < 2) {
      return;
    }

    const width: number = this.canvasContext.width;
    const height: number = this.canvasContext.height;
    if (width === 0 || height === 0) {
      return;
    }

    const paddingLeft: number = 35;
    const paddingRight: number = 25;
    const paddingTop: number = 15;
    const paddingBottom: number = 20;
    const graphWidth: number = width - paddingLeft - paddingRight;
    const graphHeight: number = height - paddingTop - paddingBottom;

    this.canvasContext.clearRect(0, 0, width, height);

    const sleeps: number[] = [];
    for (let i = 0; i < this.records.length; i++) {
      sleeps.push(this.records[i].sleepHours);
    }
    const maxSleep: number = Math.max(...sleeps) + 1;
    const minSleep: number = Math.min(...sleeps) - 1;
    const range: number = maxSleep - minSleep;

    this.canvasContext.beginPath();
    this.canvasContext.strokeStyle = '#E5E5E5';
    this.canvasContext.fillStyle = '#666666';
    this.canvasContext.font = '11px sans-serif';

    for (let i = 0; i <= 4; i++) {
      const yPercent: number = i / 4;
      const y: number = paddingTop + graphHeight * (1 - yPercent);
      const value: number = minSleep + range * yPercent;

      this.canvasContext.beginPath();
      this.canvasContext.moveTo(paddingLeft, y);
      this.canvasContext.lineTo(width - paddingRight, y);
      this.canvasContext.stroke();

      this.canvasContext.fillText(value.toFixed(1), 5, y + 4);
    }

    this.canvasContext.beginPath();
    this.canvasContext.strokeStyle = '#34C759';
    this.canvasContext.lineWidth = 2.5;

    const stepX: number = graphWidth / (this.records.length - 1);

    for (let i = 0; i < this.records.length; i++) {
      const x: number = paddingLeft + i * stepX;
      const yPercent: number = (this.records[i].sleepHours - minSleep) / range;
      const y: number = paddingTop + graphHeight * (1 - yPercent);

      if (i === 0) {
        this.canvasContext.moveTo(x, y);
      } else {
        this.canvasContext.lineTo(x, y);
      }
    }
    this.canvasContext.stroke();

    this.canvasContext.fillStyle = '#34C759';
    for (let i = 0; i < this.records.length; i++) {
      const x: number = paddingLeft + i * stepX;
      const yPercent: number = (this.records[i].sleepHours - minSleep) / range;
      const y: number = paddingTop + graphHeight * (1 - yPercent);

      this.canvasContext.beginPath();
      this.canvasContext.arc(x, y, 5, 0, 2 * Math.PI);
      this.canvasContext.fill();

      this.canvasContext.fillStyle = '#333333';
      this.canvasContext.font = '10px sans-serif';
      this.canvasContext.fillText(this.records[i].sleepHours.toFixed(1), x - 10, y - 8);
      this.canvasContext.fillStyle = '#34C759';
    }
  }
}
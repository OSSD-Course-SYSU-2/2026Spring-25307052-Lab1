import { common } from '@kit.AbilityKit';
import { StorageUtil } from '../utils/StorageUtil';
import { COLORS, RADIUS, SHADOWS } from '../common/Theme';

@Component
export struct WeeklyReportDialog {
  @State visible: boolean = false;
  @State weightTrend: string = '';
  @State sleepAvg: number = 0;
  @State stepsAvg: number = 0;
  @State moodAvg: number = 0;
  @State hasData: boolean = false;
  private context = getContext() as common.UIAbilityContext;

  show() {
    this.generateReport();
    this.visible = true;
  }

  async generateReport() {
    let records = await StorageUtil.getAllRecords(this.context);
    let last7Days = records.slice(0, Math.min(7, records.length));

    if (last7Days.length === 0) {
      this.hasData = false;
      return;
    }

    this.hasData = true;
    let weights: number[] = [];
    let sleeps: number[] = [];
    let steps: number[] = [];
    let moods: number[] = [];

    for (let i = 0; i < last7Days.length; i++) {
      weights.push(last7Days[i].weight);
      sleeps.push(last7Days[i].sleepHours);
      steps.push(last7Days[i].steps);
      if (last7Days[i].moodScore > 0) {
        moods.push(last7Days[i].moodScore);
      }
    }

    let weightChange = weights[0] - weights[weights.length - 1];
    if (weightChange > 0) {
      this.weightTrend = `下降 ${weightChange.toFixed(1)}kg`;
    } else if (weightChange < 0) {
      this.weightTrend = `上升 ${(-weightChange).toFixed(1)}kg`;
    } else {
      this.weightTrend = '持平';
    }

    let sleepSum = 0;
    for (let i = 0; i < sleeps.length; i++) {
      sleepSum += sleeps[i];
    }
    this.sleepAvg = sleepSum / sleeps.length;

    let stepsSum = 0;
    for (let i = 0; i < steps.length; i++) {
      stepsSum += steps[i];
    }
    this.stepsAvg = stepsSum / steps.length;

    if (moods.length > 0) {
      let moodSum = 0;
      for (let i = 0; i < moods.length; i++) {
        moodSum += moods[i];
      }
      this.moodAvg = moodSum / moods.length;
    } else {
      this.moodAvg = 0;
    }
  }

  build() {
    Stack() {
      // 背景遮罩
      if (this.visible) {
        Column()
          .width('100%')
          .height('100%')
          .backgroundColor('rgba(0,0,0,0.5)')
          .onClick(() => { this.visible = false })
      }

      // 弹窗内容
      if (this.visible) {
        Column() {
          Text('📊 健康周报')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor(COLORS.primary)
            .margin({ bottom: 20 })

          if (this.hasData) {
            Scroll() {
              Column() {
                this.ReportItem('⚖️ 体重趋势', this.weightTrend, COLORS.primary)
                this.ReportItem('😴 平均睡眠', this.sleepAvg.toFixed(1) + ' 小时', COLORS.secondary)
                this.ReportItem('👣 平均步数', Math.floor(this.stepsAvg).toString() + ' 步', COLORS.success)
                if (this.moodAvg > 0) {
                  this.ReportItem('😊 平均情绪', this.moodAvg.toFixed(1) + '/10', '#9C27B0')
                }

                Divider().margin({ top: 20, bottom: 20 })

                Text('小贴士')
                  .fontSize(16)
                  .fontWeight(FontWeight.Bold)
                  .margin({ bottom: 8 })
                  .alignSelf(ItemAlign.Start)

                Text(this.getTip())
                  .fontSize(14)
                  .fontColor(COLORS.textSecondary)
                  .margin({ bottom: 20 })
              }
              .padding(20)
            }
            .layoutWeight(1)
          } else {
            Column() {
              Text('暂无足够数据')
                .fontSize(16)
                .fontColor(COLORS.textSecondary)
                .margin({ top: 40, bottom: 40 })
            }
            .layoutWeight(1)
          }

          Button('关闭')
            .width('90%')
            .height(44)
            .backgroundColor(COLORS.primary)
            .borderRadius(RADIUS.button)
            .onClick(() => { this.visible = false })
            .margin({ top: 20, bottom: 16 })
        }
        .width('85%')
        .height(500)
        .backgroundColor(COLORS.cardBg)
        .borderRadius(RADIUS.card)
        .shadow(SHADOWS.card)
      }
    }
    .width('100%')
    .height('100%')
    .position({ x: 0, y: 0 })
  }

  @Builder
  ReportItem(label: string, value: string, color: string) {
    Row() {
      Text(label)
        .fontSize(16)
        .fontColor(COLORS.textSecondary)
      Blank()
      Text(value)
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor(color)
    }
    .width('100%')
    .padding({ top: 8, bottom: 8 })
  }

  getTip(): string {
    if (this.sleepAvg < 7) {
      return '⚠️ 本周睡眠不足，建议每晚睡足7-8小时';
    } else if (this.stepsAvg < 8000) {
      return '🚶 本周步数偏少，每天多走动有益健康';
    } else if (this.weightTrend.includes('上升')) {
      return '📈 体重有所上升，注意饮食控制';
    } else {
      return '🎉 本周表现不错！继续保持良好的健康习惯';
    }
  }
}
import { HealthCard } from '../components/HealthCard';
import router from '@ohos.router';
import { StorageUtil, HealthRecord, HealthGoals } from '../utils/StorageUtil';
import { common } from '@kit.AbilityKit';

@Entry
@Component
struct Index {
  @State currentRecord: HealthRecord | null = null;
  @State hasData: boolean = false;
  @State totalDays: number = 0;
  @State avgWeight: number = 0;
  @State avgSleep: number = 0;
  @State avgSteps: number = 0;
  @State goals: HealthGoals = { weightGoal: 65, stepsGoal: 8000, sleepGoal: 8 };
  @State weightAdvice: string = '';
  @State stepsAdvice: string = '';
  @State sleepAdvice: string = '';
  @State bloodAdvice: string = '';

  async aboutToAppear() {
    await this.loadData();
  }

  onPageShow() {
    this.loadData();
  }

  async loadData() {
    try {
      let context = getContext() as common.UIAbilityContext;
      let records = await StorageUtil.getAllRecords(context);
      let goals = await StorageUtil.getGoals(context);
      this.goals = goals;

      if (records.length > 0) {
        this.currentRecord = records[0];
        this.hasData = true;
        this.totalDays = records.length;

        let recentRecords = records.slice(0, Math.min(7, records.length));
        let totalWeight = 0;
        let totalSleep = 0;
        let totalSteps = 0;

        for (let i = 0; i < recentRecords.length; i++) {
          totalWeight += recentRecords[i].weight;
          totalSleep += recentRecords[i].sleepHours;
          totalSteps += recentRecords[i].steps;
        }

        this.avgWeight = totalWeight / recentRecords.length;
        this.avgSleep = totalSleep / recentRecords.length;
        this.avgSteps = totalSteps / recentRecords.length;

        this.generateAdvice(this.currentRecord);
      } else {
        this.hasData = false;
      }
    } catch (err) {
      console.error('加载失败: ' + JSON.stringify(err));
    }
  }

  generateAdvice(record: HealthRecord) {
    if (record.weight > this.goals.weightGoal + 2) {
      this.weightAdvice = `⚠️ 体重比目标高 ${(record.weight - this.goals.weightGoal).toFixed(1)}kg，注意饮食和运动`;
    } else if (record.weight < this.goals.weightGoal - 2) {
      this.weightAdvice = `⚠️ 体重比目标低 ${(this.goals.weightGoal - record.weight).toFixed(1)}kg，注意营养补充`;
    } else {
      this.weightAdvice = `✅ 体重在目标范围内，继续保持！`;
    }

    if (record.steps < this.goals.stepsGoal) {
      let diff = this.goals.stepsGoal - record.steps;
      this.stepsAdvice = `⚠️ 今日步数还差 ${diff} 步达到目标，多走动一下`;
    } else {
      this.stepsAdvice = `✅ 步数达标！继续保持活力！`;
    }

    if (record.sleepHours < this.goals.sleepGoal) {
      let diff = (this.goals.sleepGoal - record.sleepHours).toFixed(1);
      this.sleepAdvice = `⚠️ 睡眠不足，建议增加 ${diff} 小时睡眠`;
    } else if (record.sleepHours > this.goals.sleepGoal + 2) {
      this.sleepAdvice = `💡 睡眠时间偏长，注意规律作息`;
    } else {
      this.sleepAdvice = `✅ 睡眠时长良好，保持规律作息`;
    }

    if (record.systolicPressure > 0) {
      if (record.systolicPressure >= 140 || record.diastolicPressure >= 90) {
        this.bloodAdvice = `⚠️ 血压偏高 (${record.systolicPressure}/${record.diastolicPressure})，建议咨询医生`;
      } else if (record.systolicPressure >= 120 || record.diastolicPressure >= 80) {
        this.bloodAdvice = `💡 血压正常偏高，注意低盐饮食`;
      } else {
        this.bloodAdvice = `✅ 血压正常，保持健康生活`;
      }
    }
  }

  build() {
    Column() {
      Row() {
        Text('健康记录')
          .fontSize(28)
          .fontWeight(FontWeight.Bold)
          .layoutWeight(1)

        Button('记录')
          .backgroundColor('#007AFF')
          .margin({ right: 10 })
          .onClick(() => {
            router.pushUrl({ url: 'pages/RecordIndex' });
          })

        Button('历史')
          .backgroundColor('#FF9800')
          .margin({ right: 10 })
          .onClick(() => {
            router.pushUrl({ url: 'pages/HistoryIndex' });
          })

        Button('🎯')
          .backgroundColor('#34C759')
          .width(48)
          .fontSize(24)
          .onClick(() => {
            router.pushUrl({ url: 'pages/GoalSettings' });
          })
      }
      .width('100%')
      .margin({ top: 20, bottom: 20 })

      if (this.hasData && this.currentRecord) {
        Column() {
          Text('📋 健康分析')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .margin({ bottom: 12 })
            .alignSelf(ItemAlign.Start)

          Column() {
            this.AdviceCard('⚖️', this.weightAdvice, '#FF9800')
            this.AdviceCard('👣', this.stepsAdvice, '#2196F3')
            this.AdviceCard('😴', this.sleepAdvice, '#9C27B0')
            if (this.bloodAdvice.length > 0) {
              this.AdviceCard('❤️', this.bloodAdvice, '#F44336')
            }
          }
        }
        .width('100%')
        .backgroundColor('#FFF8E1')
        .borderRadius(16)
        .padding(16)
        .margin({ bottom: 16 })

        Row() {
          this.StatCard('📅 总天数', this.totalDays.toString(), '天')
          this.StatCard('🎯 体重目标', this.goals.weightGoal.toString(), 'kg')
        }
        .width('100%')
        .margin({ bottom: 12 })

        Row() {
          this.StatCard('👣 步数目标', this.goals.stepsGoal.toString(), '步')
          this.StatCard('😴 睡眠目标', this.goals.sleepGoal.toString(), '小时')
        }
        .width('100%')
        .margin({ bottom: 16 })

        Text('最新记录')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .margin({ bottom: 10 })
          .alignSelf(ItemAlign.Start)

        Text(this.currentRecord.date)
          .fontSize(14)
          .fontColor('#666666')
          .margin({ bottom: 10 })
          .alignSelf(ItemAlign.Start)

        HealthCard({ title: '体重', value: this.currentRecord.weight.toString(), unit: 'kg' })
        HealthCard({ title: '心率', value: this.currentRecord.heartRate.toString(), unit: '次/分' })
        HealthCard({ title: '睡眠', value: this.currentRecord.sleepHours.toString(), unit: '小时' })

        if (this.currentRecord.systolicPressure > 0) {
          HealthCard({ title: '血压', value: `${this.currentRecord.systolicPressure}/${this.currentRecord.diastolicPressure}`, unit: 'mmHg' })
        }
        if (this.currentRecord.temperature > 0) {
          HealthCard({ title: '体温', value: this.currentRecord.temperature.toString(), unit: '℃' })
        }
        if (this.currentRecord.waterIntake > 0) {
          HealthCard({ title: '饮水', value: this.currentRecord.waterIntake.toString(), unit: 'ml' })
        }
        if (this.currentRecord.moodScore > 0) {
          HealthCard({ title: '情绪', value: this.currentRecord.moodScore.toString(), unit: '/10' })
        }
        HealthCard({ title: '步数', value: this.currentRecord.steps.toString(), unit: '步' })
      } else {
        Column() {
          Text('暂无健康数据')
            .fontSize(18)
            .fontColor('#999999')
            .margin({ bottom: 20 })
          Text('点击右上角"记录"按钮添加第一条记录')
            .fontSize(14)
            .fontColor('#CCCCCC')
        }
        .width('100%')
        .height('70%')
        .justifyContent(FlexAlign.Center)
      }
    }
    .width('100%')
    .height('100%')
    .padding(20)
    .backgroundColor('#FFFFFF')
  }

  @Builder
  AdviceCard(icon: string, text: string, color: string) {
    Row() {
      Text(icon)
        .fontSize(24)
        .margin({ right: 12 })
      Text(text)
        .fontSize(14)
        .fontColor('#333333')
        .layoutWeight(1)
    }
    .width('100%')
    .padding(12)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .margin({ bottom: 8 })
  }

  @Builder
  StatCard(title: string, value: string, unit: string) {
    Column() {
      Text(title)
        .fontSize(12)
        .fontColor('#999999')
      Text(value)
        .fontSize(24)
        .fontWeight(FontWeight.Bold)
        .fontColor('#007AFF')
        .margin({ top: 4, bottom: 2 })
      Text(unit)
        .fontSize(11)
        .fontColor('#CCCCCC')
    }
    .layoutWeight(1)
    .alignItems(HorizontalAlign.Center)
    .padding(12)
    .backgroundColor('#F0F7FF')
    .borderRadius(12)
    .margin({ left: 4, right: 4 })
  }
}
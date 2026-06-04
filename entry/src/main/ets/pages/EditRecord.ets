import router from '@ohos.router';
import { common } from '@kit.AbilityKit';
import { StorageUtil, HealthRecord } from '../utils/StorageUtil';
import { promptAction } from '@kit.ArkUI';

@Entry
@Component
struct EditRecord {
  @State recordDate: string = '';
  @State weight: string = '';
  @State heartRate: string = '';
  @State sleepHours: string = '';
  @State steps: string = '';
  @State systolicPressure: string = '';
  @State diastolicPressure: string = '';
  @State temperature: string = '';
  @State waterIntake: string = '';
  @State moodScore: string = '';

  async aboutToAppear() {
    let params = router.getParams() as Record<string, string>;
    if (params && params['record']) {
      let record: HealthRecord = JSON.parse(params['record']);
      this.recordDate = record.date;
      this.weight = record.weight.toString();
      this.heartRate = record.heartRate.toString();
      this.sleepHours = record.sleepHours.toString();
      this.steps = record.steps.toString();
      this.systolicPressure = record.systolicPressure?.toString() || '';
      this.diastolicPressure = record.diastolicPressure?.toString() || '';
      this.temperature = record.temperature?.toString() || '';
      this.waterIntake = record.waterIntake?.toString() || '';
      this.moodScore = record.moodScore?.toString() || '';
    }
  }

  async saveRecord() {
    let weightNum = parseFloat(this.weight);
    let heartRateNum = parseInt(this.heartRate);
    let sleepNum = parseFloat(this.sleepHours);
    let stepsNum = parseInt(this.steps);
    let systolicNum = parseInt(this.systolicPressure);
    let diastolicNum = parseInt(this.diastolicPressure);
    let tempNum = parseFloat(this.temperature);
    let waterNum = parseInt(this.waterIntake);
    let moodNum = parseInt(this.moodScore);

    if (isNaN(weightNum) || isNaN(heartRateNum) || isNaN(sleepNum) || isNaN(stepsNum)) {
      promptAction.showToast({ message: '请填写基础指标', duration: 1500 });
      return;
    }

    let context = getContext() as common.UIAbilityContext;
    let record: HealthRecord = {
      date: this.recordDate,
      weight: weightNum,
      heartRate: heartRateNum,
      sleepHours: sleepNum,
      steps: stepsNum,
      systolicPressure: isNaN(systolicNum) ? 0 : systolicNum,
      diastolicPressure: isNaN(diastolicNum) ? 0 : diastolicNum,
      temperature: isNaN(tempNum) ? 0 : tempNum,
      waterIntake: isNaN(waterNum) ? 0 : waterNum,
      moodScore: isNaN(moodNum) ? 0 : moodNum
    };

    await StorageUtil.saveRecord(context, this.recordDate, record);

    promptAction.showToast({ message: '修改成功', duration: 1500 });
    router.back();
  }

  build() {
    Column() {
      Row() {
        Button('取消')
          .onClick(() => {
            router.back();
          })
        Text('编辑记录')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
        Button('保存')
          .onClick(() => {
            this.saveRecord();
          })
      }
      .width('100%')
      .padding(16)

      Scroll() {
        Column() {
          Text(this.recordDate)
            .fontSize(16)
            .fontColor('#666666')
            .padding(16)

          Text('📊 基础指标')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .margin({ top: 8, bottom: 12 })
            .alignSelf(ItemAlign.Start)
            .padding({ left: 16 })

          this.InputItem('体重 (kg)', this.weight, (value: string) => { this.weight = value })
          this.InputItem('心率 (次/分)', this.heartRate, (value: string) => { this.heartRate = value })
          this.InputItem('睡眠 (小时)', this.sleepHours, (value: string) => { this.sleepHours = value })
          this.InputItem('步数', this.steps, (value: string) => { this.steps = value })

          Text('❤️ 血压')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .margin({ top: 16, bottom: 12 })
            .alignSelf(ItemAlign.Start)
            .padding({ left: 16 })

          this.InputItem('高压 (mmHg)', this.systolicPressure, (value: string) => { this.systolicPressure = value })
          this.InputItem('低压 (mmHg)', this.diastolicPressure, (value: string) => { this.diastolicPressure = value })

          Text('🌡️ 其他指标')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .margin({ top: 16, bottom: 12 })
            .alignSelf(ItemAlign.Start)
            .padding({ left: 16 })

          this.InputItem('体温 (℃)', this.temperature, (value: string) => { this.temperature = value })
          this.InputItem('饮水量 (ml)', this.waterIntake, (value: string) => { this.waterIntake = value })
          this.InputItem('情绪评分 (1-10)', this.moodScore, (value: string) => { this.moodScore = value })
        }
        .padding({ bottom: 20 })
      }
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }

  @Builder
  InputItem(label: string, value: string, onChange: (value: string) => void) {
    Row() {
      Text(label)
        .fontSize(14)
        .fontWeight(FontWeight.Medium)
        .width(100)
      TextInput({ text: value, placeholder: `请输入${label}` })
        .layoutWeight(1)
        .height(40)
        .backgroundColor(Color.White)
        .borderRadius(8)
        .onChange(onChange)
    }
    .width('100%')
    .padding({ left: 16, right: 16 })
    .margin({ bottom: 12 })
  }
}
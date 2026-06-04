import router from '@ohos.router';
import promptAction from '@ohos.promptAction';
import { common } from '@kit.AbilityKit';
import { StorageUtil, HealthRecord } from '../utils/StorageUtil';

@Entry
@Component
struct RecordIndex {
  @State inputWeight: string = '';
  @State inputHeartRate: string = '';
  @State inputSleep: string = '';
  @State inputSteps: string = '';
  @State inputSystolic: string = '';
  @State inputDiastolic: string = '';
  @State inputTemperature: string = '';
  @State inputWater: string = '';
  @State inputMood: string = '';

  getTodayDate(): string {
    let now = new Date();
    let year = now.getFullYear();
    let month = (now.getMonth() + 1).toString().padStart(2, '0');
    let day = now.getDate().toString().padStart(2, '0');
    return `${year}-${month}-${day}`;
  }

  build() {
    Column() {
      Row() {
        Button('返回')
          .onClick(() => {
            router.back();
          })
        Text('记录健康数据')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
        Blank().width(40)
      }
      .width('100%')
      .padding(16)

      Scroll() {
        Column() {
          Text(`日期: ${this.getTodayDate()}`)
            .fontSize(16)
            .fontColor('#666666')
            .margin({ bottom: 20 })
            .alignSelf(ItemAlign.Start)

          Text('📊 基础指标')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .margin({ top: 8, bottom: 12 })
            .alignSelf(ItemAlign.Start)

          this.InputItem('体重 (kg)', this.inputWeight, (value: string) => { this.inputWeight = value })
          this.InputItem('心率 (次/分)', this.inputHeartRate, (value: string) => { this.inputHeartRate = value })
          this.InputItem('睡眠 (小时)', this.inputSleep, (value: string) => { this.inputSleep = value })
          this.InputItem('步数', this.inputSteps, (value: string) => { this.inputSteps = value })

          Text('❤️ 血压')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .margin({ top: 16, bottom: 12 })
            .alignSelf(ItemAlign.Start)

          this.InputItem('高压 (mmHg)', this.inputSystolic, (value: string) => { this.inputSystolic = value })
          this.InputItem('低压 (mmHg)', this.inputDiastolic, (value: string) => { this.inputDiastolic = value })

          Text('🌡️ 其他指标')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .margin({ top: 16, bottom: 12 })
            .alignSelf(ItemAlign.Start)

          this.InputItem('体温 (℃)', this.inputTemperature, (value: string) => { this.inputTemperature = value })
          this.InputItem('饮水量 (ml)', this.inputWater, (value: string) => { this.inputWater = value })
          this.InputItem('情绪评分 (1-10)', this.inputMood, (value: string) => { this.inputMood = value })

          Button('保存记录')
            .width('90%')
            .height(48)
            .backgroundColor('#007AFF')
            .borderRadius(24)
            .margin({ top: 30, bottom: 30 })
            .onClick(async () => {
              let context = getContext() as common.UIAbilityContext;

              let weightNum = parseFloat(this.inputWeight);
              let heartRateNum = parseInt(this.inputHeartRate);
              let sleepNum = parseFloat(this.inputSleep);
              let stepsNum = parseInt(this.inputSteps);
              let systolicNum = parseInt(this.inputSystolic);
              let diastolicNum = parseInt(this.inputDiastolic);
              let tempNum = parseFloat(this.inputTemperature);
              let waterNum = parseInt(this.inputWater);
              let moodNum = parseInt(this.inputMood);

              if (isNaN(weightNum) || isNaN(heartRateNum) || isNaN(sleepNum) || isNaN(stepsNum)) {
                promptAction.showToast({ message: '请填写基础指标', duration: 1500 });
                return;
              }

              let record: HealthRecord = {
                date: this.getTodayDate(),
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

              await StorageUtil.saveRecord(context, record.date, record);
              promptAction.showToast({ message: '保存成功！', duration: 1500 });
              router.back();
            })
        }
        .padding(20)
      }
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }

  @Builder
  InputItem(label: string, value: string, onChange: (value: string) => void) {
    Column() {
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
    }
    .width('100%')
    .margin({ bottom: 12 })
  }
}
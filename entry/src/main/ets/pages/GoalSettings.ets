import router from '@ohos.router';
import { common } from '@kit.AbilityKit';
import { StorageUtil, HealthGoals } from '../utils/StorageUtil';
import { promptAction } from '@kit.ArkUI';

@Entry
@Component
struct GoalSettings {
  @State weightGoal: string = '';
  @State stepsGoal: string = '';
  @State sleepGoal: string = '';

  async aboutToAppear() {
    await this.loadGoals();
  }

  async loadGoals() {
    try {
      let context = getContext() as common.UIAbilityContext;
      let goals = await StorageUtil.getGoals(context);
      this.weightGoal = goals.weightGoal.toString();
      this.stepsGoal = goals.stepsGoal.toString();
      this.sleepGoal = goals.sleepGoal.toString();
    } catch (err) {
      console.error('加载目标失败: ' + JSON.stringify(err));
    }
  }

  async saveGoals() {
    let weightNum = parseFloat(this.weightGoal);
    let stepsNum = parseInt(this.stepsGoal);
    let sleepNum = parseFloat(this.sleepGoal);

    if (isNaN(weightNum) || isNaN(stepsNum) || isNaN(sleepNum)) {
      promptAction.showToast({ message: '请填写有效的数字', duration: 1500 });
      return;
    }

    let context = getContext() as common.UIAbilityContext;
    let goals: HealthGoals = {
      weightGoal: weightNum,
      stepsGoal: stepsNum,
      sleepGoal: sleepNum
    };
    await StorageUtil.saveGoals(context, goals);

    promptAction.showToast({ message: '目标保存成功', duration: 1500 });
    router.back();
  }

  build() {
    Column() {
      Row() {
        Button('返回')
          .onClick(() => {
            router.back();
          })
        Text('健康目标')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
        Button('保存')
          .onClick(() => {
            this.saveGoals();
          })
      }
      .width('100%')
      .padding(16)

      Scroll() {
        Column() {
          this.GoalItem('⚖️ 体重目标', this.weightGoal, (value: string) => { this.weightGoal = value }, 'kg', '60-80')
          this.GoalItem('👣 每日步数目标', this.stepsGoal, (value: string) => { this.stepsGoal = value }, '步', '5000-10000')
          this.GoalItem('😴 睡眠目标', this.sleepGoal, (value: string) => { this.sleepGoal = value }, '小时', '7-9')
        }
        .padding(16)
      }
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }

  @Builder
  GoalItem(title: string, value: string, onChange: (value: string) => void, unit: string, hint: string) {
    Column() {
      Text(title)
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .margin({ bottom: 12 })
        .alignSelf(ItemAlign.Start)

      Row() {
        TextInput({ text: value, placeholder: `请输入${title}` })
          .layoutWeight(1)
          .height(44)
          .backgroundColor(Color.White)
          .borderRadius(8)
          .onChange(onChange)

        Text(unit)
          .fontSize(14)
          .fontColor('#666666')
          .margin({ left: 8 })
          .width(40)
      }
      .width('100%')

      Text(`建议: ${hint}`)
        .fontSize(12)
        .fontColor('#999999')
        .margin({ top: 8 })
        .alignSelf(ItemAlign.Start)
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(12)
    .margin({ bottom: 16 })
  }
}
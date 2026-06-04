import router from '@ohos.router';
import { promptAction } from '@kit.ArkUI';

import preferences from '@ohos.data.preferences';
@Entry
@Component
struct SettingsIndex {
  @State isReminderEnabled: boolean = false;
  @State reminderHour: number = 20;
  @State reminderMinute: number = 0;

  async aboutToAppear() {
    await this.loadReminderSettings();
  }

  async loadReminderSettings() {
    try {
      let context = getContext();
      let prefs = await preferences.getPreferences(context, 'reminder_settings');
      let enabled = await prefs.get('reminder_enabled', false);
      let hour = await prefs.get('reminder_hour', 20);
      let minute = await prefs.get('reminder_minute', 0);
      this.isReminderEnabled = enabled as boolean;
      this.reminderHour = hour as number;
      this.reminderMinute = minute as number;
    } catch (err) {
      console.error('加载设置失败: ' + JSON.stringify(err));
    }
  }

  async saveReminderSettings() {
    try {
      let context = getContext();
      let prefs = await preferences.getPreferences(context, 'reminder_settings');
      await prefs.put('reminder_enabled', this.isReminderEnabled);
      await prefs.put('reminder_hour', this.reminderHour);
      await prefs.put('reminder_minute', this.reminderMinute);
      await prefs.flush();

      if (this.isReminderEnabled) {
        promptAction.showToast({ message: '提醒功能需要应用在后台运行', duration: 2000 });
      } else {
        promptAction.showToast({ message: '已关闭提醒', duration: 1500 });
      }
    } catch (err) {
      console.error('保存设置失败: ' + JSON.stringify(err));
      promptAction.showToast({ message: '设置失败', duration: 1500 });
    }
  }

  build() {
    Column() {
      Row() {
        Button('返回')
          .onClick(() => {
            router.back();
          })
        Text('设置')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
        Blank().width(40)
      }
      .width('100%')
      .padding(16)

      Column() {
        Row() {
          Text('每日记录提醒')
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
          Blank()
          Toggle({ type: ToggleType.Switch, isOn: this.isReminderEnabled })
            .onChange((isOn: boolean) => {
              this.isReminderEnabled = isOn;
              this.saveReminderSettings();
            })
        }
        .width('100%')
        .padding(16)
        .backgroundColor(Color.White)
        .borderRadius(12)
        .margin({ bottom: 16 })

        if (this.isReminderEnabled) {
          Column() {
            Text('提醒时间')
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .margin({ bottom: 12 })
              .alignSelf(ItemAlign.Start)

            Row() {
              Text('时间: ' + this.reminderHour.toString().padStart(2, '0') + ':' + this.reminderMinute.toString().padStart(2, '0'))
                .fontSize(16)
                .fontColor('#333333')
                .layoutWeight(1)

              Button('修改时间')
                .backgroundColor('#007AFF')
                .fontSize(14)
                .height(36)
                .onClick(() => {
                  // 简单的时间选择
                  let newHour = this.reminderHour + 1;
                  if (newHour > 23) newHour = 0;
                  this.reminderHour = newHour;
                  this.saveReminderSettings();
                  promptAction.showToast({ message: '时间已改为 ' + newHour + ':00', duration: 1500 });
                })
            }
            .width('100%')
            .margin({ bottom: 12 })

            Text('提示：修改时间会按整点调整，如需精确时间请多次点击')
              .fontSize(12)
              .fontColor('#999999')
              .margin({ top: 8 })
          }
          .width('100%')
          .padding(16)
          .backgroundColor(Color.White)
          .borderRadius(12)
        }
      }
      .width('100%')
      .padding(16)
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }
}
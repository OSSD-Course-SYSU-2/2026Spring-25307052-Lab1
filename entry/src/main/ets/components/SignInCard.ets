import { common } from '@kit.AbilityKit';
import { StorageUtil, SignInfo } from '../utils/StorageUtil';
import { promptAction } from '@kit.ArkUI';
import { COLORS, RADIUS, SHADOWS } from '../common/Theme';

@Component
export struct SignInCard {
  @State signInfo: SignInfo = { lastSignDate: '', continuousDays: 0, totalDays: 0, signRecords: [] };
  @State isTodaySigned: boolean = false;
  private context = getContext() as common.UIAbilityContext;

  async aboutToAppear() {
    await this.loadSignInfo();
  }

  async loadSignInfo() {
    let info = await StorageUtil.getSignInInfo(this.context);
    this.signInfo = {
      lastSignDate: info.lastSignDate,
      continuousDays: info.continuousDays,
      totalDays: info.totalDays,
      signRecords: info.signRecords
    };
    let today = new Date();
    let todayStr = `${today.getFullYear()}-${today.getMonth()+1}-${today.getDate()}`;
    this.isTodaySigned = this.signInfo.signRecords.includes(todayStr);
  }

  async handleSignIn() {
    if (this.isTodaySigned) {
      promptAction.showToast({ message: '今天已经签到过了', duration: 1500 });
      return;
    }

    await StorageUtil.doSignIn(this.context);
    await this.loadSignInfo();
    promptAction.showToast({ message: '签到成功！', duration: 1500 });
  }

  build() {
    Column() {
      Row() {
        Text('📅 每日签到')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor(COLORS.textPrimary)
        Blank()
        Text(`已连续 ${this.signInfo.continuousDays} 天`)
          .fontSize(14)
          .fontColor(COLORS.primary)
      }
      .width('100%')
      .margin({ bottom: 12 })

      Row() {
        this.WeekDayItem('一', this.getDaySigned(-6))
        this.WeekDayItem('二', this.getDaySigned(-5))
        this.WeekDayItem('三', this.getDaySigned(-4))
        this.WeekDayItem('四', this.getDaySigned(-3))
        this.WeekDayItem('五', this.getDaySigned(-2))
        this.WeekDayItem('六', this.getDaySigned(-1))
        this.WeekDayItem('日', this.getDaySigned(0))
      }
      .width('100%')
      .margin({ bottom: 12 })

      Row() {
        Text(`累计签到 ${this.signInfo.totalDays} 天`)
          .fontSize(14)
          .fontColor(COLORS.textSecondary)
          .layoutWeight(1)

        Button(this.isTodaySigned ? '已签到' : '立即签到')
          .backgroundColor(this.isTodaySigned ? '#CCCCCC' : COLORS.primary)
          .borderRadius(RADIUS.button)
          .height(36)
          .padding({ left: 20, right: 20 })
          .fontSize(14)
          .fontColor(Color.White)
          .enabled(!this.isTodaySigned)
          .onClick(() => this.handleSignIn())
      }
      .width('100%')
    }
    .width('100%')
    .padding(16)
    .backgroundColor(COLORS.cardBg)
    .borderRadius(RADIUS.card)
    .shadow(SHADOWS.card)
    .margin({ bottom: 16 })
  }

  @Builder
  WeekDayItem(day: string, isSigned: boolean) {
    Column() {
      Text(day)
        .fontSize(12)
        .fontColor(isSigned ? COLORS.primary : COLORS.textSecondary)
        .margin({ bottom: 4 })
      if (isSigned) {
        Text('✓')
          .fontSize(16)
          .fontColor(COLORS.primary)
      } else {
        Circle()
          .width(8)
          .height(8)
          .fill('#E0E0E0')
      }
    }
    .layoutWeight(1)
    .alignItems(HorizontalAlign.Center)
  }

  getDaySigned(offset: number): boolean {
    let date = new Date();
    date.setDate(date.getDate() + offset);
    let dateStr = `${date.getFullYear()}-${date.getMonth()+1}-${date.getDate()}`;
    return this.signInfo.signRecords.includes(dateStr);
  }
}
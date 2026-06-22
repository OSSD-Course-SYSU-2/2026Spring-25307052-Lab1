import { HealthCard } from '../components/HealthCard';
import { SignInCard } from '../components/SignInCard';
import { WeeklyReportDialog } from '../components/WeeklyReportDialog';
import { BadgeCard } from '../components/BadgeCard';
import router from '@ohos.router';
import { StorageUtil, HealthRecord, HealthGoals, Badge } from '../utils/StorageUtil';
import { common } from '@kit.AbilityKit';
import { display } from '@kit.ArkUI';
import { promptAction } from '@kit.ArkUI';
import { COLORS, RADIUS, SHADOWS, FONTS } from '../common/Theme';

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
  @State showWeeklyReport: boolean = false;
  @State badges: Badge[] = [];
  @State unlockedCount: number = 0;
  @State windowWidth: number = 0;

  async aboutToAppear() {
    await this.loadData();
    this.getWindowWidth();
  }

  getWindowWidth() {
    try {
      let displayInfo = display.getDefaultDisplaySync();
      this.windowWidth = displayInfo.width;
    } catch (err) {
      console.error('获取窗口宽度失败: ' + JSON.stringify(err));
      this.windowWidth = 400;
    }
  }

  onPageShow() {
    this.loadData();
    this.getWindowWidth();
  }

  isWideScreen(): boolean {
    return this.windowWidth >= 600;
  }

  async loadData() {
    try {
      let context = getContext() as common.UIAbilityContext;
      let records = await StorageUtil.getAllRecords(context);
      let goals = await StorageUtil.getGoals(context);
      this.goals = goals;

      this.badges = await StorageUtil.getUserBadges(context);
      this.unlockedCount = await StorageUtil.getUnlockedBadgeCount(context);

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
      // ===== 顶部标题栏 =====
      Row() {
        Text('健康记录')
          .fontSize(FONTS.title.size)
          .fontWeight(FONTS.title.weight)
          .fontColor(COLORS.textPrimary)
          .layoutWeight(1)
          .gesture(
            LongPressGesture({ duration: 1500 })
              .onAction(async () => {
                let context = getContext() as common.UIAbilityContext;
                let records = await StorageUtil.getAllRecords(context);
                if (records.length === 0) {
                  await StorageUtil.generateDemoData(context);
                  promptAction.showToast({ message: '✅ 虚拟数据生成成功，共60条记录', duration: 2000 });
                  this.loadData();
                } else {
                  promptAction.showToast({ message: '已有 ' + records.length + ' 条数据', duration: 1500 });
                }
              })
          )

        Button('记录')
          .backgroundColor(COLORS.primary)
          .borderRadius(RADIUS.button)
          .height(36)
          .padding({ left: 16, right: 16 })
          .fontSize(14)
          .fontColor(Color.White)
          .margin({ right: 8 })
          .shadow(SHADOWS.button)
          .onClick(() => {
            router.pushUrl({ url: 'pages/RecordIndex' });
          })

        Button('历史')
          .backgroundColor(COLORS.secondary)
          .borderRadius(RADIUS.button)
          .height(36)
          .padding({ left: 16, right: 16 })
          .fontSize(14)
          .fontColor(Color.White)
          .margin({ right: 8 })
          .shadow(SHADOWS.button)
          .onClick(() => {
            router.pushUrl({ url: 'pages/HistoryIndex' });
          })

        Button('👤')
          .backgroundColor(COLORS.primary)
          .width(40)
          .height(36)
          .fontSize(20)
          .borderRadius(RADIUS.button)
          .shadow(SHADOWS.button)
          .onClick(() => {
            router.pushUrl({ url: 'pages/UserProfile' });
          })
      }
      .width('100%')
      .margin({ top: 20, bottom: 20 })

      if (this.hasData && this.currentRecord) {
        Scroll() {
          Column() {
            // ===== 1. 统计概览卡片（横排4个） =====
            Column() {
              Row() {
                this.StatCard('📅 总天数', this.totalDays.toString(), '天')
                this.StatCard('⚖️ 平均体重', this.avgWeight.toFixed(1), 'kg')
                this.StatCard('😴 平均睡眠', this.avgSleep.toFixed(1), '小时')
                this.StatCard('👣 平均步数', Math.floor(this.avgSteps).toString(), '步')
              }
              .width('100%')
            }
            .width('100%')
            .backgroundColor(COLORS.cardBg)
            .borderRadius(RADIUS.card)
            .padding(16)
            .margin({ bottom: 16 })
            .shadow(SHADOWS.card)
            .onClick(() => {
              router.pushUrl({ url: 'pages/HistoryIndex' });
            })

            // ===== 2. 健康分析卡片 =====
            Column() {
              Text('📋 健康分析')
                .fontSize(FONTS.subtitle.size)
                .fontWeight(FONTS.subtitle.weight)
                .fontColor(COLORS.textPrimary)
                .margin({ bottom: 12 })
                .alignSelf(ItemAlign.Start)

              this.AdviceCard('⚖️', this.weightAdvice, COLORS.warning)
              this.AdviceCard('👣', this.stepsAdvice, COLORS.primary)
              this.AdviceCard('😴', this.sleepAdvice, '#9C27B0')
              if (this.bloodAdvice.length > 0) {
                this.AdviceCard('❤️', this.bloodAdvice, COLORS.error)
              }
            }
            .width('100%')
            .backgroundColor(COLORS.primaryLight)
            .borderRadius(RADIUS.card)
            .padding(16)
            .margin({ bottom: 16 })
            .shadow(SHADOWS.card)

            // ===== 3. 签到 + 周报 双栏 =====
            Row() {
              Column() {
                SignInCard()
              }
              .layoutWeight(1)
              .margin({ right: 8 })

              Column() {
                Column() {
                  Text('📊')
                    .fontSize(32)
                    .margin({ bottom: 8 })
                  Text('健康周报')
                    .fontSize(16)
                    .fontWeight(FontWeight.Medium)
                    .fontColor(COLORS.textPrimary)
                  Text('查看7天总结')
                    .fontSize(12)
                    .fontColor(COLORS.textSecondary)
                    .margin({ top: 4 })
                }
                .width('100%')
                .height('100%')
                .padding(16)
                .backgroundColor(COLORS.cardBg)
                .borderRadius(RADIUS.card)
                .shadow(SHADOWS.card)
                .justifyContent(FlexAlign.Center)
                .alignItems(HorizontalAlign.Center)
                .onClick(() => {
                  this.showWeeklyReport = true;
                })
              }
              .layoutWeight(1)
              .margin({ left: 8 })
            }
            .width('100%')
            .margin({ bottom: 16 })

            // ===== 4. 徽章墙 =====
            Column() {
              Row() {
                Text('🏅 徽章墙')
                  .fontSize(FONTS.subtitle.size)
                  .fontWeight(FONTS.subtitle.weight)
                  .fontColor(COLORS.textPrimary)
                Blank()
                Text(`${this.unlockedCount} / ${this.badges.length} 已解锁`)
                  .fontSize(12)
                  .fontColor(COLORS.textSecondary)
                Text('›')
                  .fontSize(18)
                  .fontColor(COLORS.textSecondary)
                  .margin({ left: 4 })
              }
              .width('100%')
              .margin({ bottom: 12 })
              .onClick(() => {
                router.pushUrl({ url: 'pages/UserProfile' });
              })

              if (this.badges.length > 0) {
                Scroll() {
                  Row() {
                    ForEach(this.badges, (badge: Badge) => {
                      BadgeCard({ badge: badge })
                    })
                  }
                }
                .width('100%')
                .height(130)
                .scrollBar(BarState.Off)
              }
            }
            .width('100%')
            .backgroundColor(COLORS.cardBg)
            .borderRadius(RADIUS.card)
            .padding(16)
            .margin({ bottom: 16 })
            .shadow(SHADOWS.card)

            // ===== 5. 目标概览 =====
            Column() {
              Row() {
                Text('🎯 目标概览')
                  .fontSize(FONTS.subtitle.size)
                  .fontWeight(FONTS.subtitle.weight)
                  .fontColor(COLORS.textPrimary)
                Blank()
                Text('设置 ›')
                  .fontSize(14)
                  .fontColor(COLORS.primary)
                  .onClick(() => {
                    router.pushUrl({ url: 'pages/GoalSettings' });
                  })
              }
              .width('100%')
              .margin({ bottom: 12 })

              Row() {
                this.GoalItem('体重', this.currentRecord.weight.toString() + ' kg', this.goals.weightGoal.toString() + ' kg')
                this.GoalItem('步数', this.currentRecord.steps.toString() + ' 步', this.goals.stepsGoal.toString() + ' 步')
                this.GoalItem('睡眠', this.currentRecord.sleepHours.toString() + ' 小时', this.goals.sleepGoal.toString() + ' 小时')
              }
              .width('100%')
            }
            .width('100%')
            .backgroundColor(COLORS.cardBg)
            .borderRadius(RADIUS.card)
            .padding(16)
            .margin({ bottom: 16 })
            .shadow(SHADOWS.card)

            // ===== 6. 最新记录详情 =====
            Column() {
              Text('📋 最新记录')
                .fontSize(FONTS.subtitle.size)
                .fontWeight(FONTS.subtitle.weight)
                .fontColor(COLORS.textPrimary)
                .margin({ bottom: 10 })
                .alignSelf(ItemAlign.Start)

              Text(this.currentRecord.date)
                .fontSize(14)
                .fontColor(COLORS.textSecondary)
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
            }
            .width('100%')
            .backgroundColor(COLORS.cardBg)
            .borderRadius(RADIUS.card)
            .padding(16)
            .margin({ bottom: 16 })
            .shadow(SHADOWS.card)

            // ===== 底部操作栏 =====
            Row() {
              Button('📊 周报')
                .backgroundColor('#9C27B0')
                .borderRadius(RADIUS.button)
                .height(44)
                .fontSize(16)
                .fontColor(Color.White)
                .layoutWeight(1)
                .margin({ right: 8 })
                .shadow(SHADOWS.button)
                .onClick(() => {
                  this.showWeeklyReport = true;
                })

              Button('📈 查看全部')
                .backgroundColor(COLORS.primary)
                .borderRadius(RADIUS.button)
                .height(44)
                .fontSize(16)
                .fontColor(Color.White)
                .layoutWeight(1)
                .margin({ left: 8 })
                .shadow(SHADOWS.button)
                .onClick(() => {
                  router.pushUrl({ url: 'pages/HistoryIndex' });
                })
            }
            .width('100%')
            .margin({ bottom: 20 })
          }
        }
        .layoutWeight(1)
        .scrollBar(BarState.Auto)
      } else {
        Column() {
          Text('暂无健康数据')
            .fontSize(18)
            .fontColor(COLORS.textSecondary)
            .margin({ bottom: 20 })
          Text('长按顶部「健康记录」标题生成演示数据')
            .fontSize(14)
            .fontColor('#CCCCCC')
            .margin({ bottom: 8 })
          Text('或点击右上角"记录"按钮添加第一条记录')
            .fontSize(14)
            .fontColor('#CCCCCC')
        }
        .width('100%')
        .height('70%')
        .justifyContent(FlexAlign.Center)
      }

      if (this.showWeeklyReport) {
        WeeklyReportDialog({ visible: this.showWeeklyReport })
      }
    }
    .width('100%')
    .height('100%')
    .padding(20)
    .backgroundColor(COLORS.background)
  }

  @Builder
  StatCard(title: string, value: string, unit: string) {
    Column() {
      Text(title)
        .fontSize(FONTS.caption.size)
        .fontColor(COLORS.textSecondary)
      Text(value)
        .fontSize(22)
        .fontWeight(FontWeight.Bold)
        .fontColor(COLORS.primary)
        .margin({ top: 2, bottom: 2 })
      Text(unit)
        .fontSize(FONTS.caption.size)
        .fontColor(COLORS.textSecondary)
    }
    .layoutWeight(1)
    .alignItems(HorizontalAlign.Center)
    .padding(6)
    .backgroundColor(COLORS.primaryLight)
    .borderRadius(RADIUS.card)
    .margin({ left: 3, right: 3 })
  }

  @Builder
  GoalItem(label: string, current: string, target: string) {
    Column() {
      Text(label)
        .fontSize(12)
        .fontColor(COLORS.textSecondary)
      Row() {
        Text(current)
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor(COLORS.primary)
        Text(' / ')
          .fontSize(12)
          .fontColor(COLORS.textSecondary)
        Text(target)
          .fontSize(12)
          .fontColor(COLORS.textSecondary)
      }
      .margin({ top: 4 })
    }
    .layoutWeight(1)
    .alignItems(HorizontalAlign.Center)
    .padding(8)
    .backgroundColor('#F8F9FA')
    .borderRadius(RADIUS.card)
    .margin({ left: 3, right: 3 })
  }

  @Builder
  AdviceCard(icon: string, text: string, color: string) {
    Row() {
      Text(icon)
        .fontSize(24)
        .margin({ right: 12 })
      Text(text)
        .fontSize(14)
        .fontColor(COLORS.textPrimary)
        .layoutWeight(1)
    }
    .width('100%')
    .padding(12)
    .backgroundColor(COLORS.cardBg)
    .borderRadius(RADIUS.card)
    .margin({ bottom: 8 })
    .shadow(SHADOWS.card)
  }
}
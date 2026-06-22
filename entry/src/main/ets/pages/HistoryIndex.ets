import router from '@ohos.router';
import { common, Want } from '@kit.AbilityKit';
import { StorageUtil, HealthRecord } from '../utils/StorageUtil';
import { promptAction } from '@kit.ArkUI';
import fs from '@ohos.file.fs';
import { fileUri } from '@kit.CoreFileKit';
import { WeightChart } from '../components/WeightChart';
import { HeartChart } from '../components/HeartChart';
import { SleepChart } from '../components/SleepChart';
import { display } from '@kit.ArkUI';
import { COLORS, RADIUS, SHADOWS, FONTS } from '../common/Theme';

@Entry
@Component
struct HistoryIndex {
  @State records: HealthRecord[] = [];
  @State filteredRecords: HealthRecord[] = [];
  @State currentTab: number = 0;
  @State searchText: string = '';
  @State isSearching: boolean = false;
  @State chartRecords: HealthRecord[] = [];
  @State avgWeight: number = 0;
  @State maxWeight: number = 0;
  @State minWeight: number = 0;
  @State currentWeight: number = 0;
  @State avgHeart: number = 0;
  @State maxHeart: number = 0;
  @State minHeart: number = 0;
  @State currentHeart: number = 0;
  @State avgSleep: number = 0;
  @State maxSleep: number = 0;
  @State minSleep: number = 0;
  @State currentSleep: number = 0;
  @State windowWidth: number = 0;
  private tabs: string[] = ['列表', '体重趋势', '心率趋势', '睡眠趋势'];

  async aboutToAppear() {
    await this.loadRecords();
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
    this.getWindowWidth();
  }

  isWideScreen(): boolean {
    return this.windowWidth >= 600;
  }

  async loadRecords() {
    try {
      let context = getContext() as common.UIAbilityContext;
      let allRecords = await StorageUtil.getAllRecords(context);
      this.records = allRecords.sort((a, b) => b.date.localeCompare(a.date));
      this.filteredRecords = [...this.records];

      let chartData = [...this.records].reverse().slice(0, 7);
      this.chartRecords = chartData;

      let weights: number[] = [];
      let hearts: number[] = [];
      let sleeps: number[] = [];
      for (let i = 0; i < chartData.length; i++) {
        weights.push(chartData[i].weight);
        hearts.push(chartData[i].heartRate);
        sleeps.push(chartData[i].sleepHours);
      }

      if (weights.length > 0) {
        this.currentWeight = weights[weights.length - 1];
        let weightSum = 0;
        for (let i = 0; i < weights.length; i++) {
          weightSum += weights[i];
        }
        this.avgWeight = weightSum / weights.length;
        this.maxWeight = Math.max(...weights);
        this.minWeight = Math.min(...weights);

        this.currentHeart = hearts[hearts.length - 1];
        let heartSum = 0;
        for (let i = 0; i < hearts.length; i++) {
          heartSum += hearts[i];
        }
        this.avgHeart = heartSum / hearts.length;
        this.maxHeart = Math.max(...hearts);
        this.minHeart = Math.min(...hearts);

        this.currentSleep = sleeps[sleeps.length - 1];
        let sleepSum = 0;
        for (let i = 0; i < sleeps.length; i++) {
          sleepSum += sleeps[i];
        }
        this.avgSleep = sleepSum / sleeps.length;
        this.maxSleep = Math.max(...sleeps);
        this.minSleep = Math.min(...sleeps);
      }
    } catch (err) {
      console.error('加载失败: ' + JSON.stringify(err));
    }
  }

  searchRecords() {
    if (this.searchText.trim() === '') {
      this.filteredRecords = [...this.records];
      this.isSearching = false;
    } else {
      this.filteredRecords = this.records.filter(record =>
      record.date.includes(this.searchText)
      );
      this.isSearching = true;
    }
  }

  clearSearch() {
    this.searchText = '';
    this.filteredRecords = [...this.records];
    this.isSearching = false;
  }

  async deleteRecord(record: HealthRecord) {
    try {
      let context = getContext() as common.UIAbilityContext;
      await StorageUtil.deleteRecord(context, record.date);
      await this.loadRecords();
      this.searchRecords();
      promptAction.showToast({ message: `已删除 ${record.date} 的记录`, duration: 1500 });
    } catch (err) {
      console.error('删除失败: ' + JSON.stringify(err));
    }
  }

  editRecord(record: HealthRecord) {
    router.pushUrl({
      url: 'pages/EditRecord',
      params: { record: JSON.stringify(record) }
    });
  }

  async exportToCSV() {
    let dataToExport: HealthRecord[];
    if (this.isSearching) {
      dataToExport = this.filteredRecords;
    } else {
      dataToExport = this.records;
    }
    if (dataToExport.length === 0) {
      promptAction.showToast({ message: '没有数据可导出', duration: 1500 });
      return;
    }

    try {
      let csvContent = '日期,体重(kg),高压,低压,心率(次/分),睡眠(小时),步数,体温(℃),饮水量(ml),情绪评分\n';

      let sortedRecords = [...dataToExport].sort((a, b) => a.date.localeCompare(b.date));
      for (let i = 0; i < sortedRecords.length; i++) {
        let r = sortedRecords[i];
        csvContent += `${r.date},${r.weight},${r.systolicPressure},${r.diastolicPressure},${r.heartRate},${r.sleepHours},${r.steps},${r.temperature},${r.waterIntake},${r.moodScore}\n`;
      }

      let context = getContext() as common.UIAbilityContext;
      let filesDir = context.filesDir;
      let now = new Date();
      let fileName = `健康数据_${now.getFullYear()}-${now.getMonth()+1}-${now.getDate()}.csv`;
      let filePath = `${filesDir}/${fileName}`;

      let file = fs.openSync(filePath, fs.OpenMode.CREATE | fs.OpenMode.WRITE_ONLY);
      fs.writeSync(file.fd, csvContent);
      fs.closeSync(file);

      promptAction.showToast({ message: '导出成功！', duration: 1500 });

      let uri = fileUri.getUriFromPath(filePath);
      let want: Want = {
        action: 'ohos.want.action.sendData',
        uri: uri,
        type: 'text/csv',
        parameters: {
          'ohos.ability.param.MIME_TYPE': 'text/csv',
          'ohos.ability.param.FILE_NAME': fileName
        }
      };
      await context.startAbility(want);

    } catch (err) {
      console.error('导出失败: ' + JSON.stringify(err));
      promptAction.showToast({ message: '导出或分享失败', duration: 1500 });
    }
  }

  build() {
    Column() {
      // ===== 标题栏 =====
      Row() {
        Button('返回')
          .backgroundColor(Color.Transparent)
          .fontColor(COLORS.textPrimary)
          .fontSize(16)
          .onClick(() => {
            router.back();
          })
        Text('健康历史')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor(COLORS.textPrimary)
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
        Button('导出')
          .backgroundColor(COLORS.primary)
          .borderRadius(RADIUS.button)
          .height(36)
          .padding({ left: 16, right: 16 })
          .fontSize(14)
          .fontColor(Color.White)
          .shadow(SHADOWS.button)
          .onClick(() => {
            this.exportToCSV();
          })
      }
      .width('100%')
      .padding(16)

      // ===== 搜索栏 =====
      Row() {
        TextInput({ placeholder: '按日期搜索 (如: 2026-06-01)', text: this.searchText })
          .layoutWeight(1)
          .height(40)
          .backgroundColor(Color.White)
          .borderRadius(8)
          .onChange((value: string) => {
            this.searchText = value;
            this.searchRecords();
          })

        if (this.isSearching) {
          Button('清除')
            .backgroundColor(COLORS.error)
            .fontSize(14)
            .height(40)
            .margin({ left: 8 })
            .borderRadius(RADIUS.button)
            .onClick(() => {
              this.clearSearch();
            })
        }
      }
      .width('100%')
      .padding({ left: 16, right: 16, bottom: 8 })

      if (this.isSearching) {
        Text(`找到 ${this.filteredRecords.length} 条记录`)
          .fontSize(12)
          .fontColor(COLORS.textSecondary)
          .margin({ left: 16, bottom: 8 })
          .alignSelf(ItemAlign.Start)
      }

      // ===== Tab栏 =====
      Row() {
        ForEach(this.tabs, (tab: string, index: number) => {
          Text(tab)
            .fontSize(14)
            .fontWeight(this.currentTab === index ? FontWeight.Bold : FontWeight.Normal)
            .fontColor(this.currentTab === index ? COLORS.primary : COLORS.textSecondary)
            .padding({ left: 8, right: 8, top: 6, bottom: 6 })
            .borderRadius(20)
            .backgroundColor(this.currentTab === index ? COLORS.primaryLight : 'transparent')
            .onClick(() => {
              this.currentTab = index;
            })
            .layoutWeight(1)
            .textAlign(TextAlign.Center)
        })
      }
      .width('100%')
      .padding(8)
      .backgroundColor(COLORS.cardBg)

      // ===== 内容区域 =====
      if (this.isWideScreen()) {
        Row() {
          Column() {
            if (this.currentTab === 0) {
              this.ListView()
            } else {
              Column() {
                Text('请点击右侧查看图表')
                  .fontSize(16)
                  .fontColor(COLORS.textSecondary)
              }
              .width('100%')
              .height('100%')
              .justifyContent(FlexAlign.Center)
            }
          }
          .width('45%')
          .margin({ right: 16 })

          Column() {
            if (this.currentTab === 1) {
              this.WeightTrendView()
            } else if (this.currentTab === 2) {
              this.HeartTrendView()
            } else if (this.currentTab === 3) {
              this.SleepTrendView()
            } else {
              Column() {
                Text('📊 选择右侧Tab查看图表')
                  .fontSize(16)
                  .fontColor(COLORS.textSecondary)
              }
              .width('100%')
              .height('100%')
              .justifyContent(FlexAlign.Center)
            }
          }
          .width('55%')
          .backgroundColor(COLORS.cardBg)
          .borderRadius(RADIUS.card)
          .shadow(SHADOWS.card)
        }
        .width('100%')
        .layoutWeight(1)
        .padding({ top: 8 })
      } else {
        if (this.currentTab === 0) {
          this.ListView()
        } else if (this.currentTab === 1) {
          this.WeightTrendView()
        } else if (this.currentTab === 2) {
          this.HeartTrendView()
        } else {
          this.SleepTrendView()
        }
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(COLORS.background)
  }

  // ==================== 列表视图（优化后） ====================

  @Builder
  ListView() {
    if (this.filteredRecords.length > 0) {
      Scroll() {
        Column() {
          ForEach(this.filteredRecords, (record: HealthRecord) => {
            Column() {
              // 日期行
              Row() {
                Text(record.date)
                  .fontSize(18)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(COLORS.textPrimary)
                Blank()
                Row() {
                  Button('编辑')
                    .backgroundColor(COLORS.primary)
                    .fontSize(12)
                    .height(30)
                    .width(56)
                    .borderRadius(RADIUS.button)
                    .fontColor(Color.White)
                    .onClick(() => {
                      this.editRecord(record);
                    })
                    .margin({ right: 8 })

                  Button('删除')
                    .backgroundColor(COLORS.error)
                    .fontSize(12)
                    .height(30)
                    .width(56)
                    .borderRadius(RADIUS.button)
                    .fontColor(Color.White)
                    .onClick(() => {
                      this.deleteRecord(record);
                    })
                }
              }
              .width('100%')
              .margin({ bottom: 12 })

              // 数据网格：每行2项
              Row() {
                this.InfoItem('⚖️ 体重', record.weight.toString() + ' kg')
                this.InfoItem('❤️ 心率', record.heartRate.toString() + ' 次/分')
              }
              .width('100%')
              .margin({ bottom: 8 })

              Row() {
                this.InfoItem('😴 睡眠', record.sleepHours.toString() + ' 小时')
                this.InfoItem('👣 步数', record.steps.toString() + ' 步')
              }
              .width('100%')
              .margin({ bottom: 8 })

              Row() {
                this.InfoItem('💊 血压', record.systolicPressure > 0 ? record.systolicPressure + '/' + record.diastolicPressure + ' mmHg' : '--')
                this.InfoItem('🌡️ 体温', record.temperature > 0 ? record.temperature.toString() + ' ℃' : '--')
              }
              .width('100%')
              .margin({ bottom: 8 })

              Row() {
                this.InfoItem('💧 饮水', record.waterIntake > 0 ? record.waterIntake.toString() + ' ml' : '--')
                this.InfoItem('😊 情绪', record.moodScore > 0 ? record.moodScore.toString() + '/10' : '--')
              }
              .width('100%')
            }
            .width('100%')
            .padding(16)
            .backgroundColor(COLORS.cardBg)
            .borderRadius(RADIUS.card)
            .margin({ bottom: 12 })
            .shadow(SHADOWS.card)
          })
        }
        .padding(16)
      }
      .layoutWeight(1)
    } else {
      Column() {
        Text(this.isSearching ? '未找到匹配的记录' : '暂无历史记录')
          .fontSize(18)
          .fontColor(COLORS.textSecondary)
        Text(this.isSearching ? '请尝试其他日期' : '点击右下角"记录"按钮添加')
          .fontSize(14)
          .fontColor('#CCCCCC')
          .margin({ top: 8 })
      }
      .width('100%')
      .height('70%')
      .justifyContent(FlexAlign.Center)
    }
  }

  // ==================== 信息项组件 ====================

  @Builder
  InfoItem(label: string, value: string) {
    Row() {
      Text(label)
        .fontSize(13)
        .fontColor(COLORS.textSecondary)
        .width(80)
      Text(value)
        .fontSize(14)
        .fontWeight(FontWeight.Medium)
        .fontColor(COLORS.textPrimary)
        .layoutWeight(1)
        .textAlign(TextAlign.End)
    }
    .layoutWeight(1)
    .padding({ left: 4, right: 4 })
  }

  // ==================== 图表视图 ====================

  @Builder
  WeightTrendView() {
    Column() {
      Text('📈 体重变化趋势')
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor(COLORS.textPrimary)
        .margin({ top: 8, bottom: 16 })
        .alignSelf(ItemAlign.Start)

      Row() {
        this.StatCard('当前', this.currentWeight.toFixed(1), 'kg')
        this.StatCard('平均', this.avgWeight.toFixed(1), 'kg')
        this.StatCard('最高', this.maxWeight.toFixed(1), 'kg')
        this.StatCard('最低', this.minWeight.toFixed(1), 'kg')
      }
      .width('100%')
      .margin({ bottom: 20 })

      WeightChart({ records: this.chartRecords })
    }
    .width('100%')
    .padding(16)
    .layoutWeight(1)
  }

  @Builder
  HeartTrendView() {
    Column() {
      Text('❤️ 心率变化趋势')
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor(COLORS.textPrimary)
        .margin({ top: 8, bottom: 16 })
        .alignSelf(ItemAlign.Start)

      Row() {
        this.StatCard('当前', this.currentHeart.toString(), '次/分')
        this.StatCard('平均', this.avgHeart.toFixed(0), '次/分')
        this.StatCard('最高', this.maxHeart.toString(), '次/分')
        this.StatCard('最低', this.minHeart.toString(), '次/分')
      }
      .width('100%')
      .margin({ bottom: 20 })

      HeartChart({ records: this.chartRecords })
    }
    .width('100%')
    .padding(16)
    .layoutWeight(1)
  }

  @Builder
  SleepTrendView() {
    Column() {
      Text('😴 睡眠时长趋势')
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor(COLORS.textPrimary)
        .margin({ top: 8, bottom: 16 })
        .alignSelf(ItemAlign.Start)

      Row() {
        this.StatCard('当前', this.currentSleep.toFixed(1), '小时')
        this.StatCard('平均', this.avgSleep.toFixed(1), '小时')
        this.StatCard('最高', this.maxSleep.toFixed(1), '小时')
        this.StatCard('最低', this.minSleep.toFixed(1), '小时')
      }
      .width('100%')
      .margin({ bottom: 20 })

      SleepChart({ records: this.chartRecords })
    }
    .width('100%')
    .padding(16)
    .layoutWeight(1)
  }

  @Builder
  StatCard(label: string, value: string, unit: string) {
    Column() {
      Text(label)
        .fontSize(12)
        .fontColor(COLORS.textSecondary)
      Text(value)
        .fontSize(22)
        .fontWeight(FontWeight.Bold)
        .fontColor(COLORS.primary)
      Text(unit)
        .fontSize(11)
        .fontColor(COLORS.textSecondary)
    }
    .layoutWeight(1)
    .alignItems(HorizontalAlign.Center)
    .padding(12)
    .backgroundColor(COLORS.primaryLight)
    .borderRadius(RADIUS.card)
    .margin({ left: 4, right: 4 })
  }
}
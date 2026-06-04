import router from '@ohos.router';
import { common, Want } from '@kit.AbilityKit';
import { StorageUtil, HealthRecord } from '../utils/StorageUtil';
import { promptAction } from '@kit.ArkUI';
import fs from '@ohos.file.fs';
import { fileUri } from '@kit.CoreFileKit';
import { WeightChart } from '../components/WeightChart';
import { HeartChart } from '../components/HeartChart';
import { SleepChart } from '../components/SleepChart';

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
  private tabs: string[] = ['列表', '体重趋势', '心率趋势', '睡眠趋势'];

  async aboutToAppear() {
    await this.loadRecords();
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
      Row() {
        Button('返回')
          .onClick(() => {
            router.back();
          })
        Text('健康历史')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
        Button('导出')
          .onClick(() => {
            this.exportToCSV();
          })
      }
      .width('100%')
      .padding(16)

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
            .backgroundColor('#FF3B30')
            .fontSize(14)
            .height(40)
            .margin({ left: 8 })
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
          .fontColor('#999999')
          .margin({ left: 16, bottom: 8 })
          .alignSelf(ItemAlign.Start)
      }

      Row() {
        ForEach(this.tabs, (tab: string, index: number) => {
          Text(tab)
            .fontSize(14)
            .fontWeight(this.currentTab === index ? FontWeight.Bold : FontWeight.Normal)
            .fontColor(this.currentTab === index ? '#007AFF' : '#666666')
            .padding({ left: 8, right: 8, top: 6, bottom: 6 })
            .borderRadius(20)
            .backgroundColor(this.currentTab === index ? '#E6F0FF' : 'transparent')
            .onClick(() => {
              this.currentTab = index;
            })
            .layoutWeight(1)
            .textAlign(TextAlign.Center)
        })
      }
      .width('100%')
      .padding(8)
      .backgroundColor('#FFFFFF')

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
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }

  @Builder
  ListView() {
    if (this.filteredRecords.length > 0) {
      Scroll() {
        Column() {
          ForEach(this.filteredRecords, (record: HealthRecord) => {
            Row() {
              Column() {
                Text(record.date)
                  .fontSize(18)
                  .fontWeight(FontWeight.Medium)
                  .margin({ bottom: 8 })

                Text('体重: ' + record.weight + ' kg')
                  .fontSize(14)
                  .fontColor('#666666')
                  .margin({ bottom: 2 })

                if (record.systolicPressure > 0) {
                  Text('血压: ' + record.systolicPressure + '/' + record.diastolicPressure + ' mmHg')
                    .fontSize(14)
                    .fontColor('#666666')
                    .margin({ bottom: 2 })
                }

                Text('心率: ' + record.heartRate + ' 次/分')
                  .fontSize(14)
                  .fontColor('#666666')
                  .margin({ bottom: 2 })

                Text('睡眠: ' + record.sleepHours + ' 小时')
                  .fontSize(14)
                  .fontColor('#666666')
                  .margin({ bottom: 2 })

                Text('步数: ' + record.steps + ' 步')
                  .fontSize(14)
                  .fontColor('#666666')
                  .margin({ bottom: 2 })

                if (record.temperature > 0) {
                  Text('体温: ' + record.temperature + ' ℃')
                    .fontSize(14)
                    .fontColor('#666666')
                    .margin({ bottom: 2 })
                }

                if (record.waterIntake > 0) {
                  Text('饮水: ' + record.waterIntake + ' ml')
                    .fontSize(14)
                    .fontColor('#666666')
                    .margin({ bottom: 2 })
                }

                if (record.moodScore > 0) {
                  Text('情绪: ' + record.moodScore + '/10')
                    .fontSize(14)
                    .fontColor('#666666')
                    .margin({ bottom: 2 })
                }
              }
              .layoutWeight(1)
              .alignItems(HorizontalAlign.Start)

              Column() {
                Button('编辑')
                  .backgroundColor('#007AFF')
                  .fontSize(14)
                  .height(36)
                  .width(60)
                  .onClick(() => {
                    this.editRecord(record);
                  })
                  .margin({ bottom: 8 })

                Button('删除')
                  .backgroundColor('#FF3B30')
                  .fontSize(14)
                  .height(36)
                  .width(60)
                  .onClick(() => {
                    this.deleteRecord(record);
                  })
              }
            }
            .width('100%')
            .padding(16)
            .backgroundColor(Color.White)
            .borderRadius(12)
            .margin({ bottom: 12 })
          })
        }
        .padding(16)
      }
      .layoutWeight(1)
    } else {
      Column() {
        Text(this.isSearching ? '未找到匹配的记录' : '暂无历史记录')
          .fontSize(18)
          .fontColor('#999999')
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

  @Builder
  WeightTrendView() {
    Column() {
      Text('📈 体重变化趋势')
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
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
        .fontColor('#999999')
      Text(value)
        .fontSize(22)
        .fontWeight(FontWeight.Bold)
        .fontColor('#007AFF')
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
import { UIAbility, Want, AbilityConstant } from '@kit.AbilityKit';
import { window } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { StorageUtil } from '../utils/StorageUtil';

export default class EntryAbility extends UIAbility {
  async onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): Promise<void> {
    hilog.info(0x0000, 'EntryAbility', 'onCreate');
  }

  onDestroy(): void {
    hilog.info(0x0000, 'EntryAbility', 'onDestroy');
  }

  async onWindowStageCreate(windowStage: window.WindowStage): Promise<void> {
    hilog.info(0x0000, 'EntryAbility', 'onWindowStageCreate');

    // 检查是否已登录
    let user = await StorageUtil.getCurrentUser(this.context);

    if (user) {
      // 检查是否有数据，没有则自动生成
      let records = await StorageUtil.getAllRecords(this.context);
      if (records.length === 0) {
        await StorageUtil.generateDemoData(this.context);
        hilog.info(0x0000, 'EntryAbility', '✅ 虚拟数据已自动生成');
      } else {
        hilog.info(0x0000, 'EntryAbility', '已有 ' + records.length + ' 条数据');
      }
    }

    let targetPage = user ? 'pages/Index' : 'pages/Login/Login';

    windowStage.loadContent(targetPage, (err, data) => {
      if (err.code) {
        hilog.error(0x0000, 'EntryAbility', 'Failed to load the content. Cause: %{public}s', JSON.stringify(err));
        return;
      }
      hilog.info(0x0000, 'EntryAbility', 'Succeeded in loading the content.');
    });
  }

  onWindowStageDestroy(): void {
    hilog.info(0x0000, 'EntryAbility', 'onWindowStageDestroy');
  }

  onForeground(): void {
    hilog.info(0x0000, 'EntryAbility', 'onForeground');
  }

  onBackground(): void {
    hilog.info(0x0000, 'EntryAbility', 'onBackground');
  }
}
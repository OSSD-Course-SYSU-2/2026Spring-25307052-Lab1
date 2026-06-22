import router from '@ohos.router';
import { COLORS } from '../common/Theme';

@Entry
@Component
struct SplashScreen {
  @State progress: number = 0;

  aboutToAppear() {
    // 模拟加载进度动画
    let interval = setInterval(() => {
      if (this.progress < 100) {
        this.progress += 20;
      }
    }, 200);

    // 2秒后跳转到首页
    setTimeout(() => {
      clearInterval(interval);
      router.replaceUrl({ url: 'pages/Index' });
    }, 2000);
  }

  build() {
    Column() {
      // 应用图标（使用大号Emoji代替，后续可替换为真实图片）
      Text('🏥')
        .fontSize(80)
        .margin({ bottom: 20 })

      Text('健康记录')
        .fontSize(32)
        .fontWeight(FontWeight.Bold)
        .fontColor(COLORS.primary)

      Text('Health Record')
        .fontSize(16)
        .fontColor(COLORS.textSecondary)
        .margin({ top: 8, bottom: 40 })

      // 加载进度条
      Row() {
        Row()
          .width(this.progress + '%')
          .height(4)
          .backgroundColor(COLORS.primary)
          .borderRadius(2)
      }
      .width(200)
      .height(4)
      .backgroundColor('#E0E0E0')
      .borderRadius(2)

      Text(this.progress + '%')
        .fontSize(12)
        .fontColor(COLORS.textSecondary)
        .margin({ top: 8 })

      Text('v1.0.0')
        .fontSize(12)
        .fontColor('#CCCCCC')
        .margin({ top: 40 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Color.White)
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }
}
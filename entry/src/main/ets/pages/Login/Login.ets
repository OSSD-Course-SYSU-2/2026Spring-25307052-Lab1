import router from '@ohos.router';
import { common } from '@kit.AbilityKit';
import { StorageUtil } from '../../utils/StorageUtil';
import { promptAction } from '@kit.ArkUI';
import { COLORS, RADIUS, SHADOWS, FONTS } from '../../common/Theme';

@Entry
@Component
struct Login {
  @State username: string = '';
  @State password: string = '';
  @State isLoading: boolean = false;

  async handleLogin() {
    if (this.username.trim() === '' || this.password.trim() === '') {
      promptAction.showToast({ message: '请填写完整信息', duration: 1500 });
      return;
    }

    this.isLoading = true;
    let context = getContext() as common.UIAbilityContext;
    let result = await StorageUtil.loginUser(context, this.username.trim(), this.password.trim());
    this.isLoading = false;

    if (result.success) {
      promptAction.showToast({ message: '登录成功！', duration: 1500 });
      router.replaceUrl({ url: 'pages/Index' });
    } else {
      promptAction.showToast({ message: result.message, duration: 1500 });
    }
  }

  goToRegister() {
    router.pushUrl({ url: 'pages/Login/Register' });
  }

  build() {
    Column() {
      Column() {
        Text('🏥')
          .fontSize(72)
          .margin({ bottom: 16 })
        Text('健康记录')
          .fontSize(32)
          .fontWeight(FontWeight.Bold)
          .fontColor(COLORS.primary)
        Text('Health Record')
          .fontSize(16)
          .fontColor(COLORS.textSecondary)
          .margin({ top: 4 })
      }
      .width('100%')
      .margin({ top: 60, bottom: 60 })

      Column() {
        TextInput({ placeholder: '请输入用户名', text: this.username })
          .width('100%')
          .height(48)
          .backgroundColor(COLORS.cardBg)
          .borderRadius(RADIUS.input)
          .padding({ left: 16 })
          .margin({ bottom: 16 })
          .onChange((value: string) => { this.username = value })

        TextInput({ placeholder: '请输入密码', text: this.password })
          .width('100%')
          .height(48)
          .backgroundColor(COLORS.cardBg)
          .borderRadius(RADIUS.input)
          .padding({ left: 16 })
          .type(InputType.Password)
          .onChange((value: string) => { this.password = value })

        Button(this.isLoading ? '登录中...' : '登 录')
          .width('100%')
          .height(48)
          .backgroundColor(COLORS.primary)
          .borderRadius(RADIUS.button)
          .fontColor(Color.White)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .shadow(SHADOWS.button)
          .margin({ top: 24 })
          .enabled(!this.isLoading)
          .onClick(() => {
            this.handleLogin();
          })

        Row() {
          Text('还没有账号？')
            .fontSize(14)
            .fontColor(COLORS.textSecondary)
          Text('立即注册')
            .fontSize(14)
            .fontColor(COLORS.primary)
            .onClick(() => {
              this.goToRegister();
            })
        }
        .width('100%')
        .justifyContent(FlexAlign.Center)
        .margin({ top: 20 })
      }
      .width('100%')
      .padding(20)

      Blank()

      Text('v1.0.0')
        .fontSize(12)
        .fontColor('#CCCCCC')
        .margin({ bottom: 24 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(COLORS.background)
    .padding(24)
  }
}
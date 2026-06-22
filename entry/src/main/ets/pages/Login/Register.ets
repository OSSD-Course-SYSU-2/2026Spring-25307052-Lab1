import router from '@ohos.router';
import { common } from '@kit.AbilityKit';
import { StorageUtil } from '../../utils/StorageUtil';
import { promptAction } from '@kit.ArkUI';
import { COLORS, RADIUS, SHADOWS } from '../../common/Theme';

@Entry
@Component
struct Register {
  @State username: string = '';
  @State password: string = '';
  @State confirmPassword: string = '';
  @State nickname: string = '';
  @State isLoading: boolean = false;

  async handleRegister() {
    if (this.username.trim() === '' || this.password.trim() === '') {
      promptAction.showToast({ message: '请填写完整信息', duration: 1500 });
      return;
    }

    if (this.password !== this.confirmPassword) {
      promptAction.showToast({ message: '两次密码不一致', duration: 1500 });
      return;
    }

    if (this.password.length < 6) {
      promptAction.showToast({ message: '密码至少6位', duration: 1500 });
      return;
    }

    this.isLoading = true;
    let context = getContext() as common.UIAbilityContext;
    let result = await StorageUtil.registerUser(
      context,
      this.username.trim(),
      this.password.trim(),
      this.nickname.trim() || this.username.trim()
    );
    this.isLoading = false;

    if (result.success) {
      promptAction.showToast({ message: '注册成功！请登录', duration: 1500 });
      router.back();
    } else {
      promptAction.showToast({ message: result.message, duration: 1500 });
    }
  }

  goToLogin() {
    router.back();
  }

  build() {
    Column() {
      Row() {
        Button('返回')
          .backgroundColor(Color.Transparent)
          .fontColor(COLORS.textSecondary)
          .onClick(() => {
            this.goToLogin();
          })
        Text('注册账号')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor(COLORS.textPrimary)
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
        Blank().width(40)
      }
      .width('100%')
      .padding(16)

      Column() {
        TextInput({ placeholder: '请输入用户名', text: this.username })
          .width('100%')
          .height(48)
          .backgroundColor(COLORS.cardBg)
          .borderRadius(RADIUS.input)
          .padding({ left: 16 })
          .margin({ bottom: 16 })
          .onChange((value: string) => { this.username = value })

        TextInput({ placeholder: '请输入昵称（选填）', text: this.nickname })
          .width('100%')
          .height(48)
          .backgroundColor(COLORS.cardBg)
          .borderRadius(RADIUS.input)
          .padding({ left: 16 })
          .margin({ bottom: 16 })
          .onChange((value: string) => { this.nickname = value })

        TextInput({ placeholder: '请输入密码（至少6位）', text: this.password })
          .width('100%')
          .height(48)
          .backgroundColor(COLORS.cardBg)
          .borderRadius(RADIUS.input)
          .padding({ left: 16 })
          .type(InputType.Password)
          .margin({ bottom: 16 })
          .onChange((value: string) => { this.password = value })

        TextInput({ placeholder: '请确认密码', text: this.confirmPassword })
          .width('100%')
          .height(48)
          .backgroundColor(COLORS.cardBg)
          .borderRadius(RADIUS.input)
          .padding({ left: 16 })
          .type(InputType.Password)
          .onChange((value: string) => { this.confirmPassword = value })

        Button(this.isLoading ? '注册中...' : '注 册')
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
            this.handleRegister();
          })
      }
      .width('100%')
      .padding(24)
      .margin({ top: 40 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(COLORS.background)
  }
}
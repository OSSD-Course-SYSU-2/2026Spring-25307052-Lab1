import router from '@ohos.router';
import { common } from '@kit.AbilityKit';
import { StorageUtil } from '../utils/StorageUtil';
import { promptAction } from '@kit.ArkUI';
import { COLORS, RADIUS, SHADOWS } from '../common/Theme';

@Entry
@Component
struct ChangePassword {
  @State oldPassword: string = '';
  @State newPassword: string = '';
  @State confirmPassword: string = '';
  @State isLoading: boolean = false;

  async handleChange() {
    if (this.oldPassword.trim() === '' || this.newPassword.trim() === '') {
      promptAction.showToast({ message: '请填写完整信息', duration: 1500 });
      return;
    }

    if (this.newPassword.length < 6) {
      promptAction.showToast({ message: '新密码至少6位', duration: 1500 });
      return;
    }

    if (this.newPassword !== this.confirmPassword) {
      promptAction.showToast({ message: '两次密码不一致', duration: 1500 });
      return;
    }

    this.isLoading = true;
    let context = getContext() as common.UIAbilityContext;
    let user = await StorageUtil.getCurrentUser(context);
    if (!user) {
      promptAction.showToast({ message: '请先登录', duration: 1500 });
      this.isLoading = false;
      return;
    }

    let result = await StorageUtil.changePassword(context, user.username, this.oldPassword.trim(), this.newPassword.trim());
    this.isLoading = false;

    if (result.success) {
      promptAction.showToast({ message: '密码修改成功', duration: 1500 });
      router.back();
    } else {
      promptAction.showToast({ message: result.message, duration: 1500 });
    }
  }

  build() {
    Column() {
      Row() {
        Button('返回')
          .onClick(() => {
            router.back();
          })
        Text('修改密码')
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
        TextInput({ placeholder: '请输入原密码', text: this.oldPassword })
          .width('100%')
          .height(48)
          .backgroundColor(COLORS.cardBg)
          .borderRadius(RADIUS.input)
          .padding({ left: 16 })
          .type(InputType.Password)
          .margin({ bottom: 16 })
          .onChange((value: string) => { this.oldPassword = value })

        TextInput({ placeholder: '请输入新密码（至少6位）', text: this.newPassword })
          .width('100%')
          .height(48)
          .backgroundColor(COLORS.cardBg)
          .borderRadius(RADIUS.input)
          .padding({ left: 16 })
          .type(InputType.Password)
          .margin({ bottom: 16 })
          .onChange((value: string) => { this.newPassword = value })

        TextInput({ placeholder: '请确认新密码', text: this.confirmPassword })
          .width('100%')
          .height(48)
          .backgroundColor(COLORS.cardBg)
          .borderRadius(RADIUS.input)
          .padding({ left: 16 })
          .type(InputType.Password)
          .onChange((value: string) => { this.confirmPassword = value })

        Button(this.isLoading ? '修改中...' : '确认修改')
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
            this.handleChange();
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
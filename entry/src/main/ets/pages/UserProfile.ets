import router from '@ohos.router';
import { common } from '@kit.AbilityKit';
import { StorageUtil, UserInfo } from '../utils/StorageUtil';
import { promptAction } from '@kit.ArkUI';
import { COLORS, RADIUS, SHADOWS, FONTS } from '../common/Theme';

@Entry
@Component
struct UserProfile {
  @State user: UserInfo | null = null;

  async aboutToAppear() {
    let context = getContext() as common.UIAbilityContext;
    this.user = await StorageUtil.getCurrentUser(context);
  }

  async handleLogout() {
    let context = getContext() as common.UIAbilityContext;
    await StorageUtil.logoutUser(context);
    promptAction.showToast({ message: '已退出', duration: 1500 });
    router.replaceUrl({ url: 'pages/Login/Login' });
  }

  goToChangePassword() {
    router.pushUrl({ url: 'pages/ChangePassword' });
  }

  build() {
    Column() {
      // ===== 标题栏（含返回按钮） =====
      Row() {
        Button('← 返回')
          .backgroundColor(Color.Transparent)
          .fontColor(COLORS.textPrimary)
          .fontSize(16)
          .onClick(() => {
            router.back();
          })

        Text('个人中心')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor(COLORS.textPrimary)
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        Blank().width(48)
      }
      .width('100%')
      .padding(16)

      if (this.user) {
        Column() {
          // 用户头像和信息
          Column() {
            Text('👤')
              .fontSize(80)
              .margin({ bottom: 12 })
            Text(this.user.nickname || this.user.username)
              .fontSize(24)
              .fontWeight(FontWeight.Bold)
              .fontColor(COLORS.textPrimary)
            Text('@' + this.user.username)
              .fontSize(14)
              .fontColor(COLORS.textSecondary)
              .margin({ top: 4 })
            Text('注册于 ' + this.user.createdAt.substring(0, 10))
              .fontSize(12)
              .fontColor('#CCCCCC')
              .margin({ top: 8 })
          }
          .width('100%')
          .padding(24)
          .backgroundColor(COLORS.cardBg)
          .borderRadius(RADIUS.card)
          .margin({ bottom: 24 })
          .shadow(SHADOWS.card)

          // 功能菜单
          Column() {
            this.MenuItem('🔑', '修改密码', () => { this.goToChangePassword() })
            this.MenuItem('🚪', '退出登录', () => { this.handleLogout() })
          }
          .width('100%')
          .backgroundColor(COLORS.cardBg)
          .borderRadius(RADIUS.card)
          .shadow(SHADOWS.card)
        }
        .width('100%')
        .padding(16)
        .layoutWeight(1)
      } else {
        Column() {
          Text('请先登录')
            .fontSize(18)
            .fontColor(COLORS.textSecondary)
          Button('去登录')
            .width(150)
            .height(44)
            .backgroundColor(COLORS.primary)
            .borderRadius(RADIUS.button)
            .fontColor(Color.White)
            .margin({ top: 20 })
            .onClick(() => {
              router.replaceUrl({ url: 'pages/Login/Login' });
            })
        }
        .width('100%')
        .height('70%')
        .justifyContent(FlexAlign.Center)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(COLORS.background)
  }

  @Builder
  MenuItem(icon: string, title: string, onClick: () => void) {
    Row() {
      Text(icon)
        .fontSize(20)
        .margin({ right: 12 })
      Text(title)
        .fontSize(16)
        .fontColor(COLORS.textPrimary)
      Blank()
      Text('›')
        .fontSize(20)
        .fontColor('#CCCCCC')
    }
    .width('100%')
    .padding(16)
    .onClick(() => { onClick() })
  }
}
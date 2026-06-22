import { Badge } from '../utils/StorageUtil';
import { COLORS, RADIUS } from '../common/Theme';

@Component
export struct BadgeCard {
  @Prop badge: Badge = { id: '', icon: '', name: '', description: '', unlocked: false };

  build() {
    Column() {
      Text(this.badge.icon)
        .fontSize(36)
        .margin({ bottom: 8 })

      Text(this.badge.name)
        .fontSize(14)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.badge.unlocked ? COLORS.textPrimary : '#999999')

      Text(this.badge.description)
        .fontSize(11)
        .fontColor('#CCCCCC')
        .margin({ top: 4 })
    }
    .width(90)
    .height(110)
    .padding(12)
    .backgroundColor(this.badge.unlocked ? COLORS.primaryLight : '#F5F5F5')
    .borderRadius(RADIUS.card)
    .border({
      width: 1,
      color: this.badge.unlocked ? COLORS.primary : '#EEEEEE'
    })
    .margin({ right: 8, bottom: 8 })
    .opacity(this.badge.unlocked ? 1 : 0.6)
  }
}
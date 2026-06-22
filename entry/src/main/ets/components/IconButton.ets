import { COLORS, RADIUS, SHADOWS } from '../common/Theme';

@Component
export struct IconButton {
  @Prop icon: string = '';
  @Prop onClick: () => void = () => {};
  @Prop backgroundColor: string = COLORS.primary;

  build() {
    Button(this.icon)
      .width(48)
      .height(48)
      .backgroundColor(this.backgroundColor)
      .borderRadius(RADIUS.button)
      .fontSize(24)
      .shadow(SHADOWS.button)
      .onClick(() => this.onClick())
  }
}


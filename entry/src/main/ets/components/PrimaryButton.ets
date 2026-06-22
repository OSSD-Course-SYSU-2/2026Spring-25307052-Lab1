import { COLORS, RADIUS, SHADOWS } from '../common/Theme';

@Component
export struct PrimaryButton {
  @Prop text: string = '';
  @Prop onClick: () => void = () => {};
  @Prop enabled: boolean = true;
  @Prop width: Length = '90%';
  @Prop backgroundColor: string = COLORS.primary;

  build() {
    Button(this.text)
      .width(this.width)
      .height(48)
      .backgroundColor(this.enabled ? this.backgroundColor : '#CCCCCC')
      .borderRadius(RADIUS.button)
      .fontColor(Color.White)
      .fontSize(16)
      .fontWeight(FontWeight.Medium)
      .shadow(SHADOWS.button)
      .enabled(this.enabled)
      .onClick(() => {
        if (this.enabled) this.onClick();
      })
  }
}
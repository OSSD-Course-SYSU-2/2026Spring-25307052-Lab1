@Component
export struct HealthCard {
  @Prop title: string = '';
  @Prop value: string = '';
  @Prop unit: string = '';

  build() {
    Row() {
      Text(this.title)
        .fontSize(16)
        .fontColor('#666666')
        .layoutWeight(1)

      Text(this.value)
        .fontSize(24)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')

      Text(this.unit)
        .fontSize(14)
        .fontColor('#999999')
        .margin({ left: 4 })
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#F5F5F5')
    .borderRadius(12)
    .margin({ bottom: 10 })
  }
}
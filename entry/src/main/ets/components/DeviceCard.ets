import { Device, DeviceType } from '../model/Device';

// 设备卡片自定义组件：展示设备状态，并向上层页面上报开关、档位、温度变更事件
@Component
export struct DeviceCard {
  @ObjectLink device: Device;
  onToggle: (id: string) => void = () => {};
  onLevelChange: (id: string, delta: number) => void = () => {};
  onTempChange: (id: string, delta: number) => void = () => {};

  private label(): string {
    switch (this.device.type) {
      case DeviceType.LIGHT:
        return '灯';
      case DeviceType.AIRCON:
        return '调';
      case DeviceType.CURTAIN:
        return '帘';
      case DeviceType.FAN:
        return '扇';
      case DeviceType.HUMIDIFIER:
        return '湿';
      default:
        return '台';
    }
  }

  @Builder
  levelController() {
    Row({ space: 8 }) {
      Button('-').width(32).height(28)
        .onClick(() => this.onLevelChange(this.device.id, -1));
      Text(`档位 ${this.device.level}`).fontSize(14);
      Button('+').width(32).height(28)
        .onClick(() => this.onLevelChange(this.device.id, 1));
    }
  }

  @Builder
  tempController() {
    Row({ space: 8 }) {
      Button('-').width(32).height(28)
        .onClick(() => this.onTempChange(this.device.id, -1));
      Text(`${this.device.temp}℃`).fontSize(14);
      Button('+').width(32).height(28)
        .onClick(() => this.onTempChange(this.device.id, 1));
    }
  }

  build() {
    Row({ space: 12 }) {
      Text(this.label())
        .fontSize(16).fontWeight(FontWeight.Bold)
        .width(40).height(40).textAlign(TextAlign.Center)
        .borderRadius(20)
        .backgroundColor(this.device.on ? '#2E7D32' : '#D0D3D6')
        .fontColor(Color.White);

      Column({ space: 4 }) {
        Text(this.device.name).fontSize(16).fontWeight(FontWeight.Medium);
        if (this.device.type === DeviceType.AIRCON && this.device.on) {
          this.tempController();
        } else if (this.device.type === DeviceType.FAN && this.device.on) {
          this.levelController();
        } else {
          Text(this.device.on ? '运行中' : '已关闭')
            .fontSize(12)
            .fontColor(this.device.on ? '#2E7D32' : '#999999');
        }
      }

      Blank();
      Toggle({ type: ToggleType.Switch, isOn: this.device.on })
        .onChange(() => this.onToggle(this.device.id));
    }
    .padding(14)
    .borderRadius(16)
    .backgroundColor(this.device.on ? '#E8F3FF' : '#F5F6F8')
    .width('100%');
  }
}

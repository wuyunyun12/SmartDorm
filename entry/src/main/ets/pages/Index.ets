import { router } from '@kit.ArkUI';
import { Device } from '../model/Device';
import { EnvState } from '../model/EnvState';
import { AutoRule } from '../model/AutoRule';
import { RuleEngine } from '../engine/RuleEngine';
import { Store } from '../utils/Store';
import { DeviceCard } from '../components/DeviceCard';


@Entry
@Component
struct Index {
  @State devices: Device[] = [];
  @State env: EnvState = new EnvState();
  @State rule: AutoRule = new AutoRule();
  @State logs: string[] = [];
  private timer: number = -1;

  aboutToAppear(): void {
    this.devices = Store.loadDevices();
    this.env = Store.loadEnv();
    this.rule = Store.loadRule();
    this.runEngine('启动恢复');

    this.timer = setInterval(() => {
      this.mockEnvDrift();
      this.runEngine('环境巡检');
    }, 3000);
  }

  aboutToDisappear(): void {
    if (this.timer !== -1) {
      clearInterval(this.timer);
    }
  }

  private mockEnvDrift(): void {
    const t: number = this.env.temperature + (Math.random() - 0.5) * 1.6;
    const h: number = this.env.humidity + (Math.random() - 0.5) * 4;
    this.env = new EnvState(
      Math.min(35, Math.max(18, t)),
      Math.min(80, Math.max(25, h)));
    Store.saveEnv(this.env);
  }

  private runEngine(source: string): void {
    const logs: string[] = RuleEngine.evaluate(this.env, this.devices, this.rule);
    this.logs = [`[${source}] ${logs[0]}`, ...this.logs].slice(0, 5);
    Store.saveDevices(this.devices);
  }

  private toggleDevice(id: string): void {
    const d = this.devices.find((item: Device) => item.id === id);
    if (d) {
      d.on = !d.on;
      Store.saveDevices(this.devices);
    }
  }

  private changeLevel(id: string, delta: number): void {
    const d = this.devices.find((item: Device) => item.id === id);
    if (d) {
      d.level = Math.min(3, Math.max(1, d.level + delta));
      Store.saveDevices(this.devices);
    }
  }

  private changeTemp(id: string, delta: number): void {
    const d = this.devices.find((item: Device) => item.id === id);
    if (d) {
      d.temp = Math.min(30, Math.max(16, d.temp + delta));
      Store.saveDevices(this.devices);
    }
  }

  build() {
    Column({ space: 12 }) {
      Row() {
        Column({ space: 4 }) {
          Text(`室温 ${this.env.temperature.toFixed(1)}℃`)
            .fontSize(22).fontWeight(FontWeight.Bold);
          Text(`湿度 ${this.env.humidity.toFixed(0)}%`)
            .fontSize(14).fontColor('#666666');
        }
        Blank();
        Button('规则编排')
          .onClick(() => router.pushUrl({ url: 'pages/RulePage' }));
      }
      .width('100%').padding(16);

      List({ space: 12 }) {
        ForEach(this.devices, (d: Device) => {
          ListItem() {
            DeviceCard({
              device: d,
              onToggle: (id: string) => this.toggleDevice(id),
              onLevelChange: (id: string, delta: number) => this.changeLevel(id, delta),
              onTempChange: (id: string, delta: number) => this.changeTemp(id, delta)
            });
          }
        });
      }
      .layoutWeight(1)
      .padding({ left: 16, right: 16 });

      Column({ space: 4 }) {
        Text('联动日志').fontSize(14).fontWeight(FontWeight.Medium);
        ForEach(this.logs, (log: string) => {
          Text(log).fontSize(12).fontColor('#555555');
        });
      }
      .width('100%').padding(16).alignItems(HorizontalAlign.Start);
    }
    .width('100%').height('100%').backgroundColor('#F2F3F5');
  }
}

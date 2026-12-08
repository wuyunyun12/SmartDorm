import { router } from '@kit.ArkUI';
import { AutoRule } from '../model/AutoRule';
import { Store } from '../utils/Store';

// 规则编排页面：配置联动总开关、高温阈值、低湿阈值与夜间模式
@Entry
@Component
struct RulePage {
  @State rule: AutoRule = new AutoRule();

  aboutToAppear(): void {
    this.rule = Store.loadRule();
  }

  private persist(): void {
    Store.saveRule(this.rule);
  }

  build() {
    Column({ space: 16 }) {
      Row() {
        Button('返回').onClick(() => router.back());
        Text('规则编排').fontSize(18).fontWeight(FontWeight.Bold);
        Blank();
      }
      .width('100%').padding(16);

      Row() {
        Text('自动联动总开关').fontSize(16);
        Blank();
        Toggle({ type: ToggleType.Switch, isOn: this.rule.enabled })
          .onChange((v: boolean) => {
            this.rule.enabled = v;
            this.persist();
          });
      }
      .padding(16).width('100%');

      Row() {
        Text(`高温开空调阈值：${this.rule.tempThreshold}℃`).fontSize(16);
        Blank();
        Button('-').width(32).height(28).onClick(() => {
          this.rule.tempThreshold = Math.min(35, Math.max(24, this.rule.tempThreshold - 1));
          this.persist();
        });
        Button('+').width(32).height(28).onClick(() => {
          this.rule.tempThreshold = Math.min(35, Math.max(24, this.rule.tempThreshold + 1));
          this.persist();
        });
      }
      .padding(16).width('100%');

      Row() {
        Text(`低湿开加湿器阈值：${this.rule.humidityThreshold}%`).fontSize(16);
        Blank();
        Button('-').width(32).height(28).onClick(() => {
          this.rule.humidityThreshold = Math.min(60, Math.max(30, this.rule.humidityThreshold - 5));
          this.persist();
        });
        Button('+').width(32).height(28).onClick(() => {
          this.rule.humidityThreshold = Math.min(60, Math.max(30, this.rule.humidityThreshold + 5));
          this.persist();
        });
      }
      .padding(16).width('100%');

      Row() {
        Text('夜间自动关灯关窗帘（23:00-06:00）').fontSize(16);
        Blank();
        Toggle({ type: ToggleType.Switch, isOn: this.rule.nightMode })
          .onChange((v: boolean) => {
            this.rule.nightMode = v;
            this.persist();
          });
      }
      .padding(16).width('100%');
    }
    .width('100%').height('100%').backgroundColor('#F2F3F5');
  }
}

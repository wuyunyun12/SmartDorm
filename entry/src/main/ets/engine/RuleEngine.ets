import { Device, DeviceType } from '../model/Device';
import { EnvState } from '../model/EnvState';
import { AutoRule } from '../model/AutoRule';

// 规则引擎：根据环境状态与规则配置，执行真实的条件判断、状态更新与联动动作
export class RuleEngine {
  static evaluate(env: EnvState, devices: Device[], rule: AutoRule): string[] {
    const logs: string[] = [];

    // 规则总开关关闭时不执行任何自动动作
    if (!rule.enabled) {
      logs.push('规则联动已关闭，未执行自动动作。');
      return logs;
    }

    // 规则一：室温达到高温阈值，自动开启空调
    if (env.temperature >= rule.tempThreshold) {
      const aircon = devices.find((d: Device) => d.type === DeviceType.AIRCON);
      if (aircon && !aircon.on) {
        aircon.on = true;
        logs.push(`室温 ${env.temperature.toFixed(1)}℃ ≥ ${rule.tempThreshold}℃，空调自动开启。`);
      }
    }

    // 规则二：湿度低于低湿阈值，自动开启加湿器
    if (env.humidity <= rule.humidityThreshold) {
      const humidifier = devices.find((d: Device) => d.type === DeviceType.HUMIDIFIER);
      if (humidifier && !humidifier.on) {
        humidifier.on = true;
        logs.push(`湿度 ${env.humidity.toFixed(0)}% ≤ ${rule.humidityThreshold}%，加湿器自动开启。`);
      }
    }

    // 规则三：夜间时段（23:00-06:00）自动关灯、关窗帘
    if (rule.nightMode) {
      const hour: number = new Date().getHours();
      const isNight: boolean = hour >= 23 || hour < 6;
      if (isNight) {
        devices.forEach((d: Device) => {
          if ((d.type === DeviceType.LIGHT || d.type === DeviceType.DESK_LAMP ||
            d.type === DeviceType.CURTAIN) && d.on) {
            d.on = false;
            logs.push(`夜间时段，${d.name}自动关闭。`);
          }
        });
      }
    }

    if (logs.length === 0) {
      logs.push('环境处于舒适区间，设备保持当前状态。');
    }
    return logs;
  }
}

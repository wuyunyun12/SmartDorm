import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';
import { Device, DeviceType } from '../model/Device';
import { EnvState } from '../model/EnvState';
import { AutoRule } from '../model/AutoRule';

const STORE_NAME: string = 'smartdorm_pref';

// 数据持久化封装：设备状态、规则配置、环境值写入 Preferences，应用关闭重启后可恢复
export class Store {
  private static pref: preferences.Preferences | null = null;

  static init(context: common.Context): void {
    Store.pref = preferences.getPreferencesSync(context, { name: STORE_NAME });
  }

  static saveDevices(devices: Device[]): void {
    if (!Store.pref) {
      return;
    }
    Store.pref.putSync('devices', JSON.stringify(devices));
    Store.pref.flush();
  }

  static loadDevices(): Device[] {
    if (!Store.pref) {
      return Store.defaultDevices();
    }
    const raw: string = Store.pref.getSync('devices', '') as string;
    if (!raw) {
      return Store.defaultDevices();
    }
    try {
      const arr = JSON.parse(raw) as Record<string, Object>[];
      return arr.map((item: Record<string, Object>) => new Device(
        item.id as string,
        item.name as string,
        item.type as DeviceType,
        item.on as boolean,
        item.level as number,
        item.temp as number));
    } catch (e) {
      return Store.defaultDevices();
    }
  }

  static saveRule(rule: AutoRule): void {
    if (!Store.pref) {
      return;
    }
    Store.pref.putSync('rule', JSON.stringify(rule));
    Store.pref.flush();
  }

  static loadRule(): AutoRule {
    if (!Store.pref) {
      return new AutoRule();
    }
    const raw: string = Store.pref.getSync('rule', '') as string;
    if (!raw) {
      return new AutoRule();
    }
    try {
      const o = JSON.parse(raw) as Record<string, Object>;
      return new AutoRule(
        o.enabled as boolean,
        o.tempThreshold as number,
        o.humidityThreshold as number,
        o.nightMode as boolean);
    } catch (e) {
      return new AutoRule();
    }
  }

  static saveEnv(env: EnvState): void {
    if (!Store.pref) {
      return;
    }
    Store.pref.putSync('env', JSON.stringify(env));
    Store.pref.flush();
  }

  static loadEnv(): EnvState {
    if (!Store.pref) {
      return new EnvState();
    }
    const raw: string = Store.pref.getSync('env', '') as string;
    if (!raw) {
      return new EnvState();
    }
    try {
      const o = JSON.parse(raw) as Record<string, Object>;
      return new EnvState(o.temperature as number, o.humidity as number);
    } catch (e) {
      return new EnvState();
    }
  }

  private static defaultDevices(): Device[] {
    return [
      new Device('d1', '顶灯', DeviceType.LIGHT, false, 1, 26),
      new Device('d2', '空调', DeviceType.AIRCON, false, 1, 26),
      new Device('d3', '窗帘', DeviceType.CURTAIN, false, 1, 26),
      new Device('d4', '风扇', DeviceType.FAN, false, 1, 26),
      new Device('d5', '加湿器', DeviceType.HUMIDIFIER, false, 1, 26),
      new Device('d6', '台灯', DeviceType.DESK_LAMP, false, 1, 26)
    ];
  }
}

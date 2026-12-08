// 设备类型枚举
export enum DeviceType {
  LIGHT = 'LIGHT',             // 顶灯
  AIRCON = 'AIRCON',           // 空调
  CURTAIN = 'CURTAIN',         // 窗帘
  FAN = 'FAN',                 // 风扇
  HUMIDIFIER = 'HUMIDIFIER',   // 加湿器
  DESK_LAMP = 'DESK_LAMP'      // 台灯
}

// 宿舍设备数据模型（面向对象封装，@Observed 支持状态驱动界面刷新）
@Observed
export class Device {
  id: string;          // 设备唯一标识
  name: string;        // 设备名称
  type: DeviceType;    // 设备类型
  on: boolean;         // 开关状态
  level: number;       // 档位 1~3（风扇/空调使用）
  temp: number;        // 空调设定温度 16~30℃

  constructor(id: string, name: string, type: DeviceType,
    on: boolean = false, level: number = 1, temp: number = 26) {
    this.id = id;
    this.name = name;
    this.type = type;
    this.on = on;
    this.level = level;
    this.temp = temp;
  }
}

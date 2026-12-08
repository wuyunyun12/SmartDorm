// 自动联动规则配置模型
export class AutoRule {
  enabled: boolean;          // 规则联动总开关
  tempThreshold: number;      // 高温阈值（℃）：室温达到后自动开启空调
  humidityThreshold: number;  // 低湿阈值（%）：湿度低于后自动开启加湿器
  nightMode: boolean;         // 夜间模式：23:00-06:00 自动关灯、关窗帘

  constructor(enabled: boolean = true, tempThreshold: number = 28,
    humidityThreshold: number = 40, nightMode: boolean = true) {
    this.enabled = enabled;
    this.tempThreshold = tempThreshold;
    this.humidityThreshold = humidityThreshold;
    this.nightMode = nightMode;
  }
}

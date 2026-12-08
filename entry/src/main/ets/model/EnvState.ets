// 宿舍环境状态（Mock 传感器采集数据）
export class EnvState {
  temperature: number;  // 室温，单位 ℃
  humidity: number;     // 相对湿度，单位 %

  constructor(temperature: number = 26.0, humidity: number = 55.0) {
    this.temperature = temperature;
    this.humidity = humidity;
  }
}

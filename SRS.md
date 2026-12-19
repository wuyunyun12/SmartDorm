# 软件需求说明书 —— 智宿管家 SmartDorm

> 《移动应用开发基础》期末大作业 · 主题三：智能场景规则编排与交互仿真系统
> 基于 HarmonyOS（ArkTS / ArkUI，Stage 模型）的智能宿舍联动控制应用。

## 一、引言

### 1.1 项目背景与目标

面向宿舍场景，实现一个设备状态可查看、可手动控制、环境数据可仿真、规则可配置并自动联动的智能宿舍应用。应用通过定时模拟室温、湿度变化，由规则引擎执行条件判断与设备状态更新；设备状态、规则配置与环境数据均通过 Preferences 持久化，应用关闭并重新启动后可自动恢复。

### 1.2 运行环境

- 开发工具：DevEco Studio
- 兼容 SDK：Compatible SDK 5.0.5(17)，Stage 模型
- 开发语言：ArkTS；UI 框架：ArkUI 声明式开发范式
- 调试方式：Previewer 预览器 / 本地模拟器 / 真机调试

### 1.3 用户角色

单用户本地应用，使用者为宿舍住户，在主页面查看与控制设备、在规则编排页配置联动规则。

## 二、功能需求（功能模块）

| 编号 | 功能模块 | 功能描述 | 输入 | 输出 / 结果 | 约束与边界 |
|---|---|---|---|---|---|
| F1 | 设备状态展示 | 顶灯、空调、窗帘、风扇、加湿器、台灯共 6 台设备，以卡片展示开关与运行参数 | 设备数据模型 | 设备名称、开关状态、档位 / 温度 | 6 台设备固定编号 d1~d6 |
| F2 | 手动交互控制 | 手动切换设备开关；调节风扇档位；调节空调温度，操作后界面即时刷新 | 开关点击、档位 +/-、温度 +/- | 设备状态更新并驱动卡片刷新 | 风扇档位 1~3；空调温度 16~30℃ |
| F3 | 环境 Mock 仿真 | 每 3 秒模拟一次室温、湿度随机扰动，并做上下边界约束 | 上一轮环境值 + 随机扰动 | 新的室温、湿度并写回存储 | 室温 18~35℃；湿度 25~80% |
| F4 | 规则编排 | 在规则页配置联动总开关、高温阈值、低湿阈值、夜间模式 | 开关切换、阈值 +/- | 规则配置更新并持久化 | 高温阈值 24~35℃；低湿阈值 30~60% |
| F5 | 自动联动规则引擎 | 按规则条件判断并联动设备，生成执行日志 | 当前环境、设备列表、规则配置 | 设备状态变更 + 联动日志 | 总开关关闭时不执行自动动作 |
| F6 | 数据持久化 | 设备状态、规则配置、环境值写入 Preferences，重启后恢复 | 应用退出 / 状态变更 | 下次启动读取上次状态 | 无历史数据或解析失败时回退默认值 |
| F7 | 联动日志 | 页面底部展示最近规则执行记录 | 引擎执行结果 | 最近 5 条日志 | 仅保留最新 5 条 |

### 2.1 自动联动规则说明

- 规则一：室温 ≥ 高温阈值 → 自动开启空调（空调当前为关闭时才触发动作）。
- 规则二：湿度 ≤ 低湿阈值 → 自动开启加湿器（加湿器当前为关闭时才触发动作）。
- 规则三：夜间时段（23:00–06:00）→ 自动关闭灯具（顶灯、台灯）与窗帘。
- 规则总开关关闭时，不执行任何自动动作。

## 三、整体架构

应用采用 Stage 模型分层结构，源码位于 `entry/src/main/ets/`：

```
entry/src/main/ets/
├── entryability/EntryAbility.ets      # 入口 Ability：初始化持久化存储、加载主页面
├── model/                            # 数据模型层：Device / EnvState / AutoRule
├── engine/RuleEngine.ets             # 规则引擎层：条件判断、状态更新、联动日志
├── utils/Store.ets                  # 持久化封装层：Preferences 读写与异常兜底
├── components/DeviceCard.ets        # 视图组件层：设备卡片自定义组件
└── pages/                           # 页面层：Index 主页面、RulePage 规则编排页
```

架构分层说明：

- **页面层（pages）**：负责界面渲染与用户交互，接收组件回调，调用引擎与存储。
- **组件层（components）**：可复用的设备卡片，通过回调事件向上层页面上报操作。
- **引擎层（engine）**：纯逻辑判断，不直接操作 UI，根据环境与规则更新设备状态。
- **模型层（model）**：定义设备、环境、规则的数据结构与默认值。
- **工具层（utils）**：封装 Preferences 读写，屏蔽持久化细节，提供默认值兜底。

页面路由在 `entry/src/main/resources/base/profile/main_pages.json` 中注册，主页面通过 `router.pushUrl` 跳转规则编排页，规则页通过 `router.back()` 返回主页面。

## 四、成员分工

本项目为独立完成，分工如下：

| 姓名 | 学号 | 班级 | 承担内容 |
|---|---|---|---|
| 吴云云 | 202403132123 | 24物联2 | 需求分析、界面设计、规则引擎与数据模型实现、持久化封装、页面路由、测试与文档撰写 |

## 五、模块接口

### 5.1 数据模型接口

**Device（设备模型）**

| 成员 | 类型 | 说明 |
|---|---|---|
| `id: string` | string | 设备唯一标识（d1~d6） |
| `name: string` | string | 设备名称 |
| `type: DeviceType` | enum | 设备类型 |
| `on: boolean` | boolean | 开关状态 |
| `level: number` | number | 档位 1~3（风扇 / 空调使用） |
| `temp: number` | number | 空调设定温度 16~30℃ |
| 构造方法 | `constructor(id, name, type, on?, level?, temp?)` | 缺省值：关闭、1 档、26℃ |

**EnvState（环境模型）**

| 成员 | 类型 | 说明 |
|---|---|---|
| `temperature: number` | number | 室温，单位 ℃ |
| `humidity: number` | number | 相对湿度，单位 % |
| 构造方法 | `constructor(temperature?, humidity?)` | 缺省值：26.0℃、55% |

**AutoRule（规则配置模型）**

| 成员 | 类型 | 说明 |
|---|---|---|
| `enabled: boolean` | boolean | 规则联动总开关 |
| `tempThreshold: number` | number | 高温阈值（℃），默认 28 |
| `humidityThreshold: number` | number | 低湿阈值（%），默认 40 |
| `nightMode: boolean` | boolean | 夜间模式开关，默认开启 |

### 5.2 规则引擎接口

`RuleEngine.evaluate(env: EnvState, devices: Device[], rule: AutoRule): string[]`

- 输入：当前环境状态、设备列表、规则配置。
- 处理：总开关判断 → 高温开空调 → 低湿开加湿器 → 夜间关灯关窗帘。
- 返回：本次执行产生的动作日志字符串数组；无动作时返回「环境处于舒适区间」类提示。

### 5.3 持久化接口（Store 静态方法）

| 方法 | 说明 |
|---|---|
| `Store.init(context: common.Context): void` | 在 Ability 启动时初始化 Preferences 实例 |
| `Store.saveDevices(devices: Device[]): void` | 保存设备列表 |
| `Store.loadDevices(): Device[]` | 读取设备列表，失败返回默认 6 台设备 |
| `Store.saveRule(rule: AutoRule): void` | 保存规则配置 |
| `Store.loadRule(): AutoRule` | 读取规则配置，失败返回默认规则 |
| `Store.saveEnv(env: EnvState): void` | 保存环境状态 |
| `Store.loadEnv(): EnvState` | 读取环境状态，失败返回默认环境 |

### 5.4 组件与页面接口

**DeviceCard（设备卡片组件）**

| 回调属性 | 签名 | 触发时机 |
|---|---|---|
| `onToggle` | `(id: string) => void` | 点击设备开关 |
| `onLevelChange` | `(id: string, delta: number) => void` | 档位 +/- 操作 |
| `onTempChange` | `(id: string, delta: number) => void` | 温度 +/- 操作 |

**页面路由**

- 主页面 `pages/Index.ets`：`router.pushUrl({ url: 'pages/RulePage' })` 进入规则页。
- 规则页 `pages/RulePage.ets`：`router.back()` 返回主页面。

## 六、数据结构

### 6.1 设备类型枚举 DeviceType

| 枚举值 | 含义 |
|---|---|
| `LIGHT` | 顶灯 |
| `AIRCON` | 空调 |
| `CURTAIN` | 窗帘 |
| `FAN` | 风扇 |
| `HUMIDIFIER` | 加湿器 |
| `DESK_LAMP` | 台灯 |

### 6.2 初始设备清单

| 编号 | 名称 | 类型 | 初始状态 |
|---|---|---|---|
| d1 | 顶灯 | LIGHT | 关闭 |
| d2 | 空调 | AIRCON | 关闭 |
| d3 | 窗帘 | CURTAIN | 关闭 |
| d4 | 风扇 | FAN | 关闭 |
| d5 | 加湿器 | HUMIDIFIER | 关闭 |
| d6 | 台灯 | DESK_LAMP | 关闭 |

### 6.3 日志数据结构

主页面维护 `logs: string[]` 字符串数组，新日志插入队首，保留最近 5 条；日志条目格式为 `[来源] 动作描述`，来源包括「启动恢复」「环境巡检」。

## 七、存储方式

### 7.1 存储方案

采用 HarmonyOS Preferences（`@kit.ArkData`）进行键值对持久化，Preferences 实例名称为 `smartdorm_pref`。复杂对象以 JSON 字符串序列化后写入，读取时反序列化并重建模型对象。

### 7.2 存储键说明

| 存储键 | 对应数据 | 序列化内容 | 读取兜底 |
|---|---|---|---|
| `devices` | 设备列表 Device[] | 设备 id、名称、类型、开关、档位、温度 | 无数据或解析失败 → 默认 6 台设备 |
| `rule` | 规则配置 AutoRule | 总开关、高温阈值、低湿阈值、夜间模式 | 无数据或解析失败 → 默认规则 |
| `env` | 环境状态 EnvState | 室温、湿度 | 无数据或解析失败 → 默认环境 26.0℃ / 55% |

### 7.3 写入时机

- 手动切换开关、调整档位 / 温度后，保存设备列表。
- 规则页修改阈值或开关后，保存规则配置。
- 每 3 秒环境仿真扰动后，保存环境状态。
- 规则引擎巡检更新设备状态后，保存设备列表。

### 7.4 异常兜底

读取时若键不存在、JSON 解析失败，统一回退到对应模型的默认值，保证应用可正常启动运行。

> （注：部分内容由豆包 AI 生成）
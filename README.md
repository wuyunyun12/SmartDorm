# 智宿管家 SmartDorm

> 《移动应用开发基础》期末大作业 · 主题三：智能场景规则编排与交互仿真系统
> 基于 HarmonyOS（ArkTS / ArkUI，Stage 模型）的智能宿舍联动控制应用。

## 一、项目介绍

「智宿管家」面向宿舍场景，提供设备状态展示、手动交互控制、环境 Mock 仿真、规则配置与自动联动能力。应用通过定时模拟室温、湿度变化，由规则引擎执行真实的条件判断与设备状态更新；所有设备状态、规则配置与环境数据均通过 Preferences 持久化，应用关闭并重新启动后可自动恢复。

## 二、功能说明

1. **设备状态展示**：顶灯、空调、窗帘、风扇、加湿器、台灯共 6 台设备，以卡片形式展示开关与运行参数。
2. **手动交互控制**：开关切换；风扇档位调节（1~3 档）；空调温度调节（16~30℃），操作即时反馈并驱动界面刷新。
3. **环境 Mock 仿真**：每 3 秒模拟一次室温 / 湿度随机扰动，并做上下边界约束。
4. **规则编排**：在规则编排页面配置联动总开关、高温开空调阈值、低湿开加湿器阈值、夜间自动关灯关窗帘模式。
5. **自动联动规则引擎**：
   - 室温 ≥ 高温阈值 → 自动开启空调；
   - 湿度 ≤ 低湿阈值 → 自动开启加湿器；
   - 夜间时段（23:00–06:00）→ 自动关闭灯具与窗帘；
   - 规则总开关关闭时不执行任何自动动作。
6. **数据持久化**：设备状态、规则配置、环境值写入 Preferences；重启应用后自动恢复上次状态。
7. **联动日志**：页面底部展示最近 5 条规则执行记录，便于核查规则触发情况。

## 三、源码结构

```
entry/src/main/ets/
├── entryability/EntryAbility.ets      # 入口 Ability：初始化持久化存储、加载主页面
├── model/
│   ├── Device.ets                     # 设备数据模型（枚举 + @Observed 类）
│   ├── EnvState.ets                   # 环境状态模型（Mock 传感器数据）
│   └── AutoRule.ets                   # 规则配置模型
├── engine/RuleEngine.ets             # 规则引擎：条件判断、状态更新、联动日志
├── utils/Store.ets                    # Preferences 持久化封装（读写与异常兜底）
├── components/DeviceCard.ets          # 设备卡片自定义组件
└── pages/
    ├── Index.ets                      # 主页面：环境展示、设备控制、日志、定时巡检
    └── RulePage.ets                   # 规则编排页面：阈值与规则开关配置

entry/src/main/resources/base/profile/main_pages.json   # 页面路由注册
```

## 四、开发环境

- DevEco Studio：5.0.3 Release
- HarmonyOS SDK：Compatible SDK 5.0.5(17)，Stage 模型工程
- 开发语言：ArkTS；UI 框架：ArkUI 声明式开发范式
- 调试方式：Previewer 预览器 / 本地模拟器 / 真机调试

## 五、运行方式

1. 在 DevEco Studio 中新建 **Stage 模型** Empty Ability 工程，工程名 `SmartDorm`，compatible SDK 选择 5.0.5(17)。
2. 将本仓库 `entry/src/main/ets/` 下的源码按相同目录结构拷贝到工程对应位置，并在 `main_pages.json` 中注册两个页面。
3. 点击 **Run 'entry'**，选择 Previewer、模拟器或真机运行。
4. 操作验证：切换设备开关与档位/温度 → 完全关闭应用 → 重新启动，确认状态已恢复；在规则页调整阈值后重启，确认规则配置已保存。

## 六、运行截图与录屏

- 运行截图：见仓库 `screenshots/` 目录（主页面、规则编排页面）。
- 操作录屏：百度网盘链接：https://pan.baidu.com/s/1AjawH0S7OdryvMXpmTeyfw?pwd=xgxc

## 七、Git 提交说明

- 每个功能模块独立提交，Commit 信息格式：`模块: 本次修改内容`，例如 `engine: 新增高温/低湿/夜间三条联动规则`。
- 个人贡献以本人 GitHub 账号下的真实 Commit 记录与代码变更为准。

> （注：部分内容由豆包 AI 生成）


import { AbilityConstant, UIAbility, Want } from '@kit.AbilityKit';
import { window } from '@kit.ArkUI';
import { Store } from '../utils/Store';

// 应用入口 Ability：初始化持久化存储并加载主页面
export default class EntryAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    // 初始化 Preferences 存储，供各页面读取历史业务数据
    Store.init(this.context);
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    windowStage.loadContent('pages/Index', (err) => {
      if (err.code) {
        console.error('页面加载失败：' + JSON.stringify(err));
        return;
      }
    });
  }
}

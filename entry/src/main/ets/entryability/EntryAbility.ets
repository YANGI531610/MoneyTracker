import { AbilityConstant, UIAbility, Want } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { window } from '@kit.ArkUI';
import { DatabaseHelper } from '../database/DatabaseHelper';

const TAG = 'EntryAbility';
const DOMAIN = 0x0000;

/**
 * 应用入口
 * 负责初始化数据库和全局状态
 */
export default class EntryAbility extends UIAbility {
  /**
   * 创建时初始化数据库
   */
  async onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): Promise<void> {
    hilog.info(DOMAIN, TAG, 'EntryAbility onCreate');

    try {
      await DatabaseHelper.init(this.context);
      hilog.info(DOMAIN, TAG, 'Database initialized successfully');
    } catch (err) {
      hilog.error(DOMAIN, TAG, `Database init failed: ${JSON.stringify(err)}`);
    }

    // 初始化全局状态
    AppStorage.setOrCreate('currentMonth', this.getDefaultMonth());
    AppStorage.setOrCreate('recordsNeedRefresh', 0);
    AppStorage.setOrCreate('selectedRecordId', 0);
  }

  /**
   * 窗口创建
   */
  onWindowStageCreate(windowStage: window.WindowStage): void {
    hilog.info(DOMAIN, TAG, 'onWindowStageCreate');

    windowStage.loadContent('pages/Index', (err) => {
      if (err.code) {
        hilog.error(DOMAIN, TAG, `Failed to load the content: ${JSON.stringify(err)}`);
        return;
      }
      hilog.info(DOMAIN, TAG, 'Succeeded in loading the content');
    });
  }

  /**
   * 窗口销毁
   */
  onWindowStageDestroy(): void {
    hilog.info(DOMAIN, TAG, 'onWindowStageDestroy');
  }

  /**
   * 前台切换
   */
  onForeground(): void {
    hilog.info(DOMAIN, TAG, 'onForeground');
  }

  /**
   * 后台切换
   */
  onBackground(): void {
    hilog.info(DOMAIN, TAG, 'onBackground');
  }

  /**
   * 销毁
   */
  onDestroy(): void {
    hilog.info(DOMAIN, TAG, 'onDestroy');
  }

  private getDefaultMonth(): string {
    const now = new Date();
    const y = now.getFullYear();
    const m = (now.getMonth() + 1).toString().padStart(2, '0');
    return `${y}-${m}`;
  }
}

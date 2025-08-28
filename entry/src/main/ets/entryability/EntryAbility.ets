import { AbilityConstant, ConfigurationConstant, UIAbility, Want } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { window } from '@kit.ArkUI';
import { Logger, PathContext } from '../utils/Logger';

export default class EntryAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    this.context.getApplicationContext().setColorMode(ConfigurationConstant.ColorMode.COLOR_MODE_NOT_SET);
    hilog.info(0x0000, 'testTag', '%{public}s', 'Ability onCreate');
    
    // 调试：获取并记录 filesDir 路径
    try {
      let filesDir: string = this.context.filesDir;
      Logger.logPath('filesDir (onCreate)', filesDir);
      
      // 手动构造路径对象以避免类型问题
      const paths: PathContext = {
        filesDir: this.context.filesDir,
        cacheDir: this.context.cacheDir,
        tempDir: this.context.tempDir,
        databaseDir: this.context.databaseDir,
        preferencesDir: this.context.preferencesDir,
        bundleCodeDir: this.context.bundleCodeDir
      };
      Logger.logAllAppPaths(paths);
    } catch (error) {
      Logger.error('获取 filesDir 路径失败:', error as Error);
    }
  }

  onDestroy(): void {
    hilog.info(0x0000, 'testTag', '%{public}s', 'Ability onDestroy');
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    // Main window is created, set main page for this ability
    hilog.info(0x0000, 'testTag', '%{public}s', 'Ability onWindowStageCreate');
    
    // 调试：在窗口创建后再次记录路径信息
    try {
      let filesDir: string = this.context.filesDir;
      Logger.logPath('filesDir (onWindowStageCreate)', filesDir);
      
      // 记录应用基本信息
      Logger.info('📱 应用上下文类型:', typeof this.context);
      Logger.info('📱 应用启动完成:', 'WindowStageCreate');
      Logger.info('📱 应用初始化状态:', 'Ready');
      
      // 再次输出完整的路径信息供调试
      const paths: PathContext = {
        filesDir: this.context.filesDir,
        cacheDir: this.context.cacheDir,
        tempDir: this.context.tempDir,
        databaseDir: this.context.databaseDir,
        preferencesDir: this.context.preferencesDir,
        bundleCodeDir: this.context.bundleCodeDir
      };
      Logger.logAllAppPaths(paths);
    } catch (error) {
      Logger.error('窗口创建后获取路径信息失败:', error as Error);
    }

    windowStage.loadContent('pages/Index', (err) => {
      if (err.code) {
        hilog.error(0x0000, 'testTag', 'Failed to load the content. Cause: %{public}s', JSON.stringify(err) ?? '');
        return;
      }
      hilog.info(0x0000, 'testTag', 'Succeeded in loading the content.');
    });
  }

  onWindowStageDestroy(): void {
    // Main window is destroyed, release UI related resources
    hilog.info(0x0000, 'testTag', '%{public}s', 'Ability onWindowStageDestroy');
  }

  onForeground(): void {
    // Ability has brought to foreground
    hilog.info(0x0000, 'testTag', '%{public}s', 'Ability onForeground');
  }

  onBackground(): void {
    // Ability has back to background
    hilog.info(0x0000, 'testTag', '%{public}s', 'Ability onBackground');
  }
}
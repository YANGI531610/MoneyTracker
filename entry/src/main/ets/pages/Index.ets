import { HomePage } from './HomePage';
import { StatisticsPage } from './StatisticsPage';
import { SettingsPage } from './SettingsPage';

/**
 * 应用主入口页面
 * Navigation + Tabs 结构，底部三标签
 */
@Entry
@Component
struct Index {
  @State currentTabIndex: number = 0;
  @StorageLink('currentMonth') currentMonth: string = Index.getDefaultMonth();
  @StorageLink('recordsNeedRefresh') recordsRefreshFlag: number = 0;

  private tabTitles: string[] = ['账单', '统计', '设置'];

  static getDefaultMonth(): string {
    const now = new Date();
    const y = now.getFullYear();
    const m = (now.getMonth() + 1).toString().padStart(2, '0');
    return `${y}-${m}`;
  }

  build() {
    Navigation() {
      Tabs({ index: this.currentTabIndex }) {
        TabContent() {
          HomePage()
        }
        .tabBar(this.tabBarBuilder(0, '📋'))

        TabContent() {
          StatisticsPage()
        }
        .tabBar(this.tabBarBuilder(1, '📊'))

        TabContent() {
          SettingsPage()
        }
        .tabBar(this.tabBarBuilder(2, '⚙️'))
      }
      .barPosition(BarPosition.End)
      .barHeight(56)
      .animationDuration(200)
      .onChange((index: number) => {
        this.currentTabIndex = index;
      })
    }
    .title('语音记账')
    .titleMode(NavigationTitleMode.Mini)
    .hideTitleBar(false)
    .mode(NavigationMode.Stack)
  }

  @Builder
  tabBarBuilder(index: number, icon: string) {
    Column() {
      Text(icon)
        .fontSize(22)
        .margin({ top: 4 })
      Text(this.tabTitles[index])
        .fontSize(10)
        .margin({ top: 2, bottom: 4 })
        .fontColor(this.currentTabIndex === index ? '#4CAF50' : '#999999')
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .onClick(() => {
      this.currentTabIndex = index;
    })
  }
}

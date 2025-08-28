import { ChatComponent } from '../components/ChatComponent'
import { ParentPanel } from '../components/ParentPanel'
import { SystemStatusComponent } from '../components/SystemStatus'
import { RagService } from '../common/RagService'
import { Logger } from '../utils/Logger'

@Entry
@Component
struct Index {
  @State private currentTab: number = 0
  @State private isInitializing: boolean = true
  @State private initSuccess: boolean = false
  @State private initError: string = ''
  @State private systemVersion: string = ''
  private ragService: RagService = RagService.getInstance()

  aboutToAppear() {
    // 在页面出现时记录路径信息用于调试
    try {
      const context = getContext(this);
      if (context && context.filesDir) {
        Logger.logPath('Index页面 - filesDir', context.filesDir);
        Logger.info('🔄 Index页面初始化开始，准备初始化RAG系统');
      }
    } catch (error) {
      Logger.error('Index页面获取路径信息失败:', error as Error);
    }
    
    this.initializeRAG()
  }

  build() {
    Column() {
      if (this.isInitializing) {
        // 初始化加载页面
        this.LoadingPage()
      } else if (!this.initSuccess) {
        // 初始化失败页面
        this.ErrorPage()
      } else {
        // 主应用界面
        this.MainApp()
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#f5f5f5')
  }

  @Builder
  LoadingPage() {
    Column() {
      LoadingProgress()
        .width(60)
        .height(60)
        .color('#007AFF')
        .margin({ bottom: 24 })
      
      Text('AI绘本助手')
        .fontSize(24)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .margin({ bottom: 8 })
      
      Text('正在初始化RAG系统...')
        .fontSize(16)
        .fontColor('#666666')
        .margin({ bottom: 16 })
      
      Text('🔗 连接NAPI模块')
        .fontSize(14)
        .fontColor('#999999')
        .margin({ bottom: 8 })
      
      Text('🧠 加载AI引擎')
        .fontSize(14)
        .fontColor('#999999')
        .margin({ bottom: 8 })
      
      Text('📚 初始化向量数据库')
        .fontSize(14)
        .fontColor('#999999')
        .margin({ bottom: 8 })
      
      Text('🎯 验证系统组件')
        .fontSize(14)
        .fontColor('#999999')
        .margin({ bottom: 16 })
      
      Text('请稍候，正在为您准备最佳的AI体验...')
        .fontSize(12)
        .fontColor('#999999')
        .textAlign(TextAlign.Center)
        .padding({ left: 32, right: 32 })
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .backgroundColor('#ffffff')
  }

  @Builder
  ErrorPage() {
    Column() {
      Text('❌')
        .fontSize(48)
        .margin({ bottom: 16 })
      
      Text('系统初始化失败')
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor('#FF5722')
        .margin({ bottom: 8 })
      
      Text(this.initError || 'NAPI模块加载失败')
        .fontSize(14)
        .fontColor('#666666')
        .textAlign(TextAlign.Center)
        .margin({ bottom: 24 })
        .padding({ left: 32, right: 32 })
      
      Column() {
        Text('可能的原因：')
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333333')
          .margin({ bottom: 8 })
        
        Text('• ai_rag NAPI模块未正确部署')
          .fontSize(12)
          .fontColor('#666666')
          .margin({ bottom: 4 })
        
        Text('• NAPI模块版本不兼容')
          .fontSize(12)
          .fontColor('#666666')
          .margin({ bottom: 4 })
        
        Text('• 系统权限不足')
          .fontSize(12)
          .fontColor('#666666')
          .margin({ bottom: 4 })
        
        Text('• Ollama服务未启动')
          .fontSize(12)
          .fontColor('#666666')
          .margin({ bottom: 16 })
      }
      .alignItems(HorizontalAlign.Start)
      .padding({ left: 32, right: 32 })
      
      Column() {
        Text('解决方案：')
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333333')
          .margin({ bottom: 8 })
        
        Text('1. 检查NAPI模块是否正确编译和部署')
          .fontSize(12)
          .fontColor('#666666')
          .margin({ bottom: 4 })
        
        Text('2. 确保Ollama服务正在运行')
          .fontSize(12)
          .fontColor('#666666')
          .margin({ bottom: 4 })
        
        Text('3. 验证应用权限配置')
          .fontSize(12)
          .fontColor('#666666')
          .margin({ bottom: 16 })
      }
      .alignItems(HorizontalAlign.Start)
      .padding({ left: 32, right: 32 })
      
      Button('重新初始化')
        .width(150)
        .height(40)
        .backgroundColor('#007AFF')
        .fontColor('#ffffff')
        .borderRadius(20)
        .onClick(() => {
          this.initializeRAG()
        })
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .backgroundColor('#ffffff')
    .padding({ top: 60, bottom: 60 })
  }

  @Builder
  MainApp() {
    Column() {
      // 顶部标题栏
      Row() {
        Text('AI绘本助手')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
        
        Blank()
        
        // 系统状态指示器
        Row() {
          Circle({ width: 8, height: 8 })
            .fill('#4CAF50')
            .margin({ right: 4 })
          
          Text('NAPI已连接')
            .fontSize(12)
            .fontColor('#4CAF50')
          
          if (this.systemVersion) {
            Text(`v${this.systemVersion}`)
              .fontSize(10)
              .fontColor('#999999')
              .margin({ left: 8 })
          }
        }
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 })
      .backgroundColor('#ffffff')
      .border({ width: { bottom: 1 }, color: '#e0e0e0' })

      // 主内容区域
      Stack() {
        // 聊天界面
        if (this.currentTab === 0) {
          ChatComponent()
        }
        // 家长管理界面
        else if (this.currentTab === 1) {
          ParentPanel()
        }
        // 系统状态界面
        else if (this.currentTab === 2) {
          SystemStatusComponent()
        }
      }
      .layoutWeight(1)

      // 底部导航栏
      Row() {
        this.TabItem(0, '💬', '智能问答')
        this.TabItem(1, '👨‍👩‍👧‍👦', '家长中心')
        this.TabItem(2, '📊', '系统监控')
      }
      .width('100%')
      .height(60)
      .backgroundColor('#ffffff')
      .border({ width: { top: 1 }, color: '#e0e0e0' })
    }
  }

  @Builder
  TabItem(index: number, icon: string, label: string) {
    Column() {
      Text(icon)
        .fontSize(20)
        .margin({ bottom: 2 })
      
      Text(label)
        .fontSize(11)
        .fontColor(this.currentTab === index ? '#007AFF' : '#666666')
        .fontWeight(this.currentTab === index ? FontWeight.Medium : FontWeight.Normal)
    }
    .layoutWeight(1)
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .backgroundColor(this.currentTab === index ? '#f0f8ff' : 'transparent')
    .onClick(() => {
      this.currentTab = index
      Logger.info('切换到标签页:', label)
    })
  }

  /**
   * 初始化RAG系统
   */
  private async initializeRAG() {
    this.isInitializing = true
    this.initSuccess = false
    this.initError = ''
    this.systemVersion = ''

    try {
      Logger.info('开始初始化RAG系统...')

      // 检查NAPI模块可用性
      if (!this.ragService.isNAPIAvailable()) {
        throw new Error('NAPI模块不可用：ai_rag模块加载失败。请检查libai_rag.z.so是否正确部署。')
      }

      // 初始化RAG服务
      const success = await this.ragService.initialize()
      
      if (!success) {
        throw new Error('RAG系统初始化返回失败状态')
      }

      // 验证系统状态
      const status = await this.ragService.getSystemStatus()
      
      if (!status.initialized) {
        throw new Error('系统状态验证失败：未正确初始化')
      }

      // 检查关键组件状态
      const components = status.componentsStatus
      const failedComponents: string[] = []
      
      if (!components.vectorDatabase) failedComponents.push('向量数据库')
      if (!components.ollamaClient) failedComponents.push('Ollama客户端')
      if (!components.contentSafety) failedComponents.push('内容安全')
      if (!components.childMemoryManager) failedComponents.push('记忆管理')

      if (failedComponents.length > 0) {
        throw new Error(`关键组件初始化失败: ${failedComponents.join(', ')}`)
      }

      this.systemVersion = status.version
      this.initSuccess = true
      
      Logger.info('RAG系统初始化成功')
      Logger.info('系统版本:', status.version)
      Logger.info('活跃儿童数:', status.statistics.activeChildren.toString())
      Logger.info('绘本总数:', status.statistics.totalBooks.toString())
      
    } catch (error) {
      Logger.error('RAG初始化失败:', error as Error)
      this.initError = (error as Error).message || '未知错误'
      this.initSuccess = false
      
      // 重置服务状态
      this.ragService.reset()
      
    } finally {
      this.isInitializing = false
    }
  }

  /**
   * 页面即将销毁时的清理
   */
  aboutToDisappear() {
    Logger.info('Index页面即将销毁')
  }
}
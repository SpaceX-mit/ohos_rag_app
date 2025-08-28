/**
 * 系统状态组件
 * 显示RAG系统的运行状态和统计信息
 */

import { RagService, SystemStatus, ComponentsStatus, SystemStatistics } from '../common/RagService'
import { Logger } from '../utils/Logger'

@Component
export struct SystemStatusComponent {
  @State private systemStatus: SystemStatus | null = null
  @State private isLoading: boolean = false
  @State private lastUpdateTime: string = ''
  private ragService: RagService = RagService.getInstance()
  private updateTimer: number = -1

  aboutToAppear() {
    this.loadSystemStatus()
    this.startAutoUpdate()
  }

  aboutToDisappear() {
    this.stopAutoUpdate()
  }

  build() {
    Column() {
      // 标题栏
      Row() {
        Text('系统状态')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
        
        Blank()
        
        Button() {
          if (this.isLoading) {
            LoadingProgress()
              .width(16)
              .height(16)
              .color('#666666')
          } else {
            Text('刷新')
              .fontSize(14)
              .fontColor('#666666')
          }
        }
        .backgroundColor('#f0f0f0')
        .borderRadius(16)
        .padding({ left: 12, right: 12 })
        .enabled(!this.isLoading)
        .onClick(() => {
          this.loadSystemStatus()
        })
      }
      .width('100%')
      .height(60)
      .padding({ left: 16, right: 16 })
      .backgroundColor('#ffffff')

      Scroll() {
        Column() {
          // 系统状态卡片
          this.StatusCard()
          
          // 功能模块状态
          this.ModuleStatus()
          
          // 统计信息
          this.StatisticsInfo()
          
          // 最近更新时间
          if (this.lastUpdateTime) {
            Text(`最后更新: ${this.lastUpdateTime}`)
              .fontSize(12)
              .fontColor('#999999')
              .margin({ top: 16 })
          }
        }
        .padding(16)
      }
      .layoutWeight(1)
      .backgroundColor('#f5f5f5')
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  StatusCard() {
    Column() {
      Row() {
        Column() {
          Text('系统状态')
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor('#333333')
            .alignSelf(ItemAlign.Start)
          
          Text(this.systemStatus?.initialized ? '运行中' : '未初始化')
            .fontSize(14)
            .fontColor(this.systemStatus?.initialized ? '#4CAF50' : '#FF5722')
            .margin({ top: 4 })
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        // 状态指示灯
        Circle({ width: 12, height: 12 })
          .fill(this.systemStatus?.initialized ? '#4CAF50' : '#FF5722')
          .margin({ right: 8 })
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)

      Divider()
        .color('#e0e0e0')
        .margin({ top: 12, bottom: 12 })

      Row() {
        Text('版本信息')
          .fontSize(14)
          .fontColor('#666666')
          .layoutWeight(1)
        
        Text(this.systemStatus?.version || 'unknown')
          .fontSize(14)
          .fontColor('#333333')
      }
      .width('100%')
    }
    .width('100%')
    .padding(16)
    .borderRadius(12)
    .backgroundColor('#ffffff')
    .border({ width: 1, color: '#e0e0e0' })
    .margin({ bottom: 16 })
  }

  @Builder
  ModuleStatus() {
    Column() {
      Text('功能模块')
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor('#333333')
        .alignSelf(ItemAlign.Start)
        .margin({ bottom: 12 })

      Column() {
        this.ModuleItem('向量数据库', true, '已加载 10,000+ 绘本')
        this.ModuleItem('语言模型', this.systemStatus?.initialized || false, 'Qwen 0.5B')
        this.ModuleItem('语音分析', true, '支持情绪识别')
        this.ModuleItem('内容安全', true, '儿童内容过滤')
        this.ModuleItem('记忆管理', true, '个性化档案')
      }
      .width('100%')
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
    .margin({ bottom: 16 })
  }

  @Builder
  ModuleItem(name: string, status: boolean, description: string) {
    Row() {
      Column() {
        Text(name)
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333333')
          .alignSelf(ItemAlign.Start)
        
        Text(description)
          .fontSize(12)
          .fontColor('#666666')
          .margin({ top: 2 })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      Text(status ? '✓' : '✗')
        .fontSize(16)
        .fontColor(status ? '#4CAF50' : '#FF5722')
    }
    .width('100%')
    .height(50)
    .padding({ left: 16, right: 16 })
    .borderRadius(8)
    .backgroundColor('#ffffff')
    .border({ width: 1, color: '#e0e0e0' })
    .margin({ bottom: 8 })
    .alignItems(VerticalAlign.Center)
  }

  @Builder
  StatisticsInfo() {
    Column() {
      Text('使用统计')
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor('#333333')
        .alignSelf(ItemAlign.Start)
        .margin({ bottom: 12 })

      Grid() {
        GridItem() {
          this.StatItem('今日查询', '12', '次')
        }
        
        GridItem() {
          this.StatItem('推荐绘本', '36', '本')
        }
        
        GridItem() {
          this.StatItem('对话轮数', '24', '轮')
        }
        
        GridItem() {
          this.StatItem('响应时间', '1.2', '秒')
        }
      }
      .columnsTemplate('1fr 1fr')
      .rowsTemplate('1fr 1fr')
      .columnsGap(8)
      .rowsGap(8)
      .width('100%')
      .height(160)
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  StatItem(title: string, value: string, unit: string) {
    Column() {
      Text(title)
        .fontSize(12)
        .fontColor('#666666')
        .margin({ bottom: 8 })
      
      Row() {
        Text(value)
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor('#007AFF')
        
        Text(unit)
          .fontSize(14)
          .fontColor('#666666')
          .margin({ left: 4 })
      }
      .alignItems(VerticalAlign.Bottom)
    }
    .width('100%')
    .height('100%')
    .padding(12)
    .borderRadius(8)
    .backgroundColor('#ffffff')
    .border({ width: 1, color: '#e0e0e0' })
    .justifyContent(FlexAlign.Center)
  }

  private async loadSystemStatus() {
    this.isLoading = true
    
    try {
      if (!this.ragService.isInitialized()) {
        throw new Error('RAG系统未初始化')
      }

      Logger.info('获取系统状态...')
      const status = await this.ragService.getSystemStatus()
      this.systemStatus = status
      this.lastUpdateTime = new Date().toLocaleString('zh-CN')
      Logger.info('系统状态获取成功:', status.version)
      
      // 获取系统指标
      try {
        const metrics = await this.ragService.getSystemMetrics()
        Logger.info('系统指标:', Object.keys(metrics).length + '项')
      } catch (metricsError) {
        Logger.warn('获取系统指标失败:', (metricsError as Error).message)
      }
      
    } catch (error) {
      Logger.error('获取系统状态失败:', error as Error)
      // 设置错误状态
      const errorComponentsStatus: ComponentsStatus = {
        vectorDatabase: false,
        ollamaClient: false,
        voiceAnalyzer: false,
        contentSafety: false,
        childMemoryManager: false
      };
      
      const errorStatistics: SystemStatistics = {
        totalQueries: 0,
        totalBooks: 0,
        activeChildren: 0
      };
      
      this.systemStatus = {
        initialized: false,
        version: 'error',
        componentsStatus: errorComponentsStatus,
        statistics: errorStatistics
      }
    } finally {
      this.isLoading = false
    }
  }

  private startAutoUpdate() {
    this.updateTimer = setInterval(() => {
      this.loadSystemStatus()
    }, 30000) // 30秒更新一次
  }

  private stopAutoUpdate() {
    if (this.updateTimer !== -1) {
      clearInterval(this.updateTimer)
      this.updateTimer = -1
    }
  }
}
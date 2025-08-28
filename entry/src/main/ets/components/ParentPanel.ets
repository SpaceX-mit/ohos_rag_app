/**
 * 家长管理面板
 * 提供儿童档案管理和教育目标设置功能
 */

import { RagService, ParentInput, RAGResponse, ChildProfile } from '../common/RagService'
import { Logger } from '../utils/Logger'

@Component
export struct ParentPanel {
  @State private childProfiles: ChildProfile[] = []
  @State private selectedChildId: string = ''
  @State private currentProfile: ChildProfile | null = null
  @State private educationalGoal: string = ''
  @State private requirement: string = ''
  @State private isLoading: boolean = false
  @State private showAddChild: boolean = false
  @State private newChildName: string = ''
  @State private newChildAge: number = 5
  private ragService: RagService = RagService.getInstance()

  aboutToAppear() {
    this.loadChildProfiles()
  }

  build() {
    Column() {
      // 标题栏
      Row() {
        Text('家长管理')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
        
        Blank()
        
        Button('添加儿童')
          .fontSize(14)
          .backgroundColor('#007AFF')
          .fontColor('#ffffff')
          .borderRadius(16)
          .padding({ left: 16, right: 16 })
          .onClick(() => {
            this.showAddChild = true
          })
      }
      .width('100%')
      .height(60)
      .padding({ left: 16, right: 16 })
      .backgroundColor('#ffffff')

      if (this.childProfiles.length === 0) {
        // 空状态
        Column() {
          Text('📚')
            .fontSize(48)
            .margin({ bottom: 16 })
          
          Text('还没有儿童档案')
            .fontSize(18)
            .fontColor('#666666')
            .margin({ bottom: 8 })
          
          Text('点击上方"添加儿童"按钮创建第一个档案')
            .fontSize(14)
            .fontColor('#999999')
        }
        .justifyContent(FlexAlign.Center)
        .layoutWeight(1)
        .width('100%')
      } else {
        Scroll() {
          Column() {
            // 儿童列表
            this.ChildrenList()
            
            // 儿童详情
            if (this.currentProfile) {
              this.ChildDetail()
            }
            
            // 教育目标设置
            if (this.currentProfile) {
              this.EducationGoalSetting()
            }
          }
          .padding(16)
        }
        .layoutWeight(1)
        .backgroundColor('#f5f5f5')
      }

      // 添加儿童弹窗
      if (this.showAddChild) {
        this.AddChildDialog()
      }
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  ChildrenList() {
    Column() {
      Text('儿童列表')
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor('#333333')
        .alignSelf(ItemAlign.Start)
        .margin({ bottom: 12 })

      ForEach(this.childProfiles, (profile: ChildProfile) => {
        Row() {
          Column() {
            Text(profile.name)
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor('#333333')
            
            Text(`${profile.age}岁 · ${this.getReadingLevelText(profile.readingLevel)}`)
              .fontSize(14)
              .fontColor('#666666')
              .margin({ top: 2 })
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)

          if (this.selectedChildId === profile.childId) {
            Text('✓')
              .fontSize(18)
              .fontColor('#007AFF')
          }
        }
        .width('100%')
        .height(60)
        .padding(16)
        .borderRadius(12)
        .backgroundColor(this.selectedChildId === profile.childId ? '#e3f2fd' : '#ffffff')
        .border({
          width: this.selectedChildId === profile.childId ? 2 : 1,
          color: this.selectedChildId === profile.childId ? '#007AFF' : '#e0e0e0'
        })
        .margin({ bottom: 8 })
        .onClick(() => {
          this.selectChild(profile)
        })
      })
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
    .margin({ bottom: 24 })
  }

  @Builder
  ChildDetail() {
    Column() {
      Text('儿童档案')
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor('#333333')
        .alignSelf(ItemAlign.Start)
        .margin({ bottom: 12 })

      Column() {
        Row() {
          Text('姓名:')
            .fontSize(14)
            .fontColor('#666666')
            .width(60)
          
          Text(this.currentProfile!.name)
            .fontSize(14)
            .fontColor('#333333')
            .layoutWeight(1)
        }
        .width('100%')
        .height(40)
        .alignItems(VerticalAlign.Center)

        Row() {
          Text('年龄:')
            .fontSize(14)
            .fontColor('#666666')
            .width(60)
          
          Text(`${this.currentProfile!.age}岁`)
            .fontSize(14)
            .fontColor('#333333')
            .layoutWeight(1)
        }
        .width('100%')
        .height(40)
        .alignItems(VerticalAlign.Center)

        Row() {
          Text('阅读水平:')
            .fontSize(14)
            .fontColor('#666666')
            .width(60)
          
          Text(this.getReadingLevelText(this.currentProfile!.readingLevel))
            .fontSize(14)
            .fontColor('#333333')
            .layoutWeight(1)
        }
        .width('100%')
        .height(40)
        .alignItems(VerticalAlign.Center)
      }
      .padding(16)
      .borderRadius(12)
      .backgroundColor('#ffffff')
      .border({ width: 1, color: '#e0e0e0' })
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
    .margin({ bottom: 24 })
  }

  @Builder
  EducationGoalSetting() {
    Column() {
      Text('教育目标设置')
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor('#333333')
        .alignSelf(ItemAlign.Start)
        .margin({ bottom: 12 })

      Column() {
        Text('教育需求')
          .fontSize(14)
          .fontColor('#666666')
          .alignSelf(ItemAlign.Start)
          .margin({ bottom: 8 })

        TextArea({ placeholder: '请描述您对孩子的教育需求...' })
          .height(80)
          .borderRadius(8)
          .backgroundColor('#f8f9fa')
          .border({ width: 1, color: '#e0e0e0' })
          .onChange((value: string) => {
            this.requirement = value
          })
          .margin({ bottom: 16 })

        Text('教育目标')
          .fontSize(14)
          .fontColor('#666666')
          .alignSelf(ItemAlign.Start)
          .margin({ bottom: 8 })

        TextArea({ placeholder: '请设置具体的教育目标...' })
          .height(80)
          .borderRadius(8)
          .backgroundColor('#f8f9fa')
          .border({ width: 1, color: '#e0e0e0' })
          .onChange((value: string) => {
            this.educationalGoal = value
          })
          .margin({ bottom: 16 })

        Button('保存设置')
          .width('100%')
          .height(44)
          .backgroundColor('#007AFF')
          .fontColor('#ffffff')
          .borderRadius(8)
          .enabled(!this.isLoading && this.requirement.trim().length > 0)
          .onClick(() => {
            this.saveEducationGoal()
          })
      }
      .padding(16)
      .borderRadius(12)
      .backgroundColor('#ffffff')
      .border({ width: 1, color: '#e0e0e0' })
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  AddChildDialog() {
    Column() {
      Blank()
      
      Column() {
        Text('添加儿童档案')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333333')
          .margin({ bottom: 24 })

        Column() {
          Text('姓名')
            .fontSize(14)
            .fontColor('#666666')
            .alignSelf(ItemAlign.Start)
            .margin({ bottom: 8 })

          TextInput({ placeholder: '请输入儿童姓名' })
            .height(44)
            .borderRadius(8)
            .backgroundColor('#f8f9fa')
            .border({ width: 1, color: '#e0e0e0' })
            .onChange((value: string) => {
              this.newChildName = value
            })
            .margin({ bottom: 16 })

          Text('年龄')
            .fontSize(14)
            .fontColor('#666666')
            .alignSelf(ItemAlign.Start)
            .margin({ bottom: 8 })

          Counter() {
            Text(this.newChildAge.toString())
              .fontSize(16)
              .fontColor('#333333')
          }
          .height(44)
          .borderRadius(8)
          .backgroundColor('#f8f9fa')
          .border({ width: 1, color: '#e0e0e0' })
          .onInc(() => {
            if (this.newChildAge < 12) {
              this.newChildAge++
            }
          })
          .onDec(() => {
            if (this.newChildAge > 2) {
              this.newChildAge--
            }
          })
          .margin({ bottom: 24 })
        }

        Row() {
          Button('取消')
            .layoutWeight(1)
            .height(44)
            .backgroundColor('#f0f0f0')
            .fontColor('#666666')
            .borderRadius(8)
            .onClick(() => {
              this.showAddChild = false
              this.newChildName = ''
              this.newChildAge = 5
            })

          Button('确定')
            .layoutWeight(1)
            .height(44)
            .backgroundColor('#007AFF')
            .fontColor('#ffffff')
            .borderRadius(8)
            .margin({ left: 12 })
            .enabled(this.newChildName.trim().length > 0)
            .onClick(() => {
              this.addChild()
            })
        }
        .width('100%')
      }
      .width('80%')
      .padding(24)
      .borderRadius(16)
      .backgroundColor('#ffffff')
      .shadow({
        radius: 20,
        color: '#00000020',
        offsetX: 0,
        offsetY: 10
      })
      
      Blank()
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#00000040')
    .onClick(() => {
      this.showAddChild = false
    })
  }

  private async loadChildProfiles() {
    try {
      // 模拟加载儿童档案数据
      // 实际应用中应该从本地存储或服务器获取
      const defaultProfile = await this.ragService.getChildProfile('default_child')
      if (defaultProfile) {
        this.childProfiles = [defaultProfile]
        this.selectChild(defaultProfile)
      }
    } catch (error) {
      console.error('加载儿童档案失败:', error)
    }
  }

  private selectChild(profile: ChildProfile) {
    this.selectedChildId = profile.childId
    this.currentProfile = profile
  }

  private async addChild() {
    if (!this.newChildName.trim()) {
      return
    }

    const newProfile: ChildProfile = {
      childId: `child_${Date.now()}`,
      name: this.newChildName.trim(),
      age: this.newChildAge,
      readingLevel: this.getReadingLevelByAge(this.newChildAge),
      interests: [],
      learningProgress: {} as Record<string, number>
    }

    this.childProfiles.push(newProfile)
    this.selectChild(newProfile)
    
    // 重置表单
    this.showAddChild = false
    this.newChildName = ''
    this.newChildAge = 5

    // 保存到本地存储（实际应用中）
    console.log('新增儿童档案:', newProfile)
  }

  private async saveEducationGoal() {
    if (!this.currentProfile || !this.requirement.trim()) {
      return
    }

    this.isLoading = true

    try {
      // 检查RAG系统是否已初始化
      if (!this.ragService.isInitialized()) {
        throw new Error('RAG系统未初始化，请重新启动应用')
      }

      const input: ParentInput = {
        parentId: 'default_parent',
        childId: this.currentProfile.childId,
        requirement: this.requirement,
        educationalGoal: this.educationalGoal
      }

      Logger.info('提交家长查询:', `需求: ${this.requirement}, 目标: ${this.educationalGoal}`)
      const response = await this.ragService.processParentQuery(input)
      
      if (response.success) {
        // 显示成功提示
        Logger.info('教育目标设置成功')
        
        // 清空表单
        this.requirement = ''
        this.educationalGoal = ''
        
        // 如果有推荐内容，记录日志
        if (response.recommendedBooks && response.recommendedBooks.length > 0) {
          Logger.info('收到家长推荐绘本:', response.recommendedBooks.length + '本')
        }
      } else {
        Logger.error('家长查询处理失败:', new Error(response.errorMessage || '处理失败'))
        throw new Error(response.errorMessage || '设置失败')
      }
    } catch (error) {
      Logger.error('保存教育目标失败:', error as Error)
      const errorMessage = (error as Error).message
      
      // 根据错误类型提供不同的提示
      if (errorMessage.includes('未初始化')) {
        Logger.error('RAG系统未初始化，请重新启动应用')
      } else if (errorMessage.includes('NAPI')) {
        Logger.error('AI服务连接失败，请检查系统状态')
      } else {
        Logger.error('保存失败: ' + errorMessage)
      }
    } finally {
      this.isLoading = false
    }
  }

  private getReadingLevelText(level: string): string {
    switch (level) {
      case 'beginner':
        return '入门级'
      case 'intermediate':
        return '中级'
      case 'advanced':
        return '高级'
      default:
        return '未知'
    }
  }

  private getReadingLevelByAge(age: number): string {
    if (age <= 4) {
      return 'beginner'
    } else if (age <= 7) {
      return 'intermediate'
    } else {
      return 'advanced'
    }
  }
}
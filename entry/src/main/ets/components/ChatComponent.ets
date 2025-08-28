/**
 * 聊天组件 - 适配Worker模式
 * 支持文本输入和显示对话历史
 */

import { RagService, ChildInput, RAGResponse } from '../common/RagService'
import { Logger } from '../utils/Logger'
import worker from '@ohos.worker';
import { ChatMessage, InitWorkerMessage, InitWorkerResponse, WorkerMessageEvent, WorkerErrorEvent } from '../common/Types'

@Component
export struct ChatComponent {
  @State private messages: ChatMessage[] = [];
  @State private inputText: string = '';
  @State private isLoading: boolean = false;
  @State private childId: string = 'default_child';
  @State private systemInitialized: boolean = false;
  @State private initializationError: string = '';
  @State private showInitialization: boolean = false;

  private ragService: RagService = RagService.getInstance();
  private scroller: Scroller = new Scroller();
  private initializationWorker: worker.ThreadWorker | null = null;

  aboutToAppear(): void {
    // 检查RAG服务是否可用
    if (!this.ragService.isNAPIAvailable()) {
      this.initializationError = 'AI服务不可用，请检查系统配置';
      this.showInitialization = true;
      return;
    }

    // 添加欢迎消息
    this.messages.push({
      id: Date.now().toString(),
      type: 'assistant',
      content: '你好！我是你的AI绘本助手，正在初始化系统...',
      timestamp: new Date()
    });

    // 初始化RAG系统
    this.initializeRAGSystem();
  }

  build(): void {
    Column() {
      // 标题栏
      Row() {
        Text('AI绘本助手')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')

        Blank()

        if (this.systemInitialized) {
          Button('清空对话')
            .fontSize(14)
            .backgroundColor('#f0f0f0')
            .fontColor('#666666')
            .onClick(() => {
              this.clearChat();
            })
        } else {
          Button('重新初始化')
            .fontSize(14)
            .backgroundColor('#f0f0f0')
            .fontColor('#666666')
            .onClick(() => {
              this.initializeRAGSystem();
            })
        }
      }
      .width('100%')
      .height(60)
      .padding({ left: 16, right: 16 })
      .backgroundColor('#ffffff')

      // 初始化状态提示
      if (this.showInitialization) {
        Row() {
          if (this.initializationError) {
            Text(this.initializationError)
              .fontSize(14)
              .fontColor('#ff3b30')
          } else {
            Text('系统初始化中，请稍候...')
              .fontSize(14)
              .fontColor('#007AFF')

            LoadingProgress()
              .width(16)
              .height(16)
              .margin({ left: 8 })
          }
        }
        .width('100%')
        .padding(12)
        .backgroundColor('#f9f9f9')
      }

      // 消息列表
      List({ scroller: this.scroller }) {
        ForEach(this.messages, (message: ChatMessage) => {
          ListItem() {
            this.MessageItem(message)
          }
        })
      }
      .layoutWeight(1)
      .backgroundColor('#f5f5f5')
      .padding({ left: 16, right: 16, top: 8, bottom: 8 })
      .scrollBar(BarState.Off)

      // 输入区域
      Row() {
        TextInput({ placeholder: '请输入你的问题...' })
          .layoutWeight(1)
          .height(40)
          .borderRadius(20)
          .backgroundColor('#ffffff')
          .padding({ left: 16, right: 16 })
          .onChange((value: string) => {
            this.inputText = value;
          })
          .onSubmit(() => {
            if (this.systemInitialized) {
              this.sendMessage();
            }
          })
          .enabled(this.systemInitialized && !this.isLoading)

        Button() {
          if (this.isLoading) {
            LoadingProgress()
              .width(20)
              .height(20)
              .color('#ffffff')
          } else {
            Text('发送')
              .fontSize(14)
              .fontColor('#ffffff')
          }
        }
        .width(60)
        .height(40)
        .borderRadius(20)
        .backgroundColor(this.systemInitialized && this.inputText.trim() ? '#007AFF' : '#cccccc')
        .margin({ left: 8 })
        .enabled(this.systemInitialized && !this.isLoading && this.inputText.trim().length > 0)
        .onClick(() => {
          this.sendMessage();
        })
      }
      .width('100%')
      .padding(16)
      .backgroundColor('#ffffff')
      .opacity(this.systemInitialized ? 1 : 0.5)
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  MessageItem(message: ChatMessage): void {
    Row() {
      if (message.type === 'user') {
        Blank()
      }

      Column() {
        Text(message.content)
          .fontSize(16)
          .fontColor(message.type === 'user' ? '#ffffff' : '#333333')
          .padding(12)
          .borderRadius(12)
          .backgroundColor(message.type === 'user' ? '#007AFF' : '#ffffff')
          .shadow({
            radius: 2,
            color: '#00000010',
            offsetX: 0,
            offsetY: 1
          })

        if (message.books && message.books.length > 0) {
          this.BookRecommendations(message.books)
        }

        Text(this.formatTime(message.timestamp))
          .fontSize(12)
          .fontColor('#999999')
          .margin({ top: 4 })
      }
      .alignItems(message.type === 'user' ? HorizontalAlign.End : HorizontalAlign.Start)
      .width('75%')

      if (message.type === 'assistant') {
        Blank()
      }
    }
    .width('100%')
    .margin({ bottom: 12 })
  }

  @Builder
  BookRecommendations(books: string[]): void {
    Column() {
      Text('📚 推荐绘本')
        .fontSize(14)
        .fontWeight(FontWeight.Medium)
        .fontColor('#007AFF')
        .margin({ top: 8, bottom: 4 })

      ForEach(books.slice(0, 3), (book: string, index: number) => {
        Row() {
          Text(`${index + 1}. ${book}`)
            .fontSize(14)
            .fontColor('#333333')
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .maxLines(1)
            .layoutWeight(1)
        }
        .width('100%')
        .height(32)
        .padding({ left: 8, right: 8 })
        .margin({ bottom: 2 })
        .borderRadius(6)
        .backgroundColor('#f8f9fa')
        .onClick(() => {
          // 点击绘本可以进行进一步操作
          console.log('点击绘本:', book);
        })
      })
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }

  /**
   * 初始化RAG系统
   */
  private initializeRAGSystem(): void {
    this.showInitialization = true;
    this.initializationError = '';

    try {
      // 使用Worker进行初始化，避免阻塞UI
      this.initializationWorker = new worker.ThreadWorker('../workers/RagWorker');

      this.initializationWorker.onmessage = (e: WorkerMessageEvent<InitWorkerResponse>): void => {
        const response = e.data;
        if (response.success) {
          this.systemInitialized = true;
          this.showInitialization = false;

          // 更新欢迎消息
          this.messages[0] = {
            id: Date.now().toString(),
            type: 'assistant',
            content: '你好！我是你的AI绘本助手，有什么想了解的绘本吗？',
            timestamp: new Date()
          };

          Logger.info('RAG系统初始化成功');
        } else {
          this.initializationError = response.error || '初始化失败';
          Logger.error('RAG系统初始化失败:', new Error(this.initializationError));
        }

        // 清理Worker
        if (this.initializationWorker) {
          this.initializationWorker.terminate();
          this.initializationWorker = null;
        }
      };

      this.initializationWorker.onerror = (error: WorkerErrorEvent): void => {
        this.initializationError = '初始化进程错误';
        Logger.error('初始化Worker错误:', new Error(error.message));
        if (this.initializationWorker) {
          this.initializationWorker.terminate();
          this.initializationWorker = null;
        }
      };

      // 发送初始化请求
      const message: InitWorkerMessage = { type: 'initialize' };
      this.initializationWorker.postMessage(message);

    } catch (error) {
      const err = error as Error;
      this.initializationError = '初始化进程启动失败';
      Logger.error('启动初始化Worker失败:', err);
    }
  }

  private async sendMessage(): Promise<void> {
    const text = this.inputText.trim();
    if (!text || this.isLoading || !this.systemInitialized) {
      return;
    }

    // 添加用户消息
    const userMessage: ChatMessage = {
      id: Date.now().toString(),
      type: 'user',
      content: text,
      timestamp: new Date()
    };
    this.messages.push(userMessage);
    this.inputText = '';
    this.isLoading = true;

    // 滚动到底部
    setTimeout(() => {
      this.scroller.scrollToIndex(this.messages.length - 1);
    }, 100);

    try {
      // 调用RAG服务
      const input: ChildInput = {
        childId: this.childId,
        text: text,
        timestamp: new Date().toISOString()
      };

      Logger.info('发送儿童查询:', text);
      const response: RAGResponse = await this.ragService.processChildQuery(input);

      // 添加AI回复
      const assistantMessage: ChatMessage = {
        id: (Date.now() + 1).toString(),
        type: 'assistant',
        content: response.generatedContent || '抱歉，我现在无法处理你的问题，请稍后再试。',
        books: response.recommendedBooks,
        timestamp: new Date()
      };
      this.messages.push(assistantMessage);

      // 如果有推荐的绘本，记录日志
      if (response.recommendedBooks && response.recommendedBooks.length > 0) {
        Logger.info('收到绘本推荐:', response.recommendedBooks.length + '本');
      }

      // 更新儿童记忆
      try {
        await this.ragService.updateChildMemory(this.childId, 'conversation', text);
      } catch (memoryError) {
        Logger.warn('更新儿童记忆失败:', (memoryError as Error).message);
      }

    } catch (error) {
      Logger.error('发送消息失败:', error as Error);
      const errorMessage = (error as Error).message;

      // 根据错误类型提供不同的提示
      let userMessage = '抱歉，发生了一些问题。';
      if (errorMessage.includes('未初始化')) {
        userMessage = '系统未初始化，请尝试重新初始化。';
        this.systemInitialized = false;
        this.showInitialization = true;
      } else if (errorMessage.includes('NAPI')) {
        userMessage = 'AI服务连接失败，请检查系统状态。';
      } else if (errorMessage.includes('安全')) {
        userMessage = '输入内容不适合，请重新输入适合的内容。';
      } else if (errorMessage.includes('网络')) {
        userMessage = '网络连接异常，请检查网络后重试。';
      }

      const errorMsg: ChatMessage = {
        id: (Date.now() + 1).toString(),
        type: 'assistant',
        content: userMessage,
        timestamp: new Date()
      };
      this.messages.push(errorMsg);
    } finally {
      this.isLoading = false;

      // 滚动到底部
      setTimeout(() => {
        this.scroller.scrollToIndex(this.messages.length - 1);
      }, 100);
    }
  }

  private clearChat(): void {
    this.messages = [{
      id: Date.now().toString(),
      type: 'assistant',
      content: '你好！我是你的AI绘本助手，有什么想了解的绘本吗？',
      timestamp: new Date()
    }];
  }

  private formatTime(date: Date): string {
    const now = new Date();
    const diff = now.getTime() - date.getTime();

    if (diff < 60000) { // 1分钟内
      return '刚刚';
    } else if (diff < 3600000) { // 1小时内
      return `${Math.floor(diff / 60000)}分钟前`;
    } else if (diff < 86400000) { // 1天内
      return `${Math.floor(diff / 3600000)}小时前`;
    } else {
      return date.toLocaleString('zh-CN', {
        month: 'short',
        day: 'numeric',
        hour: '2-digit',
        minute: '2-digit'
      });
    }
  }

  aboutToDisappear(): void {
    // 清理资源
    if (this.initializationWorker) {
      this.initializationWorker.terminate();
      this.initializationWorker = null;
    }
    this.ragService.destroy();
  }
}
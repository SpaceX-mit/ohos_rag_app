/**
 * RAG服务封装类 - Worker模式
 * 通过Worker线程调用ai_rag NAPI模块，避免阻塞主线程
 */

import { Constants, RAGConfigType } from './Constants'
import { Logger } from '../utils/Logger'
import worker from '@ohos.worker';
import {
  ChildInput, ParentInput, RAGResponse, ChildProfile, SystemStatus, RAGConfig,
  ChildMemoryUpdate, BookRecommendationRequest, BookRecommendationResponse,
  ContentSafetyRequest, ContentSafetyResponse, VoiceAnalysisRequest, VoiceAnalysisResponse,
  LearningAnalytics, WorkerRequest, WorkerResponse, PendingRequest, LearningAnalyticsRequest,
  ComponentsStatus, SystemStatistics, WorkerMessageEvent, WorkerErrorEvent
} from './Types'

// 重新导出类型以供其他模块使用
export {
  ChildInput, ParentInput, RAGResponse, ChildProfile, SystemStatus, RAGConfig,
  ChildMemoryUpdate, BookRecommendationRequest, BookRecommendationResponse,
  ContentSafetyRequest, ContentSafetyResponse, VoiceAnalysisRequest, VoiceAnalysisResponse,
  LearningAnalytics, ComponentsStatus, SystemStatistics
}

export class RagService {
  private static instance: RagService;
  private initialized: boolean = false;
  private napiAvailable: boolean = false;
  private worker: worker.ThreadWorker | null = null;
  private pendingRequests: Map<string, PendingRequest> = new Map();

  private constructor() {
    try {
      // 初始化Worker
      this.worker = new worker.ThreadWorker('../workers/RagWorker');

      // 监听Worker响应
      this.worker.onmessage = (e: WorkerMessageEvent<WorkerResponse>): void => {
        const response = e.data;
        const request = this.pendingRequests.get(response.id);

        if (request) {
          if (response.success) {
            request.resolve(response.data);
          } else {
            request.reject(new Error(response.error || 'Unknown error'));
          }
          this.pendingRequests.delete(response.id);
        }
      };

      this.worker.onerror = (error: WorkerErrorEvent): void => {
        Logger.error('Worker通信错误:', new Error(error.message));
      };

      this.napiAvailable = true;
    } catch (error) {
      const err = error as Error;
      Logger.error('Worker初始化失败', err);
      this.napiAvailable = false;
    }
  }

  public static getInstance(): RagService {
    if (!RagService.instance) {
      RagService.instance = new RagService();
    }
    return RagService.instance;
  }

  /**
   * 生成唯一请求ID
   */
  private generateRequestId(): string {
    return Date.now().toString(36) + Math.random().toString(36).substring(2);
  }

  /**
   * 向Worker发送请求
   */
  private sendRequestToWorker<T>(type: string, payload: RAGConfig | ChildInput | ParentInput | ChildMemoryUpdate |
  BookRecommendationRequest | ChildProfile | ContentSafetyRequest |
  VoiceAnalysisRequest | LearningAnalyticsRequest | string | null | undefined): Promise<T> {
    return new Promise<T>((resolve: (value: T) => void, reject: (reason: Error) => void): void => {
      if (!this.worker) {
        reject(new Error('Worker未初始化'));
        return;
      }

      const requestId: string = this.generateRequestId();
      this.pendingRequests.set(requestId, { 
        resolve: resolve as (value: boolean | RAGResponse | SystemStatus | ContentSafetyResponse |
          VoiceAnalysisResponse | LearningAnalytics | BookRecommendationResponse |
          ChildProfile | string | Record<string, number> | undefined) => void, 
        reject 
      });

      const request: WorkerRequest = {
        id: requestId,
        type: type,
        payload: payload
      };

      this.worker.postMessage(request);
    });
  }

  /**
   * 构建最终配置
   */
  private buildFinalConfig(baseConfig: RAGConfigType, config?: RAGConfig): RAGConfig {
    const finalConfig: RAGConfig = {
      ollamaEndpoint: baseConfig.ollamaEndpoint,
      embeddingModel: baseConfig.embeddingModel,
      generationModel: baseConfig.generationModel,
      bookCollectionPath: baseConfig.bookCollectionPath,
      vectorDim: baseConfig.vectorDim,
      maxBooks: baseConfig.maxBooks,
      enableVoiceAnalysis: baseConfig.enableVoiceAnalysis,
      enableContentSafety: baseConfig.enableContentSafety,
      safetyThreshold: 0.8,
      memoryRetentionDays: 30
    };

    if (config) {
      if (config.ollamaEndpoint !== undefined) finalConfig.ollamaEndpoint = config.ollamaEndpoint;
      if (config.embeddingModel !== undefined) finalConfig.embeddingModel = config.embeddingModel;
      if (config.generationModel !== undefined) finalConfig.generationModel = config.generationModel;
      if (config.bookCollectionPath !== undefined) finalConfig.bookCollectionPath = config.bookCollectionPath;
      if (config.vectorDim !== undefined) finalConfig.vectorDim = config.vectorDim;
      if (config.maxBooks !== undefined) finalConfig.maxBooks = config.maxBooks;
      if (config.enableVoiceAnalysis !== undefined) finalConfig.enableVoiceAnalysis = config.enableVoiceAnalysis;
      if (config.enableContentSafety !== undefined) finalConfig.enableContentSafety = config.enableContentSafety;
      if (config.safetyThreshold !== undefined) finalConfig.safetyThreshold = config.safetyThreshold;
      if (config.memoryRetentionDays !== undefined) finalConfig.memoryRetentionDays = config.memoryRetentionDays;
    }

    return finalConfig;
  }

  /**
   * 初始化RAG系统
   */
  public async initialize(config?: RAGConfig): Promise<boolean> {
    try {
      Logger.info('开始初始化RAG系统...');

      // 使用运行时配置获取正确的 filesDir
      const baseConfig: RAGConfigType = Constants.getRuntimeRAGConfig();
      Logger.info('获取到运行时配置，filesDir:', baseConfig.filesDir || '未设置');

      const finalConfig: RAGConfig = this.buildFinalConfig(baseConfig, config);

      Logger.info('调用NAPI初始化，配置:', JSON.stringify(finalConfig));
      const result: boolean = await this.sendRequestToWorker<boolean>('initialize', finalConfig);

      if (!result) {
        throw new Error('NAPI初始化返回失败状态');
      }

      this.initialized = true;
      Logger.info('RAG系统初始化成功');

      const status: SystemStatus = await this.sendRequestToWorker<SystemStatus>('getSystemStatus', undefined);
      if (!status.initialized) {
        throw new Error('系统状态验证失败');
      }

      Logger.info('系统状态验证通过，版本:', status.version);
      return true;

    } catch (error) {
      const err = error as Error;
      Logger.error('RAG初始化失败:', err);
      this.initialized = false;
      throw new Error(err.message || 'RAG初始化失败');
    }
  }

  /**
   * 处理儿童查询
   */
  public async processChildQuery(input: ChildInput): Promise<RAGResponse> {
    this.ensureInitialized();

    try {
      Logger.info('处理儿童查询:', input.text);

      if (input.text.trim()) {
        const safetyRequest: ContentSafetyRequest = {
          content: input.text,
          childId: input.childId,
          context: 'child_query'
        };

        const safetyCheck: ContentSafetyResponse = await this.sendRequestToWorker<ContentSafetyResponse>('checkContentSafety', safetyRequest);

        if (!safetyCheck.isSafe) {
          Logger.warn('内容安全检查未通过:', safetyCheck.riskFactors.join(', '));
          const unsafeResponse: RAGResponse = {
            success: false,
            errorMessage: '输入内容不适合儿童，请重新输入',
            recommendedBooks: [],
            generatedContent: '请输入适合的内容，我会为你推荐有趣的绘本！',
            suggestedAction: '修改输入内容',
            metadata: {
              'safety_check': 'failed',
              'risk_factors': safetyCheck.riskFactors.join(',')
            }
          };
          return unsafeResponse;
        }
      }

      const response: RAGResponse = await this.sendRequestToWorker<RAGResponse>('processChildQuery', input);

      if (!response.success) {
        throw new Error(response.errorMessage || '查询处理失败');
      }

      await this.updateChildMemory(input.childId, 'query', input.text);

      Logger.info('儿童查询处理成功');
      return response;

    } catch (error) {
      const err = error as Error;
      Logger.error('处理儿童查询失败:', err);
      throw new Error(`查询处理失败: ${err.message}`);
    }
  }

  /**
   * 处理家长查询
   */
  public async processParentQuery(input: ParentInput): Promise<RAGResponse> {
    this.ensureInitialized();

    try {
      Logger.info('处理家长查询，儿童ID:', input.childId);

      const response: RAGResponse = await this.sendRequestToWorker<RAGResponse>('processParentQuery', input);

      if (!response.success) {
        throw new Error(response.errorMessage || '家长查询处理失败');
      }

      await this.updateChildMemory(input.childId, 'parent_query',
        `需求: ${input.requirement}, 目标: ${input.educationalGoal}`);

      Logger.info('家长查询处理成功');
      return response;

    } catch (error) {
      const err = error as Error;
      Logger.error('处理家长查询失败:', err);
      throw new Error(`家长查询处理失败: ${err.message}`);
    }
  }

  /**
   * 更新儿童记忆档案
   */
  public async updateChildMemory(
    childId: string,
    type: string,
    content: string,
    importance: number = 1,
    tags: string[] = []
  ): Promise<boolean> {
    this.ensureInitialized();

    try {
      const update: ChildMemoryUpdate = {
        childId: childId,
        type: type,
        content: content,
        timestamp: new Date().toISOString(),
        importance: importance,
        tags: tags,
        extra: {}
      };

      Logger.info('更新儿童记忆:', `${childId}-${type}`);
      await this.sendRequestToWorker<boolean>('updateChildMemory', update);
      return true;

    } catch (error) {
      const err = error as Error;
      Logger.error('更新儿童记忆失败:', err);
      throw new Error(`记忆更新失败: ${err.message}`);
    }
  }

  /**
   * 获取绘本推荐
   */
  public async getBookRecommendations(
    childId: string,
    query: string,
    maxResults: number = 10
  ): Promise<BookRecommendationResponse> {
    this.ensureInitialized();

    try {
      const profile: ChildProfile = await this.sendRequestToWorker<ChildProfile>('getChildProfile', childId);

      const request: BookRecommendationRequest = {
        childId: childId,
        query: query,
        maxResults: maxResults,
        ageRange: {
          min: Math.max(1, profile.age - 1),
          max: profile.age + 2
        },
        difficulty: profile.readingLevel,
        themes: profile.interests
      };

      Logger.info('获取绘本推荐，查询:', query);
      const response: BookRecommendationResponse = await this.sendRequestToWorker<BookRecommendationResponse>('getBookRecommendations', request);

      Logger.info(`获取到${response.books.length}本推荐绘本`);
      return response;

    } catch (error) {
      const err = error as Error;
      Logger.error('获取绘本推荐失败:', err);
      throw new Error(`绘本推荐失败: ${err.message}`);
    }
  }

  /**
   * 获取儿童档案
   */
  public async getChildProfile(childId: string): Promise<ChildProfile> {
    this.ensureInitialized();

    try {
      Logger.info('获取儿童档案:', childId);
      const profile: ChildProfile = await this.sendRequestToWorker<ChildProfile>('getChildProfile', childId);

      if (!profile) {
        throw new Error('儿童档案不存在');
      }

      return profile;

    } catch (error) {
      const err = error as Error;
      Logger.error('获取儿童档案失败:', err);
      throw new Error(`档案获取失败: ${err.message}`);
    }
  }

  /**
   * 更新儿童档案
   */
  public async updateChildProfile(profile: ChildProfile): Promise<boolean> {
    this.ensureInitialized();

    try {
      Logger.info('更新儿童档案:', profile.childId);
      await this.sendRequestToWorker<boolean>('updateChildProfile', profile);
      return true;

    } catch (error) {
      const err = error as Error;
      Logger.error('更新儿童档案失败:', err);
      throw new Error(`档案更新失败: ${err.message}`);
    }
  }

  /**
   * 获取系统状态
   */
  public async getSystemStatus(): Promise<SystemStatus> {
    try {
      Logger.info('获取系统状态');
      const status: SystemStatus = await this.sendRequestToWorker<SystemStatus>('getSystemStatus', undefined);
      return status;

    } catch (error) {
      const err = error as Error;
      Logger.error('获取系统状态失败:', err);
      throw new Error(`状态获取失败: ${err.message}`);
    }
  }

  /**
   * 检查内容安全
   */
  public async checkContentSafety(request: ContentSafetyRequest): Promise<ContentSafetyResponse> {
    this.ensureInitialized();

    try {
      const response: ContentSafetyResponse = await this.sendRequestToWorker<ContentSafetyResponse>('checkContentSafety', request);
      return response;

    } catch (error) {
      const err = error as Error;
      Logger.error('内容安全检查失败:', err);
      throw new Error(`安全检查失败: ${err.message}`);
    }
  }

  /**
   * 语音分析
   */
  public async analyzeVoice(request: VoiceAnalysisRequest): Promise<VoiceAnalysisResponse> {
    this.ensureInitialized();

    try {
      Logger.info('开始语音分析，儿童ID:', request.childId);
      const response: VoiceAnalysisResponse = await this.sendRequestToWorker<VoiceAnalysisResponse>('analyzeVoice', request);

      await this.updateChildMemory(request.childId, 'voice_analysis',
        `转录: ${response.transcript}, 情感: ${response.emotion}`, 1, ['voice', 'emotion']);

      return response;

    } catch (error) {
      const err = error as Error;
      Logger.error('语音分析失败:', err);
      throw new Error(`语音分析失败: ${err.message}`);
    }
  }

  /**
   * 获取学习分析
   */
  public async getLearningAnalytics(childId: string, period: string = '30d'): Promise<LearningAnalytics> {
    this.ensureInitialized();

    try {
      Logger.info('获取学习分析:', `${childId}-${period}`);
      const analyticsRequest: LearningAnalyticsRequest = { childId, period };
      const analytics: LearningAnalytics = await this.sendRequestToWorker<LearningAnalytics>('getLearningAnalytics', analyticsRequest);
      return analytics;

    } catch (error) {
      const err = error as Error;
      Logger.error('获取学习分析失败:', err);
      throw new Error(`学习分析失败: ${err.message}`);
    }
  }

  /**
   * 删除儿童数据
   */
  public async deleteChildData(childId: string): Promise<boolean> {
    this.ensureInitialized();

    try {
      Logger.info('删除儿童数据:', childId);
      await this.sendRequestToWorker<boolean>('deleteChildData', childId);
      return true;

    } catch (error) {
      const err = error as Error;
      Logger.error('删除儿童数据失败:', err);
      throw new Error(`数据删除失败: ${err.message}`);
    }
  }

  /**
   * 导出儿童数据
   */
  public async exportChildData(childId: string): Promise<string> {
    this.ensureInitialized();

    try {
      Logger.info('导出儿童数据:', childId);
      const data: string = await this.sendRequestToWorker<string>('exportChildData', childId);
      return data;

    } catch (error) {
      const err = error as Error;
      Logger.error('导出儿童数据失败:', err);
      throw new Error(`数据导出失败: ${err.message}`);
    }
  }

  /**
   * 获取系统指标
   */
  public async getSystemMetrics(): Promise<Record<string, number>> {
    this.ensureInitialized();

    try {
      const metrics: Record<string, number> = await this.sendRequestToWorker<Record<string, number>>('getSystemMetrics', undefined);
      return metrics;

    } catch (error) {
      const err = error as Error;
      Logger.error('获取系统指标失败:', err);
      throw new Error(`指标获取失败: ${err.message}`);
    }
  }

  /**
   * 确保系统已初始化
   */
  private ensureInitialized(): void {
    if (!this.napiAvailable) {
      throw new Error('NAPI模块不可用，请检查ai_rag模块是否正确部署');
    }
    if (!this.initialized) {
      throw new Error('RAG系统未初始化，请先调用initialize()');
    }
  }

  /**
   * 检查NAPI模块是否可用
   */
  public isNAPIAvailable(): boolean {
    return this.napiAvailable;
  }

  /**
   * 获取初始化状态
   */
  public isInitialized(): boolean {
    return this.initialized;
  }

  /**
   * 重置系统状态
   */
  public reset(): void {
    this.initialized = false;
    Logger.info('RAG系统状态已重置');
  }

  /**
   * 清理资源
   */
  public destroy(): void {
    if (this.worker) {
      this.worker.terminate();
      this.worker = null;
    }
    this.pendingRequests.clear();
  }
}
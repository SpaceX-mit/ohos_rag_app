/**
 * RAG Worker - 处理所有NAPI调用
 */

import worker from '@ohos.worker';
import { Logger } from '../utils/Logger';
import {
  RAGConfig, ChildInput, ParentInput, ChildMemoryUpdate, BookRecommendationRequest,
  ChildProfile, ContentSafetyRequest, VoiceAnalysisRequest, LearningAnalyticsRequest,
  WorkerRequest, WorkerResponse, RAGResponse, BookRecommendationResponse, SystemStatus,
  ContentSafetyResponse, VoiceAnalysisResponse, LearningAnalytics, WorkerMessageEvent, WorkerErrorEvent
} from '../common/Types';

// 定义NAPI模块接口
interface AIRagNAPI {
  initialize: (config: RAGConfig) => Promise<boolean>;
  processChildQuery: (input: ChildInput) => Promise<RAGResponse>;
  processParentQuery: (input: ParentInput) => Promise<RAGResponse>;
  updateChildMemory: (update: ChildMemoryUpdate) => Promise<boolean>;
  getBookRecommendations: (request: BookRecommendationRequest) => Promise<BookRecommendationResponse>;
  getChildProfile: (childId: string) => Promise<ChildProfile>;
  updateChildProfile: (profile: ChildProfile) => Promise<boolean>;
  getSystemStatus: () => Promise<SystemStatus>;
  checkContentSafety: (request: ContentSafetyRequest) => Promise<ContentSafetyResponse>;
  analyzeVoice: (request: VoiceAnalysisRequest) => Promise<VoiceAnalysisResponse>;
  getLearningAnalytics: (childId: string, period: string) => Promise<LearningAnalytics>;
  deleteChildData: (childId: string) => Promise<boolean>;
  exportChildData: (childId: string) => Promise<string>;
  getSystemMetrics: () => Promise<Record<string, number>>;
}

// 加载NAPI模块
declare function requireNapi(moduleName: string): object;
const aiRag = requireNapi('ai_rag') as AIRagNAPI;

const workerPort = worker.workerPort;

// 处理来自主线程的消息
workerPort.onmessage = async (e: WorkerMessageEvent<WorkerRequest>): Promise<void> => {
  const request = e.data;

  try {
    let result: boolean | RAGResponse | SystemStatus | ContentSafetyResponse |
      VoiceAnalysisResponse | LearningAnalytics | BookRecommendationResponse |
      ChildProfile | string | Record<string, number> | undefined;

    switch (request.type) {
      case 'initialize':
        result = await aiRag.initialize(request.payload as RAGConfig);
        break;
      case 'processChildQuery':
        result = await aiRag.processChildQuery(request.payload as ChildInput);
        break;
      case 'processParentQuery':
        result = await aiRag.processParentQuery(request.payload as ParentInput);
        break;
      case 'updateChildMemory':
        result = await aiRag.updateChildMemory(request.payload as ChildMemoryUpdate);
        break;
      case 'getBookRecommendations':
        result = await aiRag.getBookRecommendations(request.payload as BookRecommendationRequest);
        break;
      case 'getChildProfile':
        result = await aiRag.getChildProfile(request.payload as string);
        break;
      case 'updateChildProfile':
        result = await aiRag.updateChildProfile(request.payload as ChildProfile);
        break;
      case 'getSystemStatus':
        result = await aiRag.getSystemStatus();
        break;
      case 'checkContentSafety':
        result = await aiRag.checkContentSafety(request.payload as ContentSafetyRequest);
        break;
      case 'analyzeVoice':
        result = await aiRag.analyzeVoice(request.payload as VoiceAnalysisRequest);
        break;
      case 'getLearningAnalytics':
        const analyticsRequest = request.payload as LearningAnalyticsRequest;
        result = await aiRag.getLearningAnalytics(analyticsRequest.childId, analyticsRequest.period);
        break;
      case 'deleteChildData':
        result = await aiRag.deleteChildData(request.payload as string);
        break;
      case 'exportChildData':
        result = await aiRag.exportChildData(request.payload as string);
        break;
      case 'getSystemMetrics':
        result = await aiRag.getSystemMetrics();
        break;
      default:
        throw new Error(`未知的请求类型: ${request.type}`);
    }

    // 发送成功响应
    const response: WorkerResponse = {
      id: request.id,
      type: request.type,
      success: true,
      data: result as (boolean | RAGResponse | SystemStatus | ContentSafetyResponse |
        VoiceAnalysisResponse | LearningAnalytics | BookRecommendationResponse |
        ChildProfile | string | Record<string, number>)
    };

    workerPort.postMessage(response);

  } catch (error) {
    const err = error as Error;

    // 发送错误响应
    const response: WorkerResponse = {
      id: request.id,
      type: request.type,
      success: false,
      error: err.message
    };

    workerPort.postMessage(response);
  }
};

// 处理错误
workerPort.onerror = (error: WorkerErrorEvent): void => {
  Logger.error('Worker内部错误:', new Error(error.message));
};
/**
 * AI RAG NAPI模块类型定义
 * 完整的NAPI接口类型声明
 */

// 基础数据类型
interface ChildInput {
  childId: string;
  text: string;
  audioData?: Uint8Array;
  timestamp: string;
}

interface ParentInput {
  parentId: string;
  childId: string;
  requirement: string;
  educationalGoal: string;
}

interface RAGResponse {
  success: boolean;
  errorMessage: string;
  recommendedBooks: string[];
  generatedContent: string;
  suggestedAction: string;
  metadata: Record<string, string>;
}

interface ChildProfile {
  childId: string;
  name: string;
  age: number;
  readingLevel: string;
  interests: string[];
  learningProgress: Record<string, number>;
}

interface SystemStatus {
  initialized: boolean;
  version: string;
  componentsStatus: {
    vectorDatabase: boolean;
    ollamaClient: boolean;
    voiceAnalyzer: boolean;
    contentSafety: boolean;
    childMemoryManager: boolean;
  };
  statistics: {
    totalQueries: number;
    totalBooks: number;
    activeChildren: number;
  };
}

interface RAGConfig {
  ollamaEndpoint?: string;
  embeddingModel?: string;
  generationModel?: string;
  bookCollectionPath?: string;
  vectorDim?: number;
  maxBooks?: number;
  enableVoiceAnalysis?: boolean;
  enableContentSafety?: boolean;
  safetyThreshold?: number;
  memoryRetentionDays?: number;
}

interface ChildMemoryUpdate {
  childId: string;
  type: string;
  content: string;
  timestamp: string;
  importance: number;
  tags: string[];
  extra: Record<string, string>;
}

interface BookRecommendationRequest {
  childId: string;
  query: string;
  maxResults: number;
  ageRange?: {
    min: number;
    max: number;
  };
  difficulty?: string;
  themes?: string[];
}

interface BookRecommendationResponse {
  books: BookInfo[];
  totalCount: number;
  recommendationReason: string;
}

interface BookInfo {
  id: string;
  title: string;
  author: string;
  description: string;
  ageRange: string;
  difficulty: string;
  themes: string[];
  coverUrl?: string;
  rating: number;
  similarity: number;
}

interface ContentSafetyRequest {
  content: string;
  childId?: string;
  context?: string;
}

interface ContentSafetyResponse {
  isSafe: boolean;
  safetyScore: number;
  riskFactors: string[];
  suggestions: string[];
}

interface VoiceAnalysisRequest {
  audioData: Uint8Array;
  childId: string;
  language?: string;
}

interface VoiceAnalysisResponse {
  transcript: string;
  emotion: string;
  confidence: number;
  speechQuality: {
    clarity: number;
    pace: number;
    volume: number;
  };
}

interface LearningAnalytics {
  childId: string;
  period: string;
  readingTime: number;
  booksCompleted: number;
  favoriteThemes: string[];
  skillProgress: Record<string, number>;
  recommendations: string[];
}

// ArkTS兼容的GlobalThis扩展声明
declare global {
  interface Global {
    requireNapi(moduleName: string): AIRagNAPI;
  }
}

// NAPI模块声明
declare module 'ai_rag' {
  interface AIRagNAPI {
    /**
     * 初始化RAG系统
     * @param config 系统配置
     * @returns Promise<boolean> 初始化是否成功
     */
    initialize(config: RAGConfig): Promise<boolean>;

    /**
     * 处理儿童查询
     * @param input 儿童输入数据
     * @returns Promise<RAGResponse> 查询响应
     */
    processChildQuery(input: ChildInput): Promise<RAGResponse>;

    /**
     * 处理家长查询
     * @param input 家长输入数据
     * @returns Promise<RAGResponse> 查询响应
     */
    processParentQuery(input: ParentInput): Promise<RAGResponse>;

    /**
     * 更新儿童记忆档案
     * @param update 记忆更新数据
     * @returns Promise<void>
     */
    updateChildMemory(update: ChildMemoryUpdate): Promise<void>;

    /**
     * 获取绘本推荐
     * @param request 推荐请求
     * @returns Promise<BookRecommendationResponse> 推荐结果
     */
    getBookRecommendations(request: BookRecommendationRequest): Promise<BookRecommendationResponse>;

    /**
     * 获取儿童档案
     * @param childId 儿童ID
     * @returns Promise<ChildProfile> 儿童档案
     */
    getChildProfile(childId: string): Promise<ChildProfile>;

    /**
     * 更新儿童档案
     * @param profile 儿童档案
     * @returns Promise<void>
     */
    updateChildProfile(profile: ChildProfile): Promise<void>;

    /**
     * 获取系统状态
     * @returns Promise<SystemStatus> 系统状态
     */
    getSystemStatus(): Promise<SystemStatus>;

    /**
     * 检查内容安全
     * @param request 安全检查请求
     * @returns Promise<ContentSafetyResponse> 安全检查结果
     */
    checkContentSafety(request: ContentSafetyRequest): Promise<ContentSafetyResponse>;

    /**
     * 语音分析
     * @param request 语音分析请求
     * @returns Promise<VoiceAnalysisResponse> 语音分析结果
     */
    analyzeVoice(request: VoiceAnalysisRequest): Promise<VoiceAnalysisResponse>;

    /**
     * 获取学习分析
     * @param childId 儿童ID
     * @param period 分析周期
     * @returns Promise<LearningAnalytics> 学习分析结果
     */
    getLearningAnalytics(childId: string, period: string): Promise<LearningAnalytics>;

    /**
     * 删除儿童数据
     * @param childId 儿童ID
     * @returns Promise<void>
     */
    deleteChildData(childId: string): Promise<void>;

    /**
     * 导出儿童数据
     * @param childId 儿童ID
     * @returns Promise<string> 导出的数据（JSON格式）
     */
    exportChildData(childId: string): Promise<string>;

    /**
     * 获取系统指标
     * @returns Promise<Record<string, number>> 系统性能指标
     */
    getSystemMetrics(): Promise<Record<string, number>>;

    /**
     * 重启系统
     * @returns Promise<boolean> 重启是否成功
     */
    restartSystem(): Promise<boolean>;

    /**
     * 清理系统缓存
     * @returns Promise<void>
     */
    clearCache(): Promise<void>;

    /**
     * 备份系统数据
     * @param backupPath 备份路径
     * @returns Promise<string> 备份文件路径
     */
    backupData(backupPath?: string): Promise<string>;

    /**
     * 恢复系统数据
     * @param backupPath 备份文件路径
     * @returns Promise<boolean> 恢复是否成功
     */
    restoreData(backupPath: string): Promise<boolean>;

    /**
     * 获取系统日志
     * @param level 日志级别 ('info' | 'warn' | 'error')
     * @param limit 日志条数限制
     * @returns Promise<string[]> 日志条目
     */
    getSystemLogs(level?: string, limit?: number): Promise<string[]>;

    /**
     * 设置系统配置
     * @param key 配置键
     * @param value 配置值
     * @returns Promise<void>
     */
    setSystemConfig(key: string, value: string | number | boolean): Promise<void>;

    /**
     * 获取系统配置
     * @param key 配置键
     * @returns Promise<string | number | boolean> 配置值
     */
    getSystemConfig(key: string): Promise<string | number | boolean>;

    /**
     * 健康检查
     * @returns Promise<{healthy: boolean, issues: string[]}> 健康状态
     */
    healthCheck(): Promise<{healthy: boolean, issues: string[]}>;
  }

  const aiRag: AIRagNAPI;
  export default aiRag;
}

// 导出接口类型
export { AIRagNAPI };
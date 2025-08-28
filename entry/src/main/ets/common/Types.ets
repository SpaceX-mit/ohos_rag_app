// Types.ets - 所有共享类型定义
export interface ChildInput {
  childId: string;
  text: string;
  audioData?: Uint8Array;
  timestamp: string;
}

export interface ParentInput {
  parentId: string;
  childId: string;
  requirement: string;
  educationalGoal: string;
}

export interface RAGResponse {
  success: boolean;
  errorMessage: string;
  recommendedBooks: string[];
  generatedContent: string;
  suggestedAction: string;
  metadata: Record<string, string>;
}

export interface ChildProfile {
  childId: string;
  name: string;
  age: number;
  readingLevel: string;
  interests: string[];
  learningProgress: Record<string, number>;
}

export interface ComponentsStatus {
  vectorDatabase: boolean;
  ollamaClient: boolean;
  voiceAnalyzer: boolean;
  contentSafety: boolean;
  childMemoryManager: boolean;
}

export interface SystemStatistics {
  totalQueries: number;
  totalBooks: number;
  activeChildren: number;
}

export interface SystemStatus {
  initialized: boolean;
  version: string;
  componentsStatus: ComponentsStatus;
  statistics: SystemStatistics;
}

export interface RAGConfig {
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

export interface ChildMemoryUpdate {
  childId: string;
  type: string;
  content: string;
  timestamp: string;
  importance: number;
  tags: string[];
  extra: Record<string, string | number | boolean>;
}

export interface AgeRange {
  min: number;
  max: number;
}

export interface BookRecommendationRequest {
  childId: string;
  query: string;
  maxResults: number;
  ageRange?: AgeRange;
  difficulty?: string;
  themes?: string[];
}

export interface BookRecommendationResponse {
  books: BookInfo[];
  totalCount: number;
  recommendationReason: string;
}

export interface BookInfo {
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

export interface ContentSafetyRequest {
  content: string;
  childId?: string;
  context?: string;
}

export interface ContentSafetyResponse {
  isSafe: boolean;
  safetyScore: number;
  riskFactors: string[];
  suggestions: string[];
}

export interface VoiceAnalysisRequest {
  audioData: Uint8Array;
  childId: string;
  language?: string;
}

export interface SpeechQuality {
  clarity: number;
  pace: number;
  volume: number;
}

export interface VoiceAnalysisResponse {
  transcript: string;
  emotion: string;
  confidence: number;
  speechQuality: SpeechQuality;
}

export interface LearningAnalytics {
  childId: string;
  period: string;
  readingTime: number;
  booksCompleted: number;
  favoriteThemes: string[];
  skillProgress: Record<string, number>;
  recommendations: string[];
}

// Worker消息类型定义
export interface WorkerRequest {
  id: string;
  type: string;
  payload: RAGConfig | ChildInput | ParentInput | ChildMemoryUpdate |
  BookRecommendationRequest | ChildProfile | ContentSafetyRequest |
  VoiceAnalysisRequest | LearningAnalyticsRequest | string | null | undefined;
}

export interface WorkerResponse {
  id: string;
  type: string;
  success: boolean;
  data?: boolean | RAGResponse | SystemStatus | ContentSafetyResponse |
  VoiceAnalysisResponse | LearningAnalytics | BookRecommendationResponse |
  ChildProfile | string | Record<string, number>;
  error?: string;
}

export interface PendingRequest {
  resolve: (value: boolean | RAGResponse | SystemStatus | ContentSafetyResponse |
    VoiceAnalysisResponse | LearningAnalytics | BookRecommendationResponse |
    ChildProfile | string | Record<string, number> | undefined) => void;
  reject: (reason: Error) => void;
}

export interface LearningAnalyticsRequest {
  childId: string;
  period: string;
}

export interface ChatMessage {
  id: string;
  type: 'user' | 'assistant';
  content: string;
  books?: string[];
  timestamp: Date;
}

export interface InitWorkerMessage {
  type: string;
}

export interface InitWorkerResponse {
  success: boolean;
  error?: string;
}

// Worker事件类型接口
export interface WorkerMessageEvent<T> {
  data: T;
}

export interface WorkerErrorEvent {
  message: string;
}
/**
 * 应用常量定义
 */

// 定义接口类型
export interface RAGConfigType {
  ollamaEndpoint: string;
  embeddingModel: string;
  generationModel: string;
  bookCollectionPath: string;
  vectorDim: number;
  maxBooks: number;
  enableVoiceAnalysis: boolean;
  enableContentSafety: boolean;
  filesDir?: string;  // 新增：文件根目录
}

export interface UIConfigType {
  PRIMARY_COLOR: string;
  SUCCESS_COLOR: string;
  ERROR_COLOR: string;
  WARNING_COLOR: string;
  TEXT_COLOR: string;
  SECONDARY_TEXT_COLOR: string;
  PLACEHOLDER_COLOR: string;
  BACKGROUND_COLOR: string;
  CARD_BACKGROUND: string;
  BORDER_COLOR: string;
}

export interface ChatConfigType {
  MAX_MESSAGE_LENGTH: number;
  AUTO_SCROLL_DELAY: number;
  TYPING_DELAY: number;
}

export interface ReadingLevelsType {
  BEGINNER: string;
  INTERMEDIATE: string;
  ADVANCED: string;
}

export interface ChildConfigType {
  MIN_AGE: number;
  MAX_AGE: number;
  DEFAULT_AGE: number;
  READING_LEVELS: ReadingLevelsType;
}

export interface SystemConfigType {
  STATUS_UPDATE_INTERVAL: number;
  RETRY_DELAY: number;
}

export class Constants {
  // RAG系统配置
  static readonly DEFAULT_RAG_CONFIG: RAGConfigType = {
    ollamaEndpoint: "http://localhost:11434",
    embeddingModel: "nomic-embed-text:latest", 
    generationModel: "qwen:0.5b",
    bookCollectionPath: "/data/ai_rag/books",
    vectorDim: 768,
    maxBooks: 100000,
    enableVoiceAnalysis: true,
    enableContentSafety: true,
    filesDir: undefined  // 将在运行时动态设置
  }

  /**
   * 获取运行时RAG配置，包含动态设置的 filesDir
   */
  static getRuntimeRAGConfig(): RAGConfigType {
    try {
      const context = getContext();
      const runtimeConfig: RAGConfigType = {
        ollamaEndpoint: Constants.DEFAULT_RAG_CONFIG.ollamaEndpoint,
        embeddingModel: Constants.DEFAULT_RAG_CONFIG.embeddingModel,
        generationModel: Constants.DEFAULT_RAG_CONFIG.generationModel,
        bookCollectionPath: Constants.DEFAULT_RAG_CONFIG.bookCollectionPath,
        vectorDim: Constants.DEFAULT_RAG_CONFIG.vectorDim,
        maxBooks: Constants.DEFAULT_RAG_CONFIG.maxBooks,
        enableVoiceAnalysis: Constants.DEFAULT_RAG_CONFIG.enableVoiceAnalysis,
        enableContentSafety: Constants.DEFAULT_RAG_CONFIG.enableContentSafety,
        filesDir: context.filesDir  // 运行时获取 filesDir
      };
      return runtimeConfig;
    } catch (error) {
      // 如果无法获取 context，使用 cache 目录作为备选
      const fallbackConfig: RAGConfigType = {
        ollamaEndpoint: Constants.DEFAULT_RAG_CONFIG.ollamaEndpoint,
        embeddingModel: Constants.DEFAULT_RAG_CONFIG.embeddingModel,
        generationModel: Constants.DEFAULT_RAG_CONFIG.generationModel,
        bookCollectionPath: Constants.DEFAULT_RAG_CONFIG.bookCollectionPath,
        vectorDim: Constants.DEFAULT_RAG_CONFIG.vectorDim,
        maxBooks: Constants.DEFAULT_RAG_CONFIG.maxBooks,
        enableVoiceAnalysis: Constants.DEFAULT_RAG_CONFIG.enableVoiceAnalysis,
        enableContentSafety: Constants.DEFAULT_RAG_CONFIG.enableContentSafety,
        filesDir: getContext().cacheDir
      };
      return fallbackConfig;
    }
  }

  // UI配置
  static readonly UI: UIConfigType = {
    PRIMARY_COLOR: '#007AFF',
    SUCCESS_COLOR: '#4CAF50',
    ERROR_COLOR: '#FF5722',
    WARNING_COLOR: '#FF9800',
    TEXT_COLOR: '#333333',
    SECONDARY_TEXT_COLOR: '#666666',
    PLACEHOLDER_COLOR: '#999999',
    BACKGROUND_COLOR: '#f5f5f5',
    CARD_BACKGROUND: '#ffffff',
    BORDER_COLOR: '#e0e0e0'
  }

  // 聊天配置
  static readonly CHAT: ChatConfigType = {
    MAX_MESSAGE_LENGTH: 500,
    AUTO_SCROLL_DELAY: 100,
    TYPING_DELAY: 1000
  }

  // 儿童档案配置
  static readonly CHILD: ChildConfigType = {
    MIN_AGE: 2,
    MAX_AGE: 12,
    DEFAULT_AGE: 5,
    READING_LEVELS: {
      BEGINNER: 'beginner',
      INTERMEDIATE: 'intermediate', 
      ADVANCED: 'advanced'
    }
  }

  // 系统状态更新间隔
  static readonly SYSTEM: SystemConfigType = {
    STATUS_UPDATE_INTERVAL: 30000, // 30秒
    RETRY_DELAY: 5000 // 5秒
  }
}
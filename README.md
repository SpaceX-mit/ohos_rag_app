# AI RAG 绘本助手

一个基于RAG（检索增强生成）技术的智能绘本推荐应用，专为儿童教育设计。

## 功能特色

### 🤖 智能对话
- 支持自然语言交互
- 基于儿童年龄和阅读水平的个性化回答
- 实时绘本推荐
- 语音输入支持（规划中）

### 📚 绘本推荐
- 10,000+ 绘本资源库
- 基于向量相似度的精准推荐
- 考虑儿童兴趣和教育目标
- 内容安全过滤

### 👨‍👩‍👧‍👦 家长管理
- 儿童档案管理
- 教育目标设置
- 阅读进度跟踪
- 个性化推荐配置

### ⚙️ 系统监控
- 实时系统状态显示
- 性能指标监控
- 使用统计分析
- 错误日志查看

## 技术架构

### 前端 (ArkTS)
- **框架**: OpenHarmony ArkTS
- **UI组件**: 自定义组件库
- **状态管理**: @State 响应式状态
- **导航**: 底部Tab导航

### 后端 (C++ NAPI)
- **RAG核心**: 基于向量数据库的检索增强生成
- **向量数据库**: 支持高维向量相似度搜索
- **语言模型**: Ollama + Qwen 0.5B
- **嵌入模型**: nomic-embed-text
- **语音处理**: 语音转文本 + 情绪分析
- **内容安全**: 儿童内容过滤

## 项目结构

```
app/
├── entry/
│   ├── src/main/ets/
│   │   ├── pages/           # 页面
│   │   │   └── Index.ets    # 主页面
│   │   ├── components/      # UI组件
│   │   │   ├── ChatComponent.ets      # 聊天组件
│   │   │   ├── ParentPanel.ets        # 家长管理面板
│   │   │   └── SystemStatus.ets       # 系统状态组件
│   │   ├── common/          # 公共服务
│   │   │   ├── RagService.ets         # RAG服务封装
│   │   │   └── Constants.ets          # 常量定义
│   │   └── utils/           # 工具类
│   │       └── Logger.ets             # 日志工具
│   └── oh-package.json5     # 依赖配置
└── README.md
```

## 快速开始

### 环境要求

- OpenHarmony SDK 12
- DevEco Studio 5.0+
- Ollama 服务 (用于语言模型)


## API接口

### RagService 主要方法

```typescript
// 初始化系统
initialize(config?: RAGConfig): Promise<boolean>

// 处理儿童查询
processChildQuery(input: ChildInput): Promise<RAGResponse>

// 处理家长查询  
processParentQuery(input: ParentInput): Promise<RAGResponse>

// 更新儿童记忆
updateChildMemory(childId: string, type: string, content: string): Promise<boolean>

// 获取绘本推荐
getBookRecommendations(childId: string, query: string): Promise<string[]>

// 获取儿童档案
getChildProfile(childId: string): Promise<ChildProfile | null>

// 获取系统状态
getSystemStatus(): Promise<SystemStatus>
```

## 开发指南

### 添加新功能

1. **新增UI组件**
   - 在 `components/` 目录创建新组件
   - 使用 `@Component` 装饰器
   - 遵循现有的UI设计规范

2. **扩展RAG服务**
   - 在 `RagService.ets` 中添加新方法
   - 对应的NAPI接口需要在C++端实现
   - 更新接口类型定义

3. **自定义配置**
   - 在 `Constants.ets` 中添加配置项
   - 确保配置的向后兼容性

### 调试技巧

1. **日志查看**
   ```typescript
   import { Logger } from '../utils/Logger'
   Logger.info('调试信息')
   Logger.error('错误信息', error)
   ```

2. **NAPI调试**
   - 查看HiLog输出
   - 使用断点调试C++代码


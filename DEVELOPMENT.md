# AI RAG 应用开发文档

## 项目概述

本项目是一个基于OpenHarmony的AI RAG（检索增强生成）绘本助手应用，通过NAPI与C++后端集成，提供智能对话、绘本推荐、家长管理等功能。

## 架构设计

### 技术栈
- **前端**: ArkTS + OpenHarmony SDK
- **后端**: C++ RAG系统 + NAPI接口
- **AI模型**: Ollama + Qwen + nomic-embed-text
- **数据库**: 向量数据库

### 模块结构
```
app/entry/src/main/ets/
├── pages/              # 页面组件
│   └── Index.ets       # 主页面（Tab导航）
├── components/         # UI组件
│   ├── ChatComponent.ets     # 聊天界面
│   ├── ParentPanel.ets       # 家长管理面板  
│   └── SystemStatus.ets      # 系统状态组件
├── common/             # 公共服务
│   ├── RagService.ets        # RAG服务封装
│   └── Constants.ets         # 常量定义
├── utils/              # 工具类
│   └── Logger.ets            # 日志工具
└── types/              # 类型定义
    ├── napi.d.ts             # NAPI类型定义
    └── index.d.ts            # 导出类型
```

## 核心功能

### 1. 智能对话 (ChatComponent)
- ✅ 文本输入和显示
- ✅ 实时AI回复
- ✅ 绘本推荐展示
- ✅ 消息历史管理
- ✅ 加载状态处理

### 2. 家长管理 (ParentPanel)
- ✅ 儿童档案创建/编辑
- ✅ 教育目标设置
- ✅ 阅读水平配置
- ✅ 个性化推荐设置

### 3. 系统监控 (SystemStatus)
- ✅ 实时状态显示
- ✅ 模块健康检查
- ✅ 使用统计展示
- ✅ 自动状态更新

### 4. RAG服务集成 (RagService)
- ✅ NAPI接口封装
- ✅ 错误处理和重试
- ✅ 类型安全保证
- ✅ 日志记录


### 依赖要求
- OpenHarmony SDK 12
- DevEco Studio 5.0
- Ollama服务运行中
- RAG系统NAPI模块已编译

### 安装步骤
1. 确保Ollama服务运行
2. 编译RAG核心和NAPI模块
3. 使用DevEco Studio打开项目
4. 连接设备或启动模拟器
5. 点击运行或使用构建脚本

## 故障排除

### 常见问题

1. **初始化失败**
   - 检查Ollama服务状态
   - 验证模型是否下载完成
   - 查看系统日志

2. **编译错误**
   - 清理构建缓存
   - 检查SDK版本兼容性
   - 验证依赖配置

3. **运行时崩溃**
   - 查看HiLog日志
   - 检查NAPI模块加载
   - 验证权限配置

### 调试技巧
- 使用Logger记录关键操作
- 查看系统状态页面
- 启用详细日志输出
- 使用DevEco Studio调试器

## 后续计划

### 功能增强
- [ ] 语音输入支持
- [ ] 离线模式
- [ ] 多语言支持
- [ ] 主题定制

### 性能优化
- [ ] 懒加载优化
- [ ] 缓存策略
- [ ] 网络优化
- [ ] 电池优化

### 用户体验
- [ ] 动画效果
- [ ] 手势操作
- [ ] 无障碍支持
- [ ] 个性化设置


/**
 * 初始化Worker - 专门处理RAG系统初始化
 */

import worker from '@ohos.worker';
import { RagService } from '../common/RagService';
import { InitWorkerMessage, InitWorkerResponse, WorkerMessageEvent, WorkerErrorEvent } from '../common/Types';

const workerPort = worker.workerPort;

// 处理初始化请求
workerPort.onmessage = async (e: WorkerMessageEvent<InitWorkerMessage>): Promise<void> => {
  const message = e.data;

  if (message.type === 'initialize') {
    try {
      const ragService = RagService.getInstance();

      // 检查NAPI是否可用
      if (!ragService.isNAPIAvailable()) {
        const response: InitWorkerResponse = {
          success: false,
          error: 'NAPI模块不可用'
        };
        workerPort.postMessage(response);
        return;
      }

      // 执行初始化
      const success: boolean = await ragService.initialize();

      const response: InitWorkerResponse = {
        success: success
      };

      workerPort.postMessage(response);
    } catch (error) {
      const err = error as Error;
      const response: InitWorkerResponse = {
        success: false,
        error: err.message || '初始化异常'
      };
      workerPort.postMessage(response);
    }
  }
};

// 处理错误
workerPort.onerror = (error: WorkerErrorEvent): void => {
  console.error('InitializationWorker错误:', error.message);
};
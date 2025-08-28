/**
 * 日志工具类
 */

export interface PathContext {
  filesDir?: string;
  cacheDir?: string;
  tempDir?: string;
  databaseDir?: string;
  preferencesDir?: string;
  bundleCodeDir?: string;
}

export class Logger {
  private static readonly TAG: string = 'AI_RAG_APP'

  static info(message: string, data?: string): void {
    if (data) {
      console.info(`[${Logger.TAG}] ${message}`, data)
    } else {
      console.info(`[${Logger.TAG}] ${message}`)
    }
  }

  static warn(message: string, data?: string): void {
    if (data) {
      console.warn(`[${Logger.TAG}] ${message}`, data)
    } else {
      console.warn(`[${Logger.TAG}] ${message}`)
    }
  }

  static error(message: string, error?: Error): void {
    if (error && error.message) {
      console.error(`[${Logger.TAG}] ${message}`, error.message)
    } else {
      console.error(`[${Logger.TAG}] ${message}`)
    }
  }

  static debug(message: string, data?: string): void {
    if (data) {
      console.debug(`[${Logger.TAG}] ${message}`, data)
    } else {
      console.debug(`[${Logger.TAG}] ${message}`)
    }
  }

  /**
   * 专门用于路径调试的方法，会输出详细的路径信息
   */
  static logPath(pathType: string, path: string): void {
    console.info(`[${Logger.TAG}] 📁 路径调试 - ${pathType}: ${path}`)
    
    // 记录路径的详细信息
    try {
      console.info(`[${Logger.TAG}] 📁 路径长度: ${path.length} 字符`)
      console.info(`[${Logger.TAG}] 📁 路径格式: ${path.startsWith('/') ? '绝对路径' : '相对路径'}`)
      
      if (path.includes('/')) {
        const pathParts: string[] = path.split('/').filter((part: string): boolean => part.length > 0)
        console.info(`[${Logger.TAG}] 📁 路径层级: ${pathParts.length} 层`)
        console.info(`[${Logger.TAG}] 📁 路径组成: ${pathParts.join(' → ')}`)
      }
    } catch (error) {
      console.warn(`[${Logger.TAG}] 📁 路径信息解析失败: ${(error as Error).message}`)
    }
  }

  /**
   * 验证路径有效性
   */
  static validatePath(pathType: string, path: string): boolean {
    try {
      if (!path || path.trim().length === 0) {
        console.warn(`[${Logger.TAG}] ⚠️  ${pathType} 路径为空`)
        return false
      }
      
      if (path.length > 500) {
        console.warn(`[${Logger.TAG}] ⚠️  ${pathType} 路径过长 (${path.length} 字符)`)
        return false
      }
      
      if (!path.startsWith('/')) {
        console.warn(`[${Logger.TAG}] ⚠️  ${pathType} 不是绝对路径: ${path}`)
        return false
      }
      
      console.info(`[${Logger.TAG}] ✅ ${pathType} 路径格式验证通过`)
      return true
      
    } catch (error) {
      console.error(`[${Logger.TAG}] ❌ ${pathType} 路径验证失败: ${(error as Error).message}`)
      return false
    }
  }

  /**
   * 批量记录所有应用路径信息
   */
  static logAllAppPaths(context: PathContext): void {
    console.info(`[${Logger.TAG}] 📂 ==================== 应用路径信息 ====================`)
    
    try {
      const ctx: PathContext = context;
      
      if (ctx.filesDir) {
        Logger.logPath('filesDir (文件目录)', ctx.filesDir)
        Logger.validatePath('filesDir', ctx.filesDir)
      }
      if (ctx.cacheDir) {
        Logger.logPath('cacheDir (缓存目录)', ctx.cacheDir)
        Logger.validatePath('cacheDir', ctx.cacheDir)
      }
      if (ctx.tempDir) {
        Logger.logPath('tempDir (临时目录)', ctx.tempDir)
        Logger.validatePath('tempDir', ctx.tempDir)
      }
      if (ctx.databaseDir) {
        Logger.logPath('databaseDir (数据库目录)', ctx.databaseDir)
        Logger.validatePath('databaseDir', ctx.databaseDir)
      }
      if (ctx.preferencesDir) {
        Logger.logPath('preferencesDir (首选项目录)', ctx.preferencesDir)
        Logger.validatePath('preferencesDir', ctx.preferencesDir)
      }
      if (ctx.bundleCodeDir) {
        Logger.logPath('bundleCodeDir (应用代码目录)', ctx.bundleCodeDir)
        Logger.validatePath('bundleCodeDir', ctx.bundleCodeDir)
      }
      
      // 输出路径总结
      console.info(`[${Logger.TAG}] 📊 路径统计:`)
      
      let pathCount: number = 0;
      const pathKeys: string[] = ['filesDir', 'cacheDir', 'tempDir', 'databaseDir', 'preferencesDir', 'bundleCodeDir'];
      
      for (const key of pathKeys) {
        let path: string | undefined;
        if (key === 'filesDir') path = ctx.filesDir;
        else if (key === 'cacheDir') path = ctx.cacheDir;
        else if (key === 'tempDir') path = ctx.tempDir;
        else if (key === 'databaseDir') path = ctx.databaseDir;
        else if (key === 'preferencesDir') path = ctx.preferencesDir;
        else if (key === 'bundleCodeDir') path = ctx.bundleCodeDir;
        
        if (path && path.trim().length > 0) {
          pathCount++;
        }
      }
      
      console.info(`[${Logger.TAG}] 📊 可用路径数量: ${pathCount}`)
      
    } catch (error) {
      Logger.error('批量记录路径信息时出错:', error as Error)
    }
    
    console.info(`[${Logger.TAG}] 📂 ====================================================`)
  }
}
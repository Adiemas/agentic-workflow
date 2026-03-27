// orchestration/src/logger.ts

import { createLogger, format, transports } from 'winston';
import type { AgentLogEntry } from './types.js';
import { existsSync, mkdirSync } from 'fs';
import { join } from 'path';

const LOG_DIR = join(process.cwd(), '..', 'logging', 'agent-runs');

if (!existsSync(LOG_DIR)) {
  mkdirSync(LOG_DIR, { recursive: true });
}

export const logger = createLogger({
  level: 'info',
  format: format.combine(
    format.timestamp(),
    format.json()
  ),
  transports: [
    new transports.File({
      filename: join(LOG_DIR, `orchestrator-${new Date().toISOString().split('T')[0]}.jsonl`),
    }),
    new transports.Console({
      format: format.combine(
        format.colorize(),
        format.printf(({ timestamp, level, message, ...meta }) => {
          return `${timestamp} [${level}] ${message} ${Object.keys(meta).length ? JSON.stringify(meta) : ''}`;
        })
      ),
    }),
  ],
});

export function logAgentRun(entry: AgentLogEntry): void {
  logger.info(`Agent ${entry.agent}: ${entry.action}`, entry);
}

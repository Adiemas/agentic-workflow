// orchestration/src/agent-factory.ts

import { query } from '@anthropic-ai/claude-agent-sdk';
import type { AgentName, ModelChoice } from './types.js';
import { logAgentRun } from './logger.js';

interface AgentConfig {
  name: AgentName;
  prompt: string;
  tools?: string[];
  model?: ModelChoice;
  allowedTools?: string[];
  appendSystemPrompt?: string;
  jsonSchema?: object;
}

/**
 * Creates and runs a Claude Agent SDK agent with standardized configuration.
 * Inspired by Stripe's Minions agent factory pattern.
 */
export async function runAgent(config: AgentConfig): Promise<string> {
  const startTime = Date.now();
  const sessionId = `${config.name}-${Date.now()}`;

  logAgentRun({
    timestamp: new Date().toISOString(),
    sessionId,
    agent: config.name,
    action: 'started',
    input: config.prompt.substring(0, 200),
    status: 'started',
  });

  let result = '';

  try {
    const options: Record<string, unknown> = {
      allowedTools: config.allowedTools ?? config.tools ?? ['Read', 'Glob', 'Grep', 'Bash'],
      permissionMode: 'acceptEdits',
    };

    if (config.appendSystemPrompt) {
      options['appendSystemPrompt'] = config.appendSystemPrompt;
    }

    for await (const message of query({
      prompt: config.prompt,
      options,
    })) {
      if ('result' in message) {
        result = (message as { result: string }).result;
      }
    }

    logAgentRun({
      timestamp: new Date().toISOString(),
      sessionId,
      agent: config.name,
      action: 'completed',
      output: result.substring(0, 500),
      duration: Date.now() - startTime,
      status: 'completed',
    });

    return result;
  } catch (error) {
    logAgentRun({
      timestamp: new Date().toISOString(),
      sessionId,
      agent: config.name,
      action: 'failed',
      output: String(error),
      duration: Date.now() - startTime,
      status: 'failed',
    });
    throw error;
  }
}

/**
 * Run multiple agents in parallel (for independent tasks).
 */
export async function runAgentsParallel(configs: AgentConfig[]): Promise<Map<AgentName, string>> {
  const results = new Map<AgentName, string>();
  const promises = configs.map(async (config) => {
    const result = await runAgent(config);
    results.set(config.name, result);
  });
  await Promise.allSettled(promises);
  return results;
}

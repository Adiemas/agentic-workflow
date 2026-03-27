// orchestration/workflows/research-workflow.ts

import { runAgent } from '../src/agent-factory.js';
import { logger } from '../src/logger.js';

/**
 * Research workflow: orchestrates deep research on a topic.
 * Uses the researcher agent with web access for thorough investigation.
 */
export async function runResearchWorkflow(topic: string): Promise<string> {
  logger.info(`Starting research workflow for: ${topic}`);

  const result = await runAgent({
    name: 'researcher',
    prompt: `Conduct deep research on the following topic. Search the web for current documentation,
GitHub repos, blog posts, and official guides. Cross-reference multiple sources.

TOPIC: ${topic}

Return your findings in the standard research output format with Summary, Key Findings,
Code Examples (if applicable), Recommendations, and Sources.`,
    tools: ['Read', 'Glob', 'Grep', 'Bash', 'WebSearch', 'WebFetch'],
    model: 'haiku',
  });

  logger.info('Research workflow completed');
  return result;
}

// CLI entry point
if (process.argv[1]?.endsWith('research-workflow.ts')) {
  const topic = process.argv.slice(2).join(' ');
  if (!topic) {
    console.error('Usage: tsx research-workflow.ts "topic to research"');
    process.exit(1);
  }
  runResearchWorkflow(topic).then(console.log);
}

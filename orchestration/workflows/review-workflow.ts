// orchestration/workflows/review-workflow.ts

import { runAgent } from '../src/agent-factory.js';
import { logger } from '../src/logger.js';

/**
 * Review workflow: comprehensive code review pipeline.
 * Runs code review, security scan, and tests in a coordinated pipeline.
 */
export async function runReviewWorkflow(): Promise<string> {
  logger.info('Starting review workflow...');

  // Run code review and security scan in parallel
  const [reviewResult, securityResult] = await Promise.all([
    runAgent({
      name: 'code-reviewer',
      prompt: 'Review all recent code changes (git diff). Follow the full review checklist.',
    }),
    runAgent({
      name: 'security-scanner',
      prompt: 'Scan all recent code changes for security vulnerabilities.',
    }),
  ]);

  // Run tests
  const testResult = await runAgent({
    name: 'test-runner',
    prompt: 'Run the full test suite for the detected tech stack.',
  });

  // Synthesize QA report
  const qaResult = await runAgent({
    name: 'qa-orchestrator',
    prompt: `Synthesize the following review results into a unified QA report:

CODE REVIEW:
${reviewResult}

SECURITY SCAN:
${securityResult}

TEST RESULTS:
${testResult}

Generate the final QA Report with verdict (APPROVE/BLOCK/NEEDS_ATTENTION).`,
    tools: ['Read', 'Grep'],
  });

  logger.info('Review workflow completed');
  return qaResult;
}

if (process.argv[1]?.endsWith('review-workflow.ts')) {
  runReviewWorkflow().then(console.log);
}

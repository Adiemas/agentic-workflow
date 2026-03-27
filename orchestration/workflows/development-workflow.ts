// orchestration/workflows/development-workflow.ts

import { runAgent, runAgentsParallel } from '../src/agent-factory.js';
import { logger } from '../src/logger.js';
import type { AgentName } from '../src/types.js';

/**
 * Development workflow: full development cycle from feature to PR.
 * Inspired by Stripe's Minions blueprint pattern.
 *
 * Blueprint steps:
 * 1. [Deterministic] Create feature branch
 * 2. [Agentic] Architect the feature
 * 3. [Agentic] Implement the feature
 * 4. [Deterministic] Run linters (shift left)
 * 5. [Agentic] Run tests, fix if needed (max 2 rounds)
 * 6. [Parallel/Agentic] Code review + Security scan
 * 7. [Deterministic] Prepare PR
 */
export async function runDevelopmentWorkflow(
  featureDescription: string,
  stack: 'dotnet' | 'python' | 'react'
): Promise<void> {
  logger.info(`Starting development workflow: ${featureDescription} (${stack})`);

  // Step 1: Deterministic - create branch
  const branchName = `feature/${featureDescription.toLowerCase().replace(/\s+/g, '-').substring(0, 40)}`;
  await runAgent({
    name: 'git-ops',
    prompt: `Create a new feature branch named "${branchName}" from the main branch.
If a develop branch exists, branch from that instead.`,
    tools: ['Bash'],
    model: 'haiku',
  });

  // Step 2: Agentic - architect
  const architectResult = await runAgent({
    name: 'architect',
    prompt: `Design the architecture for this feature: ${featureDescription}
Stack: ${stack}
Read the existing codebase structure and propose the implementation plan.
Include specific file paths for all new/modified files.`,
    model: 'opus',
  });

  // Step 3: Agentic - implement
  // Map stack to its corresponding typed AgentName value
  const developerAgentMap: Record<'dotnet' | 'python' | 'react', AgentName> = {
    dotnet: 'dotnet-developer',
    python: 'python-developer',
    react: 'react-developer',
  };
  const developerAgent = developerAgentMap[stack];
  await runAgent({
    name: developerAgent,
    prompt: `Implement the following feature based on this architecture plan:

FEATURE: ${featureDescription}

ARCHITECTURE PLAN:
${architectResult}

Follow the coding rules in rules/${stack}/. Use templates from templates/${stack}/.
Create tests for all new code.`,
    tools: ['Read', 'Edit', 'Write', 'Bash', 'Grep', 'Glob'],
    model: 'sonnet',
  });

  // Step 4: Deterministic - lint
  logger.info('Running linters...');
  await runAgent({
    name: 'test-runner',
    prompt: `Run the linter for the ${stack} stack. Fix any auto-fixable issues.
- dotnet: dotnet format
- python: ruff check --fix . && ruff format .
- react: npx eslint --fix . && npx prettier --write .`,
    tools: ['Bash', 'Read', 'Edit'],
    model: 'haiku',
  });

  // Step 5: Agentic - test (max 2 rounds)
  for (let round = 1; round <= 2; round++) {
    logger.info(`Test round ${round}/2`);
    const testResult = await runAgent({
      name: 'test-runner',
      prompt: `Run the test suite for the ${stack} stack.
If tests fail and this is round ${round} of 2, try to fix the failures.
If this is round 2 and tests still fail, report the failures.`,
      tools: ['Bash', 'Read', 'Edit', 'Grep'],
    });

    if (testResult.includes('PASS') || testResult.includes('passed')) {
      logger.info('Tests passed!');
      break;
    }
    if (round === 2) {
      logger.warn('Tests still failing after 2 rounds - continuing to review');
    }
  }

  // Step 6: Parallel - code review + security scan
  logger.info('Running parallel review and security scan...');
  await runAgentsParallel([
    {
      name: 'code-reviewer',
      prompt: `Review all code changes on the current branch.
Run git diff to see what changed.
Follow the review checklist and stack-specific rules for ${stack}.`,
    },
    {
      name: 'security-scanner',
      prompt: `Scan all code changes on the current branch for security vulnerabilities.
Run git diff to see what changed.
Check against OWASP Top 10 and stack-specific security patterns for ${stack}.`,
    },
  ]);

  // Step 7: Deterministic - prepare PR
  await runAgent({
    name: 'git-ops',
    prompt: `Prepare a pull request for the current branch.
1. Stage and commit any remaining changes
2. Show the full diff summary
3. Generate a PR description with:
   - Feature description
   - Changes made
   - Testing done
   - Review notes`,
    tools: ['Bash', 'Read'],
    model: 'haiku',
  });

  logger.info('Development workflow completed!');
}

// CLI entry point
if (process.argv[1]?.endsWith('development-workflow.ts')) {
  const args = process.argv.slice(2);
  const stack = args[0] as 'dotnet' | 'python' | 'react';
  const feature = args.slice(1).join(' ');
  if (!stack || !feature) {
    console.error('Usage: tsx development-workflow.ts <dotnet|python|react> "feature description"');
    process.exit(1);
  }
  runDevelopmentWorkflow(feature, stack);
}

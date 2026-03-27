// orchestration/src/orchestrator.ts

import { runAgent, runAgentsParallel } from './agent-factory.js';
import { generateExecutionPlan } from './meta-prompter.js';
import type { ExecutionPlan, ExecutionStep, AgentName } from './types.js';
import { logger } from './logger.js';

/**
 * Main orchestration engine.
 * Executes plans step-by-step, handling parallelism and dependencies.
 * Inspired by Stripe's Minions blueprint pattern: deterministic nodes
 * combined with agentic decision-making.
 */
export class Orchestrator {
  private results = new Map<number, string>();

  async executePlan(plan: ExecutionPlan): Promise<Map<number, string>> {
    logger.info(`Executing plan: ${plan.planName}`, { description: plan.description });

    const completed = new Set<number>();
    const steps = [...plan.steps];

    while (completed.size < steps.length) {
      // Find steps whose dependencies are all completed
      const ready = steps.filter(
        (s) => !completed.has(s.step) && s.dependsOn.every((dep) => completed.has(dep))
      );

      if (ready.length === 0) {
        throw new Error('Deadlock: no steps can proceed');
      }

      // Split into parallel and sequential
      const parallelSteps = ready.filter((s) => s.parallel);
      const sequentialSteps = ready.filter((s) => !s.parallel);

      // Execute parallel steps concurrently
      if (parallelSteps.length > 0) {
        logger.info(`Running ${parallelSteps.length} steps in parallel`);
        const configs = parallelSteps.map((s) => ({
          name: s.agent,
          prompt: this.enrichPrompt(s),
          model: s.modelOverride ?? undefined,
        }));
        const parallelResults = await runAgentsParallel(configs);
        for (const step of parallelSteps) {
          this.results.set(step.step, parallelResults.get(step.agent) ?? '');
          completed.add(step.step);
        }
      }

      // Execute sequential steps one at a time
      for (const step of sequentialSteps) {
        logger.info(`Running step ${step.step}: ${step.agent}`);
        const result = await runAgent({
          name: step.agent,
          prompt: this.enrichPrompt(step),
          model: step.modelOverride ?? undefined,
        });
        this.results.set(step.step, result);
        completed.add(step.step);
      }
    }

    logger.info(`Plan ${plan.planName} completed`, { stepsCompleted: completed.size });
    return this.results;
  }

  /**
   * Enrich a step's prompt with results from dependent steps.
   */
  private enrichPrompt(step: ExecutionStep): string {
    let prompt = step.prompt;

    if (step.dependsOn.length > 0) {
      prompt += '\n\n## Context from Previous Steps\n';
      for (const depStep of step.dependsOn) {
        const depResult = this.results.get(depStep);
        if (depResult) {
          prompt += `\n### Step ${depStep} Result:\n${depResult}\n`;
        }
      }
    }

    return prompt;
  }

  /**
   * High-level entry point: describe a task, get it done.
   */
  async execute(taskDescription: string): Promise<Map<number, string>> {
    logger.info('Generating execution plan...');
    const plan = await generateExecutionPlan(taskDescription);
    logger.info(`Plan generated: ${plan.planName} with ${plan.steps.length} steps`);
    return this.executePlan(plan);
  }
}

// CLI entry point
if (process.argv[1]?.endsWith('orchestrator.ts')) {
  const task = process.argv[2];
  if (!task) {
    console.error('Usage: tsx orchestrator.ts "task description"');
    process.exit(1);
  }
  const orchestrator = new Orchestrator();
  orchestrator.execute(task).then((results) => {
    console.log('\n=== Execution Complete ===\n');
    for (const [step, result] of results) {
      console.log(`Step ${step}:\n${result}\n---`);
    }
  });
}

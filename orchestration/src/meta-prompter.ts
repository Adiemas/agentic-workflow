// orchestration/src/meta-prompter.ts

import { runAgent } from './agent-factory.js';
import { ExecutionPlan } from './types.js';

/**
 * Meta-prompting engine: generates optimized execution plans for complex tasks.
 * The meta-prompter agent decomposes tasks and generates targeted prompts
 * for each sub-agent, following Stripe's blueprint pattern.
 */
export async function generateExecutionPlan(taskDescription: string): Promise<ExecutionPlan> {
  const metaPrompt = `
You are the meta-prompting engine. Given the following task, generate a structured execution plan
as a JSON object matching this schema:

{
  "planName": "string - descriptive kebab-case name",
  "description": "string - what this plan accomplishes",
  "steps": [
    {
      "step": "number - sequential step number",
      "agent": "string - one of: researcher, code-reviewer, test-runner, architect, debugger, security-scanner, dotnet-developer, python-developer, react-developer, sql-specialist, docker-ops, git-ops",
      "prompt": "string - detailed, optimized prompt for the agent",
      "dependsOn": "number[] - step numbers this depends on",
      "expectedOutput": "string - what the agent should produce",
      "validation": "string - how to verify the output",
      "modelOverride": "string|null - haiku, sonnet, opus, or null",
      "parallel": "boolean - can run concurrently with other steps"
    }
  ],
  "successCriteria": "string - how to know the plan succeeded",
  "rollbackStrategy": "string - what to do if a step fails"
}

TASK: ${taskDescription}

Rules:
1. Use the cheapest model that can do the job (haiku for research, sonnet for code)
2. Maximize parallelism for independent steps
3. Include validation for each step
4. Each prompt should be self-contained (include all needed context)
5. Keep prompts focused - one clear objective per step

Return ONLY the JSON object, no markdown or commentary.
`;

  const result = await runAgent({
    name: 'meta-prompter',
    prompt: metaPrompt,
    tools: ['Read', 'Glob', 'Grep'],
    model: 'opus',
  });

  // Parse the JSON result
  const jsonMatch = result.match(/\{[\s\S]*\}/);
  if (!jsonMatch) {
    throw new Error('Meta-prompter did not return valid JSON');
  }

  return ExecutionPlan.parse(JSON.parse(jsonMatch[0]));
}

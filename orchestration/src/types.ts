// orchestration/src/types.ts

import { z } from 'zod';

// Agent definitions
export const AgentName = z.enum([
  'researcher', 'code-reviewer', 'test-runner', 'architect',
  'debugger', 'security-scanner', 'dotnet-developer', 'python-developer',
  'react-developer', 'sql-specialist', 'docker-ops', 'git-ops',
  'doc-writer', 'meta-prompter', 'qa-orchestrator',
  'blender-designer', 'stl-validator'
]);
export type AgentName = z.infer<typeof AgentName>;

export const ModelChoice = z.enum(['haiku', 'sonnet', 'opus', 'inherit']);
export type ModelChoice = z.infer<typeof ModelChoice>;

export const TechStack = z.enum(['dotnet', 'python', 'react', 'blender']);
export type TechStack = z.infer<typeof TechStack>;

// Execution plan (output of meta-prompter)
export const ExecutionStep = z.object({
  step: z.number(),
  agent: AgentName,
  prompt: z.string(),
  dependsOn: z.array(z.number()).default([]),
  expectedOutput: z.string(),
  validation: z.string(),
  modelOverride: ModelChoice.nullable().default(null),
  parallel: z.boolean().default(false),
});
export type ExecutionStep = z.infer<typeof ExecutionStep>;

export const ExecutionPlan = z.object({
  planName: z.string(),
  description: z.string(),
  steps: z.array(ExecutionStep),
  successCriteria: z.string(),
  rollbackStrategy: z.string(),
});
export type ExecutionPlan = z.infer<typeof ExecutionPlan>;

// QA Report
export const Severity = z.enum(['critical', 'high', 'medium', 'low', 'info']);
export type Severity = z.infer<typeof Severity>;

export const QAFinding = z.object({
  severity: Severity,
  category: z.string(),
  file: z.string().optional(),
  line: z.number().optional(),
  message: z.string(),
  suggestion: z.string().optional(),
});
export type QAFinding = z.infer<typeof QAFinding>;

export const QAReport = z.object({
  feature: z.string(),
  verdict: z.enum(['APPROVE', 'BLOCK', 'NEEDS_ATTENTION']),
  codeReview: z.object({
    critical: z.number(),
    warnings: z.number(),
    suggestions: z.number(),
    findings: z.array(QAFinding),
  }),
  securityScan: z.object({
    critical: z.number(),
    high: z.number(),
    medium: z.number(),
    low: z.number(),
    findings: z.array(QAFinding),
  }),
  testResults: z.object({
    total: z.number(),
    passed: z.number(),
    failed: z.number(),
    skipped: z.number(),
    coverage: z.number().optional(),
  }),
  blockingIssues: z.array(z.string()),
});
export type QAReport = z.infer<typeof QAReport>;

// Agent run log entry
export const AgentLogEntry = z.object({
  timestamp: z.string(),
  sessionId: z.string(),
  agent: AgentName,
  action: z.string(),
  input: z.string().optional(),
  output: z.string().optional(),
  duration: z.number().optional(),
  status: z.enum(['started', 'completed', 'failed', 'blocked']),
});
export type AgentLogEntry = z.infer<typeof AgentLogEntry>;

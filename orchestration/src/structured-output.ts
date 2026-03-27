// orchestration/src/structured-output.ts

import { z } from 'zod';

/**
 * JSON schemas for structured outputs from Claude Agent SDK.
 * Used with --json-schema flag for programmatic agent invocation.
 */

export const ResearchResultSchema = z.object({
  topic: z.string(),
  summary: z.string(),
  findings: z.array(z.object({
    title: z.string(),
    detail: z.string(),
    source: z.string(),
    confidence: z.enum(['high', 'medium', 'low']),
  })),
  codeExamples: z.array(z.object({
    language: z.string(),
    code: z.string(),
    description: z.string(),
  })).optional(),
  recommendations: z.array(z.string()),
});

export const CodeReviewResultSchema = z.object({
  files_reviewed: z.array(z.string()),
  verdict: z.enum(['APPROVE', 'REQUEST_CHANGES', 'NEEDS_DISCUSSION']),
  critical: z.array(z.object({
    file: z.string(),
    line: z.number().optional(),
    issue: z.string(),
    fix: z.string(),
  })),
  warnings: z.array(z.object({
    file: z.string(),
    line: z.number().optional(),
    issue: z.string(),
    suggestion: z.string(),
  })),
  suggestions: z.array(z.string()),
});

export const TestResultSchema = z.object({
  stack: z.string(),
  command: z.string(),
  total: z.number(),
  passed: z.number(),
  failed: z.number(),
  skipped: z.number(),
  coverage: z.number().optional(),
  failures: z.array(z.object({
    test: z.string(),
    error: z.string(),
    file: z.string(),
    rootCause: z.string(),
    suggestedFix: z.string(),
  })),
});

// Export JSON schema versions for CLI usage
export { zodToJsonSchema as toJsonSchema } from 'zod-to-json-schema';

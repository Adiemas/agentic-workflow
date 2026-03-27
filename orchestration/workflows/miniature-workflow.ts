// orchestration/workflows/miniature-workflow.ts

import { runAgent } from '../src/agent-factory.js';
import { logger } from '../src/logger.js';

/**
 * Miniature design workflow: end-to-end 3D miniature generation.
 * Research → Design → Generate → Validate → Report
 */
export async function runMiniatureWorkflow(description: string): Promise<string> {
  logger.info(`Starting miniature workflow: ${description}`);

  // Step 1: Research the miniature design
  const researchResult = await runAgent({
    name: 'researcher',
    prompt: `Research the visual design for this tabletop miniature: "${description}"
Find reference images, proportions, equipment details, faction-specific elements.
Focus on: armor style, weapons, pose, base decoration, scale.`,
    tools: ['WebSearch', 'WebFetch', 'Read'],
    model: 'haiku',
  });

  // Step 2: Design and generate the STL
  const designResult = await runAgent({
    name: 'blender-designer',
    prompt: `Design and generate an STL file for this miniature: "${description}"

RESEARCH FINDINGS:
${researchResult}

Write a Blender Python script that:
1. Uses components from scripts/blender/miniature-library.py
2. Creates the miniature with appropriate detail for 3D printing
3. Exports to output/stl/ directory
4. Run the script with: blender --background --python <script> -- <args>`,
    tools: ['Read', 'Write', 'Edit', 'Bash', 'Grep', 'Glob'],
    model: 'sonnet',
  });

  // Step 3: Validate the mesh
  const validationResult = await runAgent({
    name: 'stl-validator',
    prompt: `Validate the most recently generated STL file in output/stl/.
Run: blender --background --python scripts/blender/validate-mesh.py -- <stl_file>
Report any printability issues.`,
    tools: ['Bash', 'Read'],
    model: 'haiku',
  });

  logger.info('Miniature workflow completed');
  return `## Miniature Design Complete: ${description}\n\n### Research\n${researchResult}\n\n### Design\n${designResult}\n\n### Validation\n${validationResult}`;
}

if (process.argv[1]?.endsWith('miniature-workflow.ts')) {
  const desc = process.argv.slice(2).join(' ');
  if (!desc) {
    console.error('Usage: tsx miniature-workflow.ts "miniature description"');
    process.exit(1);
  }
  runMiniatureWorkflow(desc).then(console.log);
}

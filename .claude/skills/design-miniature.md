---
name: design-miniature
description: Start a 3D miniature design workflow for Warhammer or Middle Earth miniatures
---

# Design Miniature Skill

Design and generate an STL file for a tabletop gaming miniature.

## Instructions
1. Ask the user what miniature they want (faction, unit, pose, scale)
2. Delegate research to the `researcher` agent if needed (reference images, proportions)
3. Delegate design to the `blender-designer` agent
4. Delegate validation to the `stl-validator` agent
5. Present results with file path and print recommendations

## Usage
```
/design-miniature [description]
```

Example: `/design-miniature Gondor soldier with shield and sword, 28mm scale, heroic pose`

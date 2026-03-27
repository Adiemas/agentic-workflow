"""
scripts/blender/validate-mesh.py
Validates STL meshes for 3D printability.
Run: blender --background --python scripts/blender/validate-mesh.py -- <stl_file>
"""
import bpy
import bmesh
import sys
import json
from pathlib import Path

argv = sys.argv
args = argv[argv.index("--") + 1:] if "--" in argv else []


def validate_mesh(filepath: str) -> dict:
    """Validate a mesh for 3D printing readiness."""
    # Import STL
    bpy.ops.object.select_all(action='SELECT')
    bpy.ops.object.delete()
    bpy.ops.import_mesh.stl(filepath=filepath)

    obj = bpy.context.selected_objects[0]
    bpy.context.view_layer.objects.active = obj

    # Get mesh data
    bm = bmesh.new()
    bm.from_mesh(obj.data)

    issues = []
    warnings = []

    # Check 1: Non-manifold edges
    non_manifold = [e for e in bm.edges if not e.is_manifold]
    if non_manifold:
        issues.append(f"Non-manifold edges: {len(non_manifold)} (mesh is not watertight)")

    # Check 2: Loose vertices
    loose = [v for v in bm.verts if not v.link_edges]
    if loose:
        issues.append(f"Loose vertices: {len(loose)}")

    # Check 3: Degenerate faces (zero area)
    degen = [f for f in bm.faces if f.calc_area() < 1e-8]
    if degen:
        warnings.append(f"Degenerate faces: {len(degen)}")

    # Check 4: Flipped normals
    bm.normal_update()
    # Simple check: volume should be positive for outward-facing normals
    volume = bm.calc_volume()
    if volume < 0:
        issues.append("Inverted normals detected (negative volume)")

    # Check 5: Self-intersections (basic check)
    # Full self-intersection check is expensive, skip for now

    # Check 6: Minimum thickness (for FDM ~0.4mm, for resin ~0.3mm)
    dims = obj.dimensions
    min_dim = min(dims) * 1000  # Convert to mm
    if min_dim < 0.3:
        warnings.append(f"Minimum dimension is {min_dim:.2f}mm (may be too thin for printing)")

    # Statistics
    stats = {
        "vertices": len(bm.verts),
        "edges": len(bm.edges),
        "faces": len(bm.faces),
        "volume_mm3": abs(volume) * 1e9,  # m^3 to mm^3
        "dimensions_mm": {
            "x": dims.x * 1000,
            "y": dims.y * 1000,
            "z": dims.z * 1000,
        },
        "is_manifold": len(non_manifold) == 0,
        "is_printable": len(issues) == 0,
    }

    bm.free()

    return {
        "file": filepath,
        "stats": stats,
        "issues": issues,
        "warnings": warnings,
        "verdict": "PASS" if not issues else "FAIL",
    }


def main():
    if not args:
        print("Usage: blender --background --python validate-mesh.py -- <stl_file>")
        return

    result = validate_mesh(args[0])
    print(json.dumps(result, indent=2))


if __name__ == "__main__":
    main()

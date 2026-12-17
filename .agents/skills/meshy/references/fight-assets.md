# Fight asset rules for Meshy

## Contents

- Project constraints
- Approved references
- Budgets for Fight
- Asset pipelines
- Godot handoff and QA
- Provenance and licensing
- Open questions and updates

## Project constraints

- Game: **The Greatest Showdown**, a stylized 3D cartoon platform fighter in Godot 4.8 (GDScript).
- Authoritative play is a **60 Hz deterministic simulation** on the XY plane. Camera, audio and animation stay outside the simulation (`docs/adr/0005-separate-simulation-from-presentation.md`).
- Steam first, Xbox later. Budget for eight fighters and effects on one screen. Keep 4K display and console assumptions provisional until measured on target hardware.
- Check shared memory, texture size, draw calls, skinning and overdraw. Profile the whole scene with a representative camera.
- Visual direction from `docs/design-brief.md`: traveling stunt show staffed by creatures, robots and oddballs; exaggerated proportions, expressive faces, oversized hands/feet where appropriate, saturated colors, smooth polished surfaces, strong silhouettes readable on a crowded screen.
- The [first playable](../../../../docs/framework.md) pairs Ruckus and Granite Gus on the Stunt Rig. Two local slots are available. Eight-slot simulation tests cannot establish visual readability.
- Approved concepts live under `art/concepts/`. Do not overwrite them with generated output.

## Approved references

| Asset | Approved concept |
| --- | --- |
| Ruckus | `art/concepts/ruckus/a-rigger.png` - disgruntled raccoon stagehand, oversized stunt gloves |
| Granite Gus | `art/concepts/granite-gus/b-mountain.png` - gentle perfectionist stone strongman, enormous fists, tiny legs, striped singlet, championship belt |
| Max | `art/concepts/max/a-ringmaster.png` - towering showman, curled mustache, red tailcoat, gold microphone |
| The Stunt Rig | `art/concepts/stunt-rig/a-backstage.png` - backstage stunt-rig setting |

## Budgets for Fight

These are **playtest proposals**, not Meshy limits. Validate against the running Godot scene and actual target hardware; update this table when measured.

For the [first environment exercise](../../../../docs/framework.md#first-environment-art-test), try 200–2,000 triangles per prop and 1,000–5,000 per modular piece. The larger production candidates below are experiments for later profiling. Keep dense source meshes out of runtime scenes.

| Asset role | Starting runtime budget (playtest proposal) | Meshy route |
| --- | --- | --- |
| First-playable placeholder fighter | 2,000-5,000 tris | Meshy T2 or T2.5 Smart Topology + N1 2K; iterate fast |
| Production hero fighter (Xbox/4K target) | 20,000-35,000 tris; try 10k-15k quads (~20k-30k tris) for hand-rigged heroes | Meshy 7.5 High Detail + Add Low-Poly (More Faces for hero) + Meshy 7 PBR, OR Meshy T3 Preview Quad (10k-15k quads) textured with Meshy 7 / 6 Lite and hand-finished in Blender |
| Secondary/crowd fighter variant | 10,000-20,000 tris | T2.5/T3 lower target or decimated LOD/variant; 2K textures |
| Shared prop (springboard, bag, lever, bell) | 500-4,000 tris | T2.5 or T3 triangle + N1 2K for clean stylized; PBR where lighting needs it |
| Modular arena/environment piece | 1,000-8,000 tris | T2.5/T3 or 7.5 Add Low-Poly Fewer Faces for ornate pieces; shared atlases/materials |
| Hero texture set | 2K default; 4K for hero close-ups/cinematics | Meshy 7 PBR 2K/4K; 8K only for cinematic/marketing renders, not runtime |
| LODs | Manual chain (2-4 LODs for heroes) | No automatic LODs in Meshy; build LOD1 (~50-60%), LOD2 (~25%), LOD3 (~10%) in DCC/engine as a starting point and validate transitions |

Texture memory rough math (for planning, verify in engine):
- 4096x4096 RGBA8 uncompressed = 64 MiB per map; with mipmaps ~85 MiB.
- A 4-map uncompressed 4K PBR set ≈ 340 MiB per fighter. At 8 fighters that is ~2.7 GB uncompressed, so VRAM compression is mandatory.
- VRAM-compressed 4K with mips ≈ 21 MiB per BC7/BC5 map, ~11 MiB per BC1/BC4 map. A compressed 4K PBR fighter is roughly 60-85 MiB; 8 fighters ≈ 0.5-0.7 GB. A 2K set is roughly 1/4 of that (about 15-21 MiB per fighter; 8 fighters ≈ 0.12-0.17 GB).
- Conclusion: 4K textures for every fighter are feasible on Series X but unnecessary for stylized flat colors at TV distance; use 4K for hero/close-up assets or cinematic shots, 2K for most runtime fighters, and share/recolor palettes via shader or color masks so 8 palettes do not multiply texture memory by 8. Prefer packing metallic/roughness/AO where the Godot material supports it instead of shipping redundant maps.

Godot import/engine settings to validate:
- Import GLB with VRAM Compressed textures; desktop Godot supports S3TC/BC1-BC3 and BPTC/BC7 (`compress/high_quality` chooses BPTC; BC7 for SDR). Use BPTC/high-quality for hero albedo if quality needs it; lower-cost S3TC for secondary assets.
- Enable mipmaps for 3D textures; let normal maps use RGTC/BC5 compression (Godot's normal-map import detect/enable). Check normal-map green-channel convention; if lighting looks inverted, test the import normal-map invert option in Godot.
- Keep texture dimensions 2K/4K and avoid 8K runtime textures. Test on a 4K TV at couch distance and at 1080p/720p fallback; check aliasing on thin bright edges and saturated colors (consider MSAA/FSR/TAA settings in Godot).
- Watch material slots/draw calls per fighter; aim for 1-2 material slots per fighter where practical. Test 8 fighters plus props at the target frame rate; measure GPU frame time, VRAM/RAM and load times in Godot, then adjust budgets with evidence.

## Asset pipelines

### 1. First-playable placeholder fighters

Goal: prove silhouette readability and camera feel for Ruckus and Granite Gus; these are not final art.

1. Start a chat or Image to 3D with the approved concept image. For desktop app chat, attach the image and ask for a low-poly game-ready base.
2. Choose **Smart Topology**, **Meshy T2**, poly count roughly 3,000-5,000. Use T-pose/A-pose only if the placeholder will be rigged; otherwise the standing pose is fine for a static silhouette test.
3. Texture choice: skip texturing for fastest greybox, or apply **Meshy N1** with a simple reference image for readable color/silhouette blocking. N1 cannot take a text prompt and produces base color only.
4. Check silhouette from gameplay camera distance in Godot. Ruckus should read by gloves, ears, mask/tail and stagehand shape; Gus by giant fists, tiny legs, round stone mass, singlet stripes and belt.
5. Export GLB to the agreed staging path. Keep visual mesh separate from simulation collision/hurtboxes.
6. Label as placeholder; do not tune frame data around temporary mesh proportions.

### 2. Production fighters (Xbox Series X / 4K target)

1. **Build a proper model card / turnaround first.** Meshy's Character Turnaround Generator takes one full-body front view (plain background, relaxed A/T-pose) and produces Front/Left/Back/Right views or a PNG sheet/ZIP. The approved `a-rigger.png` is a dynamic 3/4 pose; create a clean neutral front A/T-pose reference matching the approved design before turnaround generation, then feed the 4 views (or sheet) into **Multi-view Image to 3D**. Verify back/side consistency; inconsistent views are worse than one clean image.
2. Choose the production route per asset:
   - **Detail-preserving runtime hero:** Meshy 7.5 High Detail (Standard for most, Ultra 2K if surface detail needs it) with **Add Low-Poly** More Faces. This yields a detailed source plus a runtime low-poly with clean UVs and baked normal map at roughly 2% of faces. Verify resulting face count and bake quality in wireframe/app.
   - **Hand-rig/edit-friendly hero:** Meshy T3 Preview **Quad** at 10k-15k quads (~20k-30k tris), textured with Meshy 7 or 6 Lite (not N1), downloaded FBX for Blender cleanup/rigging, then GLB exported from Blender for Godot. Check joint/face loops and deformation; T3 is a preview model and may need manual cleanup.
   - **Budget-stylized alternative:** T2.5 Smart Topology at 20k-30k tris + N1 2K if the clean cel-like color look fits and PBR/normal detail is not needed.
3. For deformation, quads are useful in the DCC; final runtime GLB is triangulated. If using Remesh rather than T3/Add Low-Poly, remember Unwrap UV converts quad topology to triangles and Remesh is unavailable for T2/split/T3 Preview.
4. Texture for a 4K living-room target: 2K PBR for most runtime fighters, 4K for hero close-ups/cinematics; use Meshy 7 PBR with Remove Lighting / clean base color so Godot stage lighting works. Test under real Godot lighting on a 4K display/profile; check normal-map direction and compression artifacts. Avoid 8K runtime sets.
5. Rig:
   - Standard humanoid proportions (for example Max) can use Meshy Humanoid auto-rig with T/A-pose and marker cleanup, exporting FBX/GLB with Mixamo or chosen skeleton template.
   - Ruckus and Granite Gus are nonstandard proportions. Expect Meshy auto-rigs to deform badly. Plan a Blender hand rig for tails, ears, face, oversized gloves/fists, belt and cloth. T3 Preview quads give better loops to start that hand rig; custom facial bones and tail physics are not Meshy features.
6. Animate: library Fighting/Walk/Run/Body/Dance/Daily clips can serve as placeholders or base layers. Fight move timing must be authored to the simulation's exact frame data. Author attacks/defense/recovery poses in Blender/Godot; ensure animations clearly communicate startup, active and recovery windows.
7. Build manual LODs for hero fighters (e.g., LOD1 ~50-60%, LOD2 ~25%, LOD3 ~10% triangles, validated on 4K TV), keep the same pivot/materials/skeleton, and measure in Godot with 8 fighters + props before raising budgets.
8. Export GLB (or FBX with textures kept together for DCC) and validate in Godot.

### 3. The Stunt Rig and props

1. Reference `art/concepts/stunt-rig/a-backstage.png`. Use the **Whitebox to Modular Scene** skill if helpful for a modular kit; or generate individual props with Image to 3D using cropped reference images.
2. Keep interactive props modular: springboard board/base, breakaway ledge sections, swinging padded bag, levers and scenery pieces should be separate meshes/nodes so Godot can animate, break, reset and collide with them. Smart Topology part segmentation or Auto Split can help create parts; Remesh does not work on split parts.
3. Budget tighter than Meshy PC maximums (see table). Focus on bold, readable shapes and clean materials rather than dense surface detail.
4. Texture with clean PBR/no baked lighting so the Godot stage light rig works; use shared materials where repeated pieces multiply.
5. Validate scale, pivot and contact points in Godot: springboard tilt pivot, ledges hanging points, bag swing pivot. Meshy export Resize/Origin Bottom can help if available on the paid plan, but verify in engine.

## Godot handoff and QA

- Prefer **GLB** for Godot 4: native import with embedded textures and animations.
- Keep exported downloads in an agreed staging folder until the integrator places them in the project. Avoid modifying `game/presentation/` or other agents' files without coordinating.
- Naming convention proposal (confirm with integrator before adopting project-wide): `chr_<fighter>_<variant>.glb`, `prop_<arena>_<piece>_<variant>.glb`, `env_<arena>_<piece>_<variant>.glb`, with `_lod1`, `_lod2` suffixes when added.
- Check every import in Godot under real stage lighting: materials/PBR maps present, textures not missing/white, animation clips present, scale and pivot correct, no obvious clipping/holes.
- Measure triangle count and texture memory in Godot; confirm whether target hardware still holds frame rate with multiple fighters/effects. On desktop/console import, use VRAM-compressed textures, mipmaps, BPTC/BC7 for hero albedo where quality matters, RGTC/BC5 for normal maps, and check normal-map green-channel convention.
- Keep runtime meshes distinct from high-poly sources/bakes; ship low-poly/triangle meshes to Godot, not Meshy 7.5's multi-million-face source.
- Do not use visual mesh as gameplay collision, hitbox or hurtbox. The simulation owns those shapes and timing.
- Record each delivered asset in the task notes: source reference, Meshy model/name/id, generation and post-processing settings, export format, intended path, known limitations, license/plan.
- Keep assets portable across PC/Xbox; Xbox packaging depends on future Godot console export and PORT-001; do not assume Godot 4.8 can export to Xbox today.

## Provenance and licensing

- Before sharing any asset check the current license, attribution, plan terms at generation time and distribution rights. Store evidence privately and include required notices with releases.
- Store third-party/generated asset records in the project's asset notes/manifest if one exists; otherwise report provenance to the integrator.

## Open questions and updates

- Exact desktop app controls for the model viewer/Assets page were not fully mapped at skill creation; update `references/lessons.md` and `references/app-workflow.md` once verified.
- Compare staged visuals with the current placeholder models in the playable scene. Wide-camera tests with eight rendered fighters remain outstanding.
- Record the project's final asset folder/naming convention here when the integrator sets it.
- Validate Xbox Series X budgets on real hardware/devkit when available; current numbers are playtest proposals from public specs and Meshy docs, not measured Fight performance. Godot console export/packaging remains deferred (PORT-001).
- For one approved production fighter, test turnaround references, multi-view and low-poly output if supported by the desktop app and within the asset budget. Verify results before applying the process across the roster.

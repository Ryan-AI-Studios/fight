# Meshy best practices reference

## Contents

- Prompting
- Generation methods and models
- Cost and plan notes
- Post-processing order
- Mesh budgets and topology
- Texturing and UV
- Rigging limits
- Animation limits
- Export and engine handoff
- Game-ready checklist and licensing
- Sources

This reference summarizes Meshy's official documentation and tutorials. Product limits, model names and prices change; when the app displays a different cost or option, trust the app panel and update this reference and lessons.

## Prompting

Effective prompt structure:

```text
[Subject] + [Material/Texture] + [Art Style] + [Technical Constraints]
```

- Put the most important silhouette details first. Longer is not always better.
- Stylized/cartoon: name the style and shape language ("round", "exaggerated proportions", "chibi", "flat-shaded cel"). For Fight use the approved cartoon style and showbiz materials.
- Game assets: choose **Smart Topology**, include `game-ready`, `clean edges`, `minimal geometry`, and avoid long lists of fine detail.
- Negative phrases work: `no text or labels`, `no background elements`, `without floating particles`.
- Avoid contradictions and empty adjectives ("stunning", "epic", "beautiful").
- Image-to-3D tip: single clear subject on simple background, at least 512 x 512, front or 3/4 view, full subject visible; evenly lit images avoid black patches. Turn on Image Enhancement for uneven lighting/busy background, or off for already clean high-quality input.

## Generation methods and models

| Method | Input | Best for |
| --- | --- | --- |
| Image to 3D | One image | Matching a clear concept/reference closely |
| Multi-view (inside Image to 3D, Meshy 7.5/7.1) | 2-4 images: Main/front + Left, Back, Right | Accurate backs and sides; paid plan needed, limited free tries; Meshy can generate missing views automatically; accepts a pre-composited turnaround sheet |
| Character Turnaround Generator (Meshy web tool) | One full-body front-facing image, plain background, A/T-pose preferred | Generating a 4-view model card (front, left, back, right) with a downloadable PNG sheet/ZIP; then Multi-view Image to 3D. Good for stylized characters; multi-view needs paid plan (limited free tries documented) |
| 3D Agent / Chats | Text, image, sketch, story or conversation | Exploring ideas, style-consistent batches, editing existing models, post-processing by request |
| AI image generation | Text prompt + optional references/styles | Creating 3D-ready concept images first |

### Choosing geometry + texture model

Meshy builds the mesh with a geometry model and paints it with a texture model. Pair them deliberately:

| Project need | Geometry model | Texture model | Why |
| --- | --- | --- | --- |
| Game character to rig and animate at a controlled face count | Meshy T2.5 Smart Topology | Meshy N1 | Clean triangle mesh at target polycount; clean stylized color with few seams |
| Many props / rapid drafts | Meshy T2 Smart Topology | Meshy N1 | ~2-4 seconds, parts kept separate |
| Character/prop that will be edited, subdivided or rigged in a DCC and needs quads | Meshy T3 Preview (Quad) | Meshy 7 or Meshy 6 Lite | Native quad edge loops; N1 converts quad mesh to triangles and is not allowed on quads |
| High-fidelity hero/detail plus a low-poly runtime mesh | Meshy 7.5 High Detail with **Add Low-Poly** | Meshy 7 PBR (then Retexture low-poly) | One run gives detailed source + low-poly with clean UVs and baked normal map |
| Detailed hero render / cinematic prop | Meshy 7.5 High Detail | Meshy 7 PBR | Highest surface detail and native 2K/4K/8K PBR maps |

### Smart Topology

- Meshy's game-oriented generation mode. Native part segmentation where supported.
- **Meshy T2.5** (default): **triangles only**, 100-30,000 faces (default 15,000); 15 credits; about 30 seconds. Recommended for game characters to rig/animate.
- **Meshy T2**: fastest; **triangles only**, 100-15,000 faces (default 4,000); 15 credits; about 2 seconds; parts kept separate.
- **Meshy T3 Preview**: native **quad** topology by default, or triangles with `topology: "triangle"`. Quad: 100-15,000 quads (default 7,500); Triangle: 100-30,000 faces (default 15,000); mesh-only ~10 seconds; 10 credits mesh (~20 with texture); built for characters/props to edit, rig or animate. Quads keep edge loops at joints, eyes/mouth. Quad models download as **FBX** (GLB only for triangle mode); Godot does not import FBX natively, so re-export GLB from Blender or use triangle mode for Godot. N1 is not supported on quad mesh; use Meshy 7 or Meshy 6 Lite. Remesh and UV Unwrap do not accept T3 Preview quad models. T3 is a preview model: inspect wireframe and expect occasional cleanup.
- Control the face count at generation time with **Poly Count** instead of generating dense and reducing later.
- Use High Detail / Meshy 7.5 when maximum surface detail matters and topology is not the constraint.

### Meshy 7.5 High Detail and Add Low-Poly

- High Detail default is **Meshy 7.5 - Flagship**; previous is Meshy 7.1. Meshy 7 is now primarily the PBR texture model (API v1 notes Meshy 7 geometry generation is being retired; check the app's current model list).
- High Detail produces dense meshes. Official docs example: Meshy 7.5 ~1.99M faces, 7.1 ~890k faces; 7.5 doesn't remesh by default and is 2-3x heavier than 7.1. Standard costs 20 credits; Ultra 2K/4K costs 25 credits (paid plans; Ultra 2K default on paid). Geometry resolution affects geometry only, not textures.
- **Add Low-Poly** (Meshy 7.5, +10 credits): one run returns the high-poly mesh plus a low-poly mesh at roughly **2% of the face count**, with clean UVs and a normal map baked from the raw high-poly geometry. Blog examples: 51-55x fewer faces while looking nearly identical; low-poly detail tiers: **More Faces** (~1% shape deviation, hero/close-up) vs **Fewer Faces** (~10% deviation, 3-4x fewer, background/tight budget). Docs conflict on which tier is default; check the app panel. Low-poly copy has **no color textures** until you Retexture it (keep its normal map; use Meshy 7 PBR; cannot combine Add Low-Poly with N1 or 6 Lite on a textured request per API docs).
- Low-poly copy limits: no Model Edit; Auto Split returns 400; Remesh creates new UVs/normal map; UV Unwrap removes normal map; retains original scale/origin. If low-poly fails, the high-poly succeeds and the 10 credits are refunded.
- For real-time games, ship the low-poly version; keep the high-poly source for baking/renders, not runtime.

### Image to 3D settings

- **Model type**: High Detail or Smart Topology (T2.5/T2/T3 Preview).
- **Pose**: A-Pose or T-Pose for rigged characters. T/A-pose is required for reliable humanoid rigging.
- **Multi-view**: up to 3 extra views (Left, Back, Right) plus Main/front; same object, same colors/pose, similar lighting. Inconsistent views are worse than one clean image. Can also accept a pre-composited turnaround sheet.
- **Resolution** (Meshy 7.5/7.1): Standard (20 credits), Ultra 2K/4K (25 credits, paid plans); affects geometry only. Meshy 7.5 can reach ~10M faces / ~490 MB at `4k` in API; overkill for normal game import.
- **Add Low-Poly** (Meshy 7.5): see section above; costs 10 more credits; Fewer/More faces.
- **Image Enhancement**: redraws/cleans input image; on by default, helps with uneven lighting or busy backgrounds; can change details and takes longer. Turn off for clean high-quality inputs.
- **Split**: separates model into parts at generation for some models; cannot combine with Texture; Remesh does not support split parts.
- **Texture**: textures as part of generation (not available with Meshy 6 Lite).

### Character turnaround / model card workflow

1. Start with a clean **full-body front view** facing the camera, plain background, one character, relaxed A/T-pose or straight neutral stance, no props overlapping the silhouette. For stylized characters, a clean silhouette matters more than tiny surface detail.
2. Use Meshy's **Character Turnaround Generator** (web tool) or the **Generate Multi-View** button in Image to 3D to create front, left, back, right views. Review consistency; fix the concept before 3D if the back/side drifts.
3. Feed the four views (or the single turnaround sheet) into **Multi-view Image to 3D**. Use High Detail (Meshy 7.5) for production hero; use Smart Topology for budget-first meshes. Smart Topology takes one image; T3/T2.5/T2 only read one main image, so multi-view geometry is a High Detail feature.
4. For texture, use **Multi-view Texture** with the same views (native 2K/4K/8K base color; PBR maps are not included in Multiview Texture per the upgrade article, so add PBR via Retexture/AI Texturing with Meshy 7 where needed). Multiview Texture carries over references from geometry automatically.
5. Verify back view, pattern alignment, logo/text orientation, and seam at sides before accepting. Note the approved Fight concept `a-rigger.png` is a dynamic 3/4 action pose, not a neutral front model sheet; for production turnarounds, create/approve a neutral front A/T-pose reference that preserves Ruckus's design first.

### 3D Agent / chat

- Available on all plans including Free; asks for approval before spending credits by default.
- It can brainstorm, generate concept variations, keep art direction across batches, and post-process models by request (retexture, remesh, split, repair, rig, animate).
- For style-consistent asset sets: state one clear visual direction, ask for batches of concepts, select favorites, request variations, then convert selected concepts to 3D. Converting 2D concept to 3D adds variation; use Image to 3D with the concept image when close matching matters.

## Cost and plan notes

These were the doc-stated costs at the time of research. Always read the panel's displayed cost before confirming.

| Action | Cost / limit |
| --- | --- |
| Smart Topology T2.5 or T2 generation | 15 credits |
| Smart Topology T3 Preview mesh (or ~20 with texture) | 10 credits |
| High Detail Standard / Ultra | 20 / 25 credits |
| Add Low-Poly (Meshy 7.5) | +10 credits |
| AI Texturing | 10 credits, 15 at 8K |
| Unwrap UV | 5 credits |
| Remesh | Free; ~1 minute |
| Animation library preset | Free |
| Text to Motion | Costs credits |
| Free plan Remesh targets | Only 10K; other targets need paid |
| Free plan textures | 2K; 4K/8K need paid; 8K only Meshy 7 Flagship |
| Resize on download | Paid plan |
| Multi-view | Paid plan (limited free tries documented) |
| Output rights | Verify the applicable terms at creation time, input rights, usage restrictions and any required notices before distribution. Retain evidence privately. |

## Post-processing order

When several steps are needed:

```text
Remesh -> Unwrap UV -> AI Texturing -> Rigging -> Animate -> Export
```

- While exploring concepts, do not remesh every draft. Remesh only the final candidate.
- Remesh saves a separate model and keeps the original.
- If a model already has a good face count and topology, skip Remesh.

## Mesh budgets and topology

Meshy's game-assets budget table (typical targets):

| Platform | Character | Prop | Environment |
| --- | --- | --- | --- |
| Mobile casual | 3,000-5,000 | 500-2,000 | 1,000-5,000 |
| Mobile AAA | 10,000-20,000 | 2,000-5,000 | 5,000-15,000 |
| PC or console | 20,000-50,000 | 5,000-15,000 | 10,000-50,000 |
| VR | 10,000-30,000 | 2,000-8,000 | 5,000-20,000 |

Other Meshy guidance gives tighter working numbers: mobile hero character 1,000-3,000 tris; PC/console hero 10,000-50,000; PC/console environment prop 500-5,000; around 4,000 as a comfortable default for gameplay assets; Smart Topology range 100-30,000 faces.

Remesh tradeoffs:

- Under 5,000 faces: mobile AR/casual, noticeable detail loss.
- 5,000-20,000: mobile/web, minor loss.
- 20,000-50,000: PC/console, minimal loss.
- Over 50,000: high-quality renders; over 100,000 film/cinematic.
- **Quad** topology: evenly spaced faces, easier to edit, less detail at a given count; recommended for characters/cloth that bend.
- **Triangle** topology: more detail at a given count, suits game engines, harder to edit.
- Remesh unavailable for Meshy T2 models and split parts. It may produce holes if original has non-manifold edges; raise face count or repair original.
- Smart Topology output is triangles only. Note that Unwrap UV converts quad topology to triangles.

For Fight's 8-player target, use much leaner budgets than Meshy's maximum PC ranges; see `references/fight-assets.md`.

## Texturing and UV

- **Meshy N1**: default texture model for Smart Topology; stylized/low-poly color painted directly on model; fewer seams and almost no view misalignment; 2K base color only; no PBR, no 4K/8K, no text prompt; works from reference images. About 20 seconds on a T2 model; 10 credits; all plans.
- **Meshy 7 - Flagship**: maximum detail and sharpness, PBR maps, removes baked lighting automatically; about 2-3 minutes; 2K/4K/8K.
- **Meshy 6**: about a minute; **Remove Lighting** available at 2K/4K to strip baked shadows/highlights; good for PBR pipelines.
- **Meshy 6 Lite**: fastest (~30 seconds), always 2K.
- **Generate PBR Maps**: adds metallic, roughness and normal maps to base color.
- **Remove Lighting**: removes baked highlights/shadows so the asset responds correctly to engine lighting. Meshy 7 Flagship does this automatically; Meshy 6 exposes the toggle. Baked lighting doubles shadows in engine and is a common AI-asset giveaway.
- PBR pass conditions: base color has no baked shadows/highlights; channel set matches shader; texel density consistent; overlaps only hidden surfaces.
- Visible seams/distortion usually mean poor UVs: run Unwrap UV then AI Texturing again. Texture Edit fixes a localized region without regenerating the whole texture. For hand painting, export with UVs and work in a DCC tool.
- Model over 8 million faces refuses texturing and prompts Remesh.

## Rigging limits

- Supported: humanoid (two arms, two legs) with markers; quadruped dog; Smart Rig (Beta) for other creatures, robots or props.
- Requirements: T-pose or A-pose with clear gap between limbs and body; files `.fbx`, `.obj`, `.stl`, `.gltf`, `.glb` up to 100 MB if uploading external; over 300,000 faces must be Remeshed first.
- Humanoid markers: chin, shoulders, elbows, wrists, groin, knees, ankles; Symmetry mirrors moved markers.
- Rigging includes Rotate, Offset (humanoid only), Height in meters, and skeleton template on download (Mixamo default for humanoid).
- Humanoid rigs come with walking/running base animations; quadruped with walking. More motions come from Animation library.
- Smart Rig (Beta): no markers, cannot use animation library, downloads as GLB only.
- Not supported: custom skeleton needs such as facial bones or tail physics; use Blender/Maya.
- Troubleshooting: markers outside model -> Re-rig; bones misplaced -> regenerate in T/A-pose; mesh self-clipping -> Remesh to clean topology then rig; limbs deform badly -> proportions too far from standard human body; needs custom rig or closer proportions.

## Animation limits

- 600+ presets for humanoids, categories: Walk & Run, Daily Actions, Dancing, Fighting, Body Movements.
- Adding presets costs no credits. Text to Motion costs credits and is humanoid-only.
- Four-legged characters come with a walking animation; library/Text to Motion are for humanoids.
- Export animated model as FBX, GLB or USDZ; choose Current or All Added motions; humanoid skeleton template (Mixamo default).
- For motions beyond the library: export rigged FBX, animate in Blender/Maya, or retarget Mixamo clips. Detailed cinematic animation with facial expressions requires Maya/Blender.

## Export and engine handoff

- Formats: GLB, FBX, OBJ, USDZ, STL, BLEND, 3MF, DXF. Animated models export FBX, GLB or USDZ.
- **Godot**: GLB is recommended; Godot 4 imports GLB natively with materials and animations, textures embedded in one file. FBX/OBJ use separate texture files that must stay together.
- **Unity / Unreal**: FBX is the common native choice; keeps rig/skeleton. GLB also works in various pipelines.
- **Web/Three.js**: GLB.
- Download settings: optional **Resize** (paid) set Height, unit and Origin Bottom/Center. For animation choose Current/All Added and skeleton template.
- Godot plugin: official Meshy Godot plugin adds a Meshy tab; install zip into `res://addons/meshy-godot-plugin`, enable under Project Settings -> Plugins. Bridge transfers require Pro plan or higher. GLB download and manual import need no plugin.
- Desktop app Extensions page lists game engines under a Game engines tab (Unity, Unreal, Godot, Roblox Studio); it asks before acting in external apps.
- LODs are **not automatic**: build reduced meshes in DCC or engine (Unity LOD Group, Unreal LOD generation, or Godot import/LOD workflow).
- Pivots/orientation: pivot at logical contact point (usually base for grounded assets), consistent forward axis across the kit, uniform positive scale (ideally 1), zeroed transforms.
- Naming/materials: use one naming convention across meshes, materials and textures; keep texture names derived from mesh names; fewer material slots per asset means fewer draw calls where possible.
- Floating geometry/broken faces: regenerate with a simpler focused prompt, or clean in Blender (Merge by Distance, Fill Holes).

## Game-ready checklist and licensing

Five-point acceptance check:

1. Polycount matches asset role and target platform, audited in engine/DCC.
2. Clean topology suitable for deformation if animated.
3. Non-overlapping UVs on visible surfaces.
4. Complete PBR texture set matching target shader.
5. Engine-compatible format (GLB/FBX/OBJ per pipeline).

Do not treat a downloaded generated mesh as game-ready until it clears the checks, including manual LOD, pivot/scale/axis and naming work.

Follow the [asset provenance checks](fight-assets.md#provenance-and-licensing) and the project [release obligations](../../../../docs/development.md#release-obligations).

## Sources

- [Game assets workflow](https://docs.meshy.ai/en/webapp/guides/use-cases/game-assets)
- [Prompting best practices](https://docs.meshy.ai/en/webapp/guides/prompting)
- [Choose a generation method](https://docs.meshy.ai/en/webapp/guides/choosing/generation-method)
- [Choose a post-processing step](https://docs.meshy.ai/en/webapp/guides/choosing/post-processing)
- [Image to 3D](https://docs.meshy.ai/en/webapp/image-to-3d)
- [AI image generation](https://docs.meshy.ai/en/webapp/guides/image/ai-image-generation)
- [AI Texturing](https://docs.meshy.ai/en/webapp/guides/3d-model/ai-texturing)
- [Remesh](https://docs.meshy.ai/en/webapp/guides/3d-model/remesh)
- [Unwrap UV](https://docs.meshy.ai/en/webapp/guides/3d-model/unwrap-uv)
- [Rigging](https://docs.meshy.ai/en/webapp/guides/3d-model/rigging)
- [Animation](https://docs.meshy.ai/en/webapp/guides/animate)
- [Export and file formats](https://docs.meshy.ai/en/webapp/guides/platform/export-formats)
- [3D Agent](https://docs.meshy.ai/en/webapp/3d-agent)
- [Meshy for Godot](https://docs.meshy.ai/en/webapp/plugins/godot/introduction)
- [Models guide: geometry/texture pairings, Add Low-Poly, T3 Preview](https://docs.meshy.ai/en/api/models)
- [Meshy 7.5 launch: Add Low-Poly and UV quality](https://www.meshy.ai/blog/meshy-7-5-launch)
- [Meshy T3 Preview: native quad topology](https://meshy.ai/blog/meshy-t3-preview)
- [How to make low-poly characters with T3 Preview](https://meshy.ai/tutorials/meshy-t3-preview-low-poly-character)
- [Character Turnaround Generator](https://www.meshy.ai/3d-tools/character-turnaround-generator)
- [Multi-view best practices](https://help.meshy.ai/en/articles/16102789-meshy-multi-view-best-practices-angles-and-images)
- [Multiview upgrade](https://meshy.ai/blog/multiview-upgrade)
- [Meshy Agent Desktop App guide](https://www.meshy.ai/tutorials/meshy-3d-agent-guide)
- [How to generate game-ready 3D models](https://meshy.ai/tutorials/ai-game-dev-workflow-learning-path) / [game-ready guide](https://meshy.ai/tutorials/generate-game-ready-3d-models)
- [What makes an AI model game-ready](https://meshy.ai/topics/ai-3d-basics/what-makes-an-ai-model-game-ready)
- [Are AI-generated assets production ready](https://meshy.ai/topics/ai-3d-in-practice/ai-game-assets-production-ready)

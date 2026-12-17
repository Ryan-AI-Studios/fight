# Meshy desktop app workflow with Hands

## Contents

- Installed app shape
- Hands interaction loop
- Finding controls when the layout differs from docs
- Desktop app sidebar and skills
- Generation and post-processing controls
- Download and verification
- Safe operation and credits

## Installed app shape

The installed Meshy app is the **Meshy Agent Desktop App**, an Electron-style window with class `Chrome_WidgetWin_1`. In Hands observations it reports `chrome_exe: false` and `chrome_walk: false`, so Chrome page fusion is unavailable. Use `uia:` / `sref1:u...` refs and the observe sidecar page text, not `chr:` IDs.

Observed sidebar labels on the installed build:

- **Chats**
- **Games**
- **Assets**
- **Community**
- **Printers**
- **Skills**
- **Extensions**
- Account area: **My channel**, **Invite friends**, **Notifications**, **Credits**, account status.

The app's sidebar may be collapsed to icons with accessible labels. Re-observe after opening, and do not assume the desktop app uses the same labels as the web workspace docs (`Model`, `Image`, `Animate`, `Agent`). Use the desktop labels below first and fall back to a chat request if a direct panel is not visible.

## Hands interaction loop

Use the configured Hands MCP tools, not the `hands.exe` shell CLI. In OpenCode Code Mode they are `tools.hands.*`; in another harness use the equivalent native Hands MCP tools (`observe`, `activate`, `click`, `type`, `key`, `scroll`, `wait_settle`, `uia_action`).

1. **Find the window**

   ```text
   observe({scope: "desktop"})
   ```

   Look for the `Meshy` window and record its `hwnd`, `pid` and state. If it is minimized, observations return no content.

2. **Activate and observe**

   ```text
   activate({window: "hwnd:<hwnd>"})
   observe({window: "hwnd:<hwnd>"})
   ```

   Check `foregrounded: true` before acting. If activation is refused because the desk lease is frozen, stop and wait for idle input.

3. **Read the sidecar for full detail**

   `observe` returns compact `elements` (often capped around 16) and an `observe_path`. Read that JSON file for `extract.main_text`, all `elements`, `windows`, and `screenshot_path`. Open the PNG when visual layout matters. For Electron content, `extract.main_text` often contains the whole visible page text that UIA does not expose as separate controls.

4. **Act using fresh references**

   - Click: pass a fresh observe `ref` as `element_id`:

     ```text
     click({element_id: "sref1:u..."})
     ```

     Passing only `{ref: ...}` failed with `exactly one of --element-id, --grid, or --x/--y is required`.
   - Other actions: `type`, `key`, `scroll`, `wait_settle`, `uia_action` (for UIA invoke/toggle/expand/select/set-value where supported). `uia_action` is useful for semantic controls but may not work on web content inside Electron; verify the effect.
   - Re-observe after navigation, tab changes, dialogs or chat updates. Snapshot refs are stale-safe only while their binding stays current; a new observe may retire earlier refs.

5. **Handle a frozen desk lease**

   Physical mouse/keyboard input or Pause/Break freezes Hands injection. A call may return `frozen: true` with a message such as `desk lease frozen (physical input or Pause/Break)`. Do not spam retries or click around the block. Yield, wait for the owner to leave input idle, then retry once. Verified on this machine: waiting about 10 seconds with the mouse/keyboard idle let `activate` succeed. If still frozen, tell the owner.

6. **Verify the effect**

   `ok: true` means input or a UIA pattern was delivered. It does not prove Meshy accepted a prompt, started a job, or saved a file. Re-observe or inspect the downloaded file.

## Finding controls when the layout differs from docs

The public Meshy docs describe the web workspace. The installed desktop app wraps generation in Chats and Skills and may move controls. When a documented button is not visible:

- Use the sidebar **Chats** input and ask the agent in plain language to do the step (for example: "remesh this model to 8,000 faces with quad topology", "export this character as GLB").
- Check **Assets** and open the model to look for the viewer toolbar. Re-observe and read the sidecar text before clicking by coordinates.
- In **Skills**, install only the skill the task needs. Installing changes app state; note which skill was installed.
- Do not use Meshy CLI, API keys or third-party scripts to bypass a missing app control. Ask the owner if the app cannot reach the required step.

## Verified desktop generation flow

This path was run end to end on the installed app for a Ruckus placeholder.

1. Open **Chats** and click **New chat**.
2. Click **Add attachments** -> **Upload files**. A native Windows **Open** dialog (`class #32770`) appears.
3. In that dialog focus the **File name** combo box, press `ctrl+a`, `type` the full image path, then `key enter`. The image appears as a removable thumbnail in the message box.
4. Click the **Message** edit, `type` the asset brief, then send.
   - Meshy's **Send** button is classified by Hands' confirm fence as `messages` on domain `unknown`. `click` is refused with `fence_requires_confirm`.
   - Use `confirm({session_id: "<id>", domain: "unknown", category: "messages", mode: "once"})` and retry `click` with the same `session_id`. Confirm only the message the owner authorized.
5. The agent replies, shows a plan/task list, and displays an approval card before paid generation. Example card fields:
   - **Image to 3D** or edit/remesh/animate action
   - target filename (`ruckus.glb`), reference image thumbnail
   - **Pose** (A-Pose), **Model** (Meshy T2.5 low-poly), **Texture** (Meshy N1 or Default), **Face count** (e.g. 4000), **PBR materials** on/off
   - estimated credits (e.g. 15) and buttons **Deny**, **Approve and don't ask again in this project**, **Approve**
6. Compare the requested asset, settings, filename and cost with the authorized brief. Choose **Approve** once only if they match and fit the approved budget. Wait for the completion message or the model in **Assets**.
7. If the agent asks **Run a step in this project** (for example to check whether a Godot command is available), choose **Deny** and then **Confirm denial** unless the owner authorized shell commands. Keep app-only generation separate from project tooling.
8. Open **Assets** -> **Local** -> **Models** to see generated files. Click a model card to open the viewer. The info panel shows **Topology**, **Faces**, **Vertices** and the model renders with the viewer toolbar.
9. Use **More actions** → **Show in Explorer** on the selected model to find its project directory. Verify the expected filename and copy the GLB to the agreed staging folder.
10. Verify the GLB file with a read-only check (size, glTF magic/version, mesh/material/image/animation counts, triangle count) before reporting done.

### Observed practice results

- Iteration 1: Ruckus from `art/concepts/ruckus/a-rigger.png`, T2.5 low-poly, Pose A-Pose, Texture Meshy N1, face count 4000 -> `ruckus.glb`: Triangle topology, 4,206 faces, 3,849 vertices, 3.65 MB, 1 mesh, 1 material, 1 embedded PNG texture, no rig or animations, clean standing "A-ish" pose with strong silhouette and readable orange gloves, bandana, overalls, shoes, and raccoon face. Tail is partly hidden behind the body from the front.
- Iteration 2: Ruckus from `art/concepts/ruckus/b-daredevil.png`, T2.5 low-poly, Pose A-Pose, default texture, face count 4000 -> `ruckus-daredevil-low-poly.glb`: 4,204 faces, 3,432 vertices, 7.29 MB, 3 embedded images, no rig or animations. It reads as a red/cream stunt-suit variant but the tail is much less readable and gloves/shoes are less iconic than iteration 1.
- Iteration 3 (streamlined): Granite Gus from `art/concepts/granite-gus/b-mountain.png` with the first-message settings/filename/no-shell prompt -> `gus_iter1_b-mountain_T2.5_N1.glb`: T2.5 low-poly, A-Pose, N1, 4,202 tris / 3,760 verts / 3.70 MB / 1 embedded PNG texture, no rig. Approval card matched the requested filename/settings and no shell/Godot prompt appeared. It reads clearly as Gus: huge stone fists, tiny legs, striped singlet, gold belt, stony mustache/face.
- In practice, a generation estimate excluded some chat activity. Check actual usage privately after each operation. Keep balances and screenshots out of Git.

### Hands batching (combined move/click and dependent steps)

- `click({element_id: ...})` already moves the pointer and clicks; for ordinary buttons and links do not call a separate mouse-move/hover first. Use `hover` only when a UI actually requires hover to reveal a control.
- Prefer chaining dependent Hands calls inside one tool script over one tool call per UI step. Verified chains:
  - Attach image: `click(Add attachments)` -> `click(Upload files)` -> wait for Open dialog -> `click(File name combo)` -> `key(ctrl+a)` -> `type(full path)` -> `key(enter)` -> `observe`.
  - Send a fenced message: `confirm({session_id, domain:"unknown", category:"messages", mode:"once"})` -> `click({session_id, element_id: "<Send ref>"})` -> `wait_settle` -> `observe`.
  - Activate then observe/click a fresh window in one call, checking `foregrounded` before acting.
- Keep the same `session_id` across confirm and click. Re-observe after navigation or if a call reports a stale/ambiguous binding; do not batch across a navigation/loading boundary. `sequence` is documented for up to 8 allowlisted steps, but was not needed for these verified chains and was not tested here.

### Speed and streamlining (learned in practice)

- Put the desired settings, unique output filename and constraints in the first chat message: e.g. "Use Meshy T2.5 low-poly, Pose A-Pose, Texture Meshy N1, Face count 4000, filename `ruckus_iter1_a-rigger.glb`. Generate directly from the attached image; do not run shell or Godot commands; verify face count and topology from the app's model info." This avoids a concept-image pause, default-texture surprises and the unrelated "Run a step in this project" prompt.
- Use **Meshy T2** for fast silhouette/vibe passes (about 2 seconds vs T2.5 about 30+ seconds; both 15 credits per generation) and **T2.5 + N1** for the chosen placeholder. Verify actual face count; 4,000 requested produced ~4,200 faces.
- Choose **Texture Meshy N1** explicitly for clean stylized placeholder color: in practice it gave 1 embedded texture / 3.65 MB vs default texture at 3 embedded images / 7.29 MB, with the N1 version looking closer to the approved cartoon concept.
- For silhouette tests, name the shape features that must read from the front camera: e.g. "huge striped tail curled visibly out to the side, oversized orange gloves bigger than head." The Ruckus concept's tail ended up mostly hidden behind the body in the first pass, weakening the front silhouette.
- Compare only approved-style references for the canonical asset; the alternate `b-daredevil` concept produced a clean standing model but lost Ruckus's iconic tail and oversized gloves. Use alternates for reference/vibe exploration, not as the production identity.
- If the project folder is already known, match the unique filename and selected model before copying it. When multiple exports exist, use **Show in Explorer** for the selected asset. Avoid choosing by modification time alone.
- Batch `confirm` + `click` in one tool script using the same `session_id`; avoid separate round trips per action. For repeating UI clicks, consider Hands `sequence` only when elements/coordinates are stable.
- Track the credit balance before and after each iteration. Agent chat replies can also consume credits beyond the generation estimate; avoid unnecessary chat turns and stop when the owner says enough. If a file dialog is open when stopping, mention it so the owner can close it.
- Leave the app on the **Assets** detail view of the chosen model so the owner can inspect it; do not click "Approve and don't ask again" unless the owner explicitly asked for an unattended batch.

## Desktop app sidebar and skills

- **Skills** is the marketplace/methods page. Use the **Game Development** filter when present. Observed relevant skills:
  - `3D Fighting Game · Yunque Duel`: genre reference/method for a fighting-game batch. Do not let it replace Fight's Godot project; use it for asset exploration or method only.
  - `Low-Poly Cartoon Buddy`: stylized character workflow.
  - `Whitebox to Modular Scene`: modular scene/prop workflow for Stunt Rig pieces.
  - `Stylized Foliage`, `Game VFX`, `Game Audio`: arena dressing and presentation later.
  - `Voxel Destruction Budget`: possible reference for breakaway props.
- To use a skill: install it with the card's `+`/Install control, open **Chats**, type `/` and choose it from the picker, attach reference images, then send the request.
- **Extensions** has a **Game engines** tab for Unity, Unreal Engine, Godot and Roblox Studio, plus DCC/slicer extensions. Connecting an extension lets Meshy act in another app and asks before acting. Connect Godot only when the task needs the direct bridge; GLB download and manual Godot import work without it.
- **Games** is for Meshy-hosted shareable games. Fight is built in this Godot repository; do not publish or create a separate game there unless the owner explicitly asks.

## Generation and post-processing controls

The labels below are the documented web workspace controls. Confirm the matching control in the desktop app via observe; if it is absent, ask the chat agent to run the operation.

### Image to 3D

1. Open the model workspace and the **Image to 3D** tab.
2. Choose model type: **Smart Topology** (game-optimized; T2.5 default or T2 fastest) or **High Detail** (Meshy 7.5 or 7.1).
3. Upload PNG/JPG/JPEG/WEBP up to 20 MB, at least 512 x 512, one clear subject on a simple background.
4. Set generation options as needed: **Pose** A-Pose/T-Pose for rigging, **Multi-view** for side/back views, **Poly Count** for T2/T2.5, **Image Enhancement** on for busy/uneven images, **Texture** on/off, **Resolution** and **Add Low-Poly** on Meshy 7.5 where available.
5. Click **Generate**. Read the displayed time and credit cost before confirming.
6. Rotate the model in the viewer and check silhouette and details from front, side, back and three-quarter views.

### 3D Agent / Chats

- Use for exploration, style-consistent batches, or editing an existing model. The agent suggests directions, can generate concept images in batches, and can remesh/retexture/split/repair/rig/animate models on request.
- It usually pauses for approval before a paid action. Fix the concept image in chat before approving 3D; changing the concept before 3D is cheaper than fixing a finished model.
- Useful phrasings: "Show me 6 variations of this idea", "Keep the same art direction as the first batch", "I like the shape from concept 2 and the colors from concept 5", "Turn concept 3 into a 3D model at about 4,000 triangles", "Remesh this model for game use and rig it in a T-pose".

### AI image generation

- For a new concept, generate a 3D-ready image first: front or 3/4 view, white/clean background, one complete subject, whole body visible. Use **Multi-view** for consistent front/side/back and **Pose** A-Pose/T-Pose when the image will be rigged. Then send it through Image to 3D.

### Remesh

1. Select the model in the generation/asset list.
2. Viewer toolbar -> **Remesh** (if a menu opens, select **Remesh**).
3. Choose **Target Polycount**: Fixed (3K, 10K, 30K, 100K or Custom 100-300,000; Free exposes only 10K) or Adaptive (Low/Medium/High/Ultra).
4. Choose **Topology**: Quad for bending/deformation and hand editing, Triangle for detail/engine budgets.
5. Click **Confirm**. The panel shows time and credit cost; Remesh is free and takes about a minute. It saves a separate model and keeps the original.
6. Compare the remeshed model with the original for lost details or holes.

Remesh is unavailable for Meshy T2 models and split parts. Remesh before splitting, and remesh final models before UV/texturing/rigging.

### Unwrap UV

1. Viewer toolbar -> **Remesh -> Unwrap UV** (or **Unwrap UV** directly if Remesh is unavailable).
2. Click **Confirm**; it costs 5 credits and saves a separate model.
3. Optional: **View UV**, turn on **3D Seams** and **UV Checker** to inspect seams and stretching.
4. Note: if the model has quad topology, Unwrap UV converts it to triangle topology. If you need quads for deformation, plan UV work in Blender instead.

### AI Texturing

1. Select the model -> **Texture** (or **Retexture** if already textured).
2. Choose **Text Input** (material prompt up to 800 chars) or **Image Input** (reference image up to 20 MB; Multi-view available with Meshy 7 Flagship).
3. Choose model when the panel shows a list:
   - **Meshy N1**: stylized/low-poly game color, direct on model, fewer seams, **2K base color only**, no PBR/4K/8K/text prompt, works from reference images. Costs 10 credits.
   - **Meshy 7 - Flagship**: most detail and PBR maps, removes baked lighting; about 2-3 minutes.
   - **Meshy 6** or **Meshy 6 Lite**: faster; Meshy 6 has **Remove Lighting** at 2K/4K. 6 Lite is fastest and always 2K.
4. Turn on **Generate PBR Maps** when the engine shader expects metallic, roughness and normal maps.
5. Choose **Texture Resolution** 2K/4K/8K where offered. Texturing costs 10 credits, or 15 at 8K; 4K/8K need a paid plan and 8K needs Meshy 7 Flagship.
6. Turn on **Remove Lighting** if using Meshy 6, to strip baked highlights/shadows from base color.
7. Click **Texture**, then inspect under PBR preview with different HDRI lighting.

If seams remain, run Unwrap UV and texture again. For a localized patch, use Texture Edit instead of regenerating the whole texture.

### Rigging and animation

1. Left sidebar **Animate** (or chat request) -> select a character model. T-pose/A-pose gives the best rig.
2. Viewer toolbar -> **Rig**. Choose **Humanoid**, **Quadruped Dog**, or **Smart Rig (Beta)** (other creatures/robots/props).
3. Click **Next**. Use Rotate, Offset and Height to center, face front and set real-world height.
4. Click **Next**. Drag each humanoid marker to the matching joint: chin, shoulders, elbows, wrists, groin, knees, ankles. Keep **Symmetry** on unless the body is intentionally asymmetric.
5. Click **Confirm** (Free/Starter labels it **Generate**). Models over 300,000 faces must be Remeshed first.
6. In **Library**, search motions or open **Category** -> Walk & Run, Daily Actions, Dancing, Fighting, Body Movements. Click **Add** on a preset (presets cost no credits). **Text to Motion** creates a custom motion for credits and is humanoid-only.
7. Smart Rig models cannot use the animation library and download as GLB only. Custom facial bones and tail physics require Blender/Maya.

## Download and verification

1. Viewer toolbar -> **Download**.
2. In **Download Settings**:
   - **Format**: GLB for Godot/web (textures embedded); FBX for Unity/Unreal/DCC handoff (keep texture files together); OBJ/USDZ/STL/etc. as needed.
   - **Resize** (paid): set Height/unit and Origin Bottom/Center when real-world scale and ground contact matter.
   - For rigged/animated models: choose **Animation** Current or All Added and a **Skeleton template** such as Mixamo when offered.
3. Click **Download** and verify the file exists in the download/staging folder. Check it opens (glTF header/JSON or Godot import) before reporting done.
4. Keep source model and exports traceable: record the Meshy model name/id, prompt/settings, source reference images, license/plan and target engine path in your task notes or asset manifest.

## Safe operation and credits

- Check the cost before chatting or requesting an operation. Use only the allowance approved for this brief. Purchases, plan changes and sharing require explicit authorization.
- The confirm fence in Hands gates irreversible or money-related clicks. Do not bypass it. Use `confirm` only for actions the owner explicitly authorized.
- Never write credentials, cookies, tokens or account screenshots into the repo or shared logs.

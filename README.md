# nichron_wan22_runpod

One-click-ish RunPod template for **WAN 2.2 Image→Video** in ComfyUI.

## Files
- `workflows/image_to_video_wan22_XP.json` – your working workflow
- `models.txt` – direct URLs for UNET, VAE, and UM‑T5 (text) (CLIP‑Vision via repo snapshot)
- `runpod_start_wan22.sh` – paste this into RunPod Template → Start Script

## How to use
1. Create a new GitHub repo (public or private) and upload these files.
2. In RunPod, create a **Pod Template** (CUDA Ubuntu image).
3. Paste the contents of `runpod_start_wan22.sh` into **Start Script**.
4. Set **Environment Variables** (Template → Advanced):
   - `GIT_REPO` = your repo URL
   - optional: `HF_REPO_CLIPVISION=laion/CLIP-ViT-H-14-laion2B-s32B-b79K`
   - optional: `HF_TOKEN` if you need it
5. Save Template, **Launch Pod**, open port 8188 in the UI, and load the workflow in ComfyUI.

> Stateless by default: no Network Volume needed. For faster boots later, attach a volume to cache models.

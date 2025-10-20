#!/usr/bin/env bash
set -euxo pipefail

: "${GIT_REPO:=https://github.com/you/nichron_wan22_runpod.git}"
: "${PORT:=8188}"
: "${HF_TOKEN:=}"
: "${HF_REPO_CLIPVISION:=laion/CLIP-ViT-H-14-laion2B-s32B-b79K}"

apt-get update -y
apt-get install -y git git-lfs python3-venv aria2 curl
git lfs install

cd /workspace
[ -d nichron_wan22_runpod ] || git clone "$GIT_REPO" nichron_wan22_runpod || true

[ -d ComfyUI ] || git clone https://github.com/comfyanonymous/ComfyUI.git
cd ComfyUI
[ -d venv ] || python3 -m venv venv
source venv/bin/activate
pip install --upgrade pip wheel
pip install -r requirements.txt

# Required custom nodes
[ -d custom_nodes/ComfyUI-WanVideoWrapper ] || git clone https://github.com/kijai/ComfyUI-WanVideoWrapper custom_nodes/ComfyUI-WanVideoWrapper
pip install -r custom_nodes/ComfyUI-WanVideoWrapper/requirements.txt || true
[ -d custom_nodes/ComfyMath ] || git clone https://github.com/evanspearman/ComfyMath custom_nodes/ComfyMath

# Models
BASE="/workspace/ComfyUI/models"
mkdir -p "$BASE/checkpoints" "$BASE/vae" "$BASE/clip" "$BASE/unet" "$BASE/loras" "$BASE/ipadapter" "$BASE/clip_vision"

download(){ aria2c -x16 -s16 -k1M -d "$2" "$1"; }

# Direct URLs
download "https://huggingface.co/Kijai/WanVideo_comfy_fp8_scaled/resolve/main/Wan22Animate/Wan2_2-Animate-14B_fp8_e4m3fn_scaled_KJ.safetensors" "$BASE/unet"
download "https://huggingface.co/Comfy-Org/Wan_2.2_ComfyUI_Repackaged/resolve/main/split_files/vae/wan_2.1_vae.safetensors" "$BASE/vae"
download "https://huggingface.co/Comfy-Org/Wan_2.1_ComfyUI_repackaged/resolve/main/split_files/text_encoders/umt5_xxl_fp8_e4m3fn_scaled.safetensors" "$BASE/clip"

# Optional: CLIP-Vision snapshot
if [ -n "${HF_REPO_CLIPVISION}" ]; then
  pip install -U "huggingface_hub[cli]"
  export HF_TOKEN
  python - <<'PY'
import os
from huggingface_hub import snapshot_download
repo = os.environ.get("HF_REPO_CLIPVISION")
dst  = "/workspace/ComfyUI/models/clip_vision"
os.makedirs(dst, exist_ok=True)
snapshot_download(repo_id=repo, local_dir=dst, local_dir_use_symlinks=False, resume_download=True, token=os.environ.get("HF_TOKEN") or None)
print("HF snapshot complete:", repo, "->", dst)
PY
fi

# Workflows
mkdir -p /workspace/ComfyUI/user/default/workflows
cp -f /workspace/nichron_wan22_runpod/workflows/*.json /workspace/ComfyUI/user/default/workflows/ || true

deactivate
exec /workspace/ComfyUI/venv/bin/python /workspace/ComfyUI/main.py --listen 0.0.0.0 --port "${PORT}"

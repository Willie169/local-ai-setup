#!/usr/bin/env bash

export PATH="$HOME/llama.cpp/build/bin:${PATH:-}"
export HF_HOME="$HOME/hf-models"
export CUDA_SCALE_LAUNCH_QUEUES=4x
export GGML_CUDA_ENABLE_UNIFIED_MEMORY=1

restart_llama_swap() {
  systemctl --user restart llama-swap
}

restart_comfyui() {
  systemctl --user restart comfyui
}

update_local_ai_setup() {
  (
    cd ~/.local-ai-setup || exit
    git reset --hard
    git pull --rebase
    git clean -fd
  )
}

_update_llama_cpp() {
  (
    cd llama.cpp || exit
    rm -rf build
    git reset --hard
    git pull --rebase
    git clean -fd
    cmake -B build -DGGML_CUDA=ON
    cmake --build build --config Release
  )
}

update_llama_cpp() {
  update_local_ai_setup
  . ~/.local-ai-setup/bashrc.sh
  _update_llama_cpp
}

_update_llm_models() {
  hf download unsloth/Qwen3.5-9B-GGUF Qwen3.5-9B-Q4_K_M.gguf
  hf download unsloth/Qwen3.5-9B-GGUF mmproj-BF16.gguf
  hf download unsloth/Qwen3.5-4B-GGUF Qwen3.5-4B-Q4_K_M.gguf
  hf download unsloth/Qwen3.5-4B-GGUF mmproj-BF16.gguf
  hf download unsloth/Qwen3.5-2B-GGUF Qwen3.5-2B-Q4_K_M.gguf
  hf download unsloth/Qwen3.5-2B-GGUF mmproj-BF16.gguf
  hf download unsloth/gemma-4-12B-it-qat-GGUF gemma-4-12B-it-qat-UD-Q4_K_XL.gguf
  hf download unsloth/gemma-4-12B-it-qat-GGUF mmproj-BF16.gguf
  hf download unsloth/gemma-4-12B-it-qat-GGUF mtp-gemma-4-12B-it.gguf
  hf download unsloth/gemma-4-E4B-it-qat-GGUF gemma-4-E4B-it-qat-UD-Q4_K_XL.gguf
  hf download unsloth/gemma-4-E4B-it-qat-GGUF mmproj-BF16.gguf
  hf download unsloth/gemma-4-E4B-it-qat-GGUF mtp-gemma-4-E4B-it.gguf
  hf download unsloth/gemma-4-E2B-it-qat-GGUF gemma-4-E2B-it-qat-UD-Q4_K_XL.gguf
  hf download unsloth/gemma-4-E2B-it-qat-GGUF mmproj-BF16.gguf
  hf download unsloth/gemma-4-E2B-it-qat-GGUF mtp-gemma-4-E2B-it.gguf
}

update_llm_models() {
  update_local_ai_setup
  . ~/.local-ai-setup/bashrc.sh
  _update_llm_models
}

_update_comfyui() {
  (
    cd ~/ComfyUI || exit
    git reset --hard
    git pull --rebase
    git clean -fd
    local repos=(
      "DarioFT/ComfyUI-Qwen3-TTS"
      "Willie169/ComfyUI-Crystools"
      "Willie169/ComfyUI-Save-Images-as-Video"
      "city96/ComfyUI-GGUF"
      "smthemex/ComfyUI_YuE"
      "yuvraj108c/ComfyUI-Whisper"
    )
    test -f ~/ComfyUI/user/flash_attn-2.8.3+cu130torch2.13-cp313-cp313-linux_x86_64.whl || wget --tries=100 --retry-connrefused --waitretry=5 -O ~/ComfyUI/user/flash_attn-2.8.3+cu130torch2.13-cp313-cp313-linux_x86_64.whl https://github.com/mjun0812/flash-attention-prebuild-wheels/releases/download/v0.9.47/flash_attn-2.8.3+cu130torch2.13-cp313-cp313-linux_x86_64.whl
    cat >~/ComfyUI/user/requirements.txt <<EOF
--index-url https://pypi.org/simple
--extra-index-url https://download.pytorch.org/whl/cu130

pyyaml

torch>=2.13.0,<2.14.0
torchvision
torchaudio
torchcodec

./flash_attn-2.8.3+cu130torch2.13-cp313-cp313-linux_x86_64.whl

comfyui-manager

-r ../requirements.txt
EOF
    for repo in "${repos[@]}"; do
      local d="${repo#*/}"
      echo "-r ../custom_nodes/$d/requirements.txt" >>~/ComfyUI/user/requirements.txt
      if [[ -d ~/ComfyUI/custom_nodes/"$d" ]]; then
        cd ~/ComfyUI/custom_nodes/"$d" || continue
        git reset --hard
        git pull --rebase
        git clean -fd
      else
        cd ~/ComfyUI/custom_nodes || continue
        git clone "https://github.com/$repo.git"
      fi
    done
    cd ~/ComfyUI/user || exit
    conda run -n comfyui -- python -m pip install --upgrade pip
    conda run -n comfyui -- python -m pip install -r requirements.txt
    mkdir -p ~/ComfyUI-models
    hf download unsloth/FLUX.2-klein-4B-GGUF flux-2-klein-4b-Q4_K_M.gguf --local-dir ~/ComfyUI-models/FLUX.2-klein-4B-GGUF
    ln -sf ~/ComfyUI-models/FLUX.2-klein-4B-GGUF/flux-2-klein-4b-Q4_K_M.gguf ~/ComfyUI/models/unet/flux-2-klein-4b-Q4_K_M.gguf
    hf download Comfy-Org/vae-text-encorder-for-flux-klein-4b split_files/text_encoders/qwen_3_4b.safetensors --local-dir ~/ComfyUI-models/vae-text-encorder-for-flux-klein-4b
    ln -sf ~/ComfyUI-models/vae-text-encorder-for-flux-klein-4b/split_files/text_encoders/qwen_3_4b.safetensors ~/ComfyUI/models/text_encoders/qwen_3_4b.safetensors
    hf download Comfy-Org/vae-text-encorder-for-flux-klein-4b split_files/vae/flux2-vae.safetensors --local-dir ~/ComfyUI-models/vae-text-encorder-for-flux-klein-4b
    ln -sf ~/ComfyUI-models/vae-text-encorder-for-flux-klein-4b/split_files/vae/flux2-vae.safetensors ~/ComfyUI/models/vae/flux2-vae.safetensors
    hf download Comfy-Org/ace_step_1.5_ComfyUI_files checkpoints/ace_step_1.5_turbo_aio.safetensors --local-dir ~/ComfyUI-models/ace_step_1.5_ComfyUI_files
    ln -sf ~/ComfyUI-models/ace_step_1.5_ComfyUI_files/checkpoints/ace_step_1.5_turbo_aio.safetensors ~/ComfyUI/models/checkpoints/ace_step_1.5_turbo_aio.safetensors
    hf download m-a-p/YuE2-3B model.safetensors --local-dir ~/ComfyUI-models/YuE2-3B
    ln -sf ~/ComfyUI-models/YuE2-3B/model.safetensors ~/ComfyUI/models/diffusion_models/yue2_model.safetensors
    hf download m-a-p/YuE2-Vae model.safetensors --local-dir ~/ComfyUI-models/YuE2-Vae
    ln -sf ~/ComfyUI-models/YuE2-Vae/model.safetensors ~/ComfyUI/models/vae/yue2_vae.safetensors
    hf download m-a-p/SheetSage2 model.safetensors --local-dir ~/ComfyUI-models/SheetSage2
    ln -sf ~/ComfyUI-models/SheetSage2/model.safetensors ~/ComfyUI/models/clip/sheetsage2.safetensors
    hf download m-a-p/MERT-v2-FullSong model.safetensors --local-dir ~/ComfyUI-models/MERT-v2-FullSong
    ln -sf ~/ComfyUI-models/MERT-v2-FullSong/model.safetensors ~/ComfyUI/models/clip/mert2_model.safetensors
    mkdir -p ~/ComfyUI/models/Qwen3-TTS
    hf download Qwen/Qwen3-TTS-Tokenizer-12Hz --local-dir ~/ComfyUI-models/Qwen3-TTS-Tokenizer-12Hz
    ln -sf ~/ComfyUI-models/Qwen3-TTS-Tokenizer-12Hz ~/ComfyUI/models/Qwen3-TTS/Qwen3-TTS-Tokenizer-12Hz
    hf download Qwen/Qwen3-TTS-12Hz-0.6B-Base --local-dir ~/ComfyUI-models/Qwen3-TTS-12Hz-0.6B-Base
    ln -sf ~/ComfyUI-models/Qwen3-TTS-12Hz-0.6B-Base ~/ComfyUI/models/Qwen3-TTS/Qwen3-12Hz-0.6B-Base
    hf download Qwen/Qwen3-TTS-12Hz-0.6B-CustomVoice --local-dir ~/ComfyUI-models/Qwen3-TTS-12Hz-0.6B-CustomVoice
    ln -sf ~/ComfyUI-models/Qwen3-TTS-12Hz-0.6B-CustomVoice ~/ComfyUI/models/Qwen3-TTS/Qwen3-TTS-12Hz-0.6B-CustomVoice
    mkdir -p ~/ComfyUI-models/whisper
    mkdir -p ~/ComfyUI/models/stt/whisper
    conda run -n comfyui -- python -c '
from pathlib import Path
from whisper import _download, _MODELS

_download(_MODELS["small"], str(Path("~/ComfyUI-models/whisper").expanduser()), False)
'
    ln -sf ~/ComfyUI-models/whisper/small.pt ~/ComfyUI/models/stt/whisper/small.pt
    hf download Comfy-Org/Wan_2.1_ComfyUI_repackaged split_files/diffusion_models/wan2.1_t2v_1.3B_bf16.safetensors --local-dir ~/ComfyUI-models/Wan_2.1_ComfyUI_repackaged
    ln -sf ~/ComfyUI-models/Wan_2.1_ComfyUI_repackaged/split_files/diffusion_models/wan2.1_t2v_1.3B_bf16.safetensors ~/ComfyUI/models/diffusion_models/wan2.1_t2v_1.3B_bf16.safetensors
    hf download Comfy-Org/Wan_2.1_ComfyUI_repackaged split_files/text_encoders/umt5_xxl_fp8_e4m3fn_scaled.safetensors --local-dir ~/ComfyUI-models/Wan_2.1_ComfyUI_repackaged
    ln -sf ~/ComfyUI-models/Wan_2.1_ComfyUI_repackaged/split_files/text_encoders/umt5_xxl_fp8_e4m3fn_scaled.safetensors ~/ComfyUI/models/text_encoders/umt5_xxl_fp8_e4m3fn_scaled.safetensors
    hf download Comfy-Org/Wan_2.1_ComfyUI_repackaged split_files/vae/wan_2.1_vae.safetensors --local-dir ~/ComfyUI-models/Wan_2.1_ComfyUI_repackaged
    ln -sf ~/ComfyUI-models/Wan_2.1_ComfyUI_repackaged/split_files/vae/wan_2.1_vae.safetensors ~/ComfyUI/models/vae/wan_2.1_vae.safetensors
    cat >~/.config/systemd/user/comfyui.service <<EOF
[Unit]
Description=ComfyUI

[Service]
WorkingDirectory=$HOME/ComfyUI
ExecStart=$HOME/conda/envs/comfyui/bin/python main.py --use-flash-attention --enable-manager
Restart=always
RestartSec=5

[Install]
WantedBy=default.target
EOF
    systemctl --user daemon-reload
    systemctl --user enable --now comfyui
  )
}

update_comfyui() {
  update_local_ai_setup
  . ~/.local-ai-setup/bashrc.sh
  _update_comfyui
  systemctl --user restart comfyui
}

reinstall_comfyui() {
  update_local_ai_setup
  . ~/.local-ai-setup/bashrc.sh
  conda env remove -n comfyui -y
  conda create -n comfyui python=3.13 -y
  _update_comfyui
  systemctl --user restart comfyui
}

whisper() {
  conda run -n comfyui -- whisper "$@"
}

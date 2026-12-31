#!/bin/bash

source /venv/main/bin/activate
COMFYUI_DIR=${WORKSPACE}/ComfyUI

# Packages are installed after nodes so we can fix them...

APT_PACKAGES=(
    #"package-1"
    #"package-2"
)

PIP_PACKAGES=(
    #"package-1"
    #"package-2"
)

NODES=(
    #"https://github.com/ltdrdata/ComfyUI-Manager"
    #"https://github.com/cubiq/ComfyUI_essentials"
)

WORKFLOWS=(

)

CHECKPOINT_MODELS=(
#    ""
)

UNET_MODELS=(
)

LORA_MODELS=(
)

VAE_MODELS=(
)

ESRGAN_MODELS=(
)

CONTROLNET_MODELS=(
)

### DO NOT EDIT BELOW HERE UNLESS YOU KNOW WHAT YOU ARE DOING ###

function provisioning_start() {
    provisioning_print_header
    provisioning_get_apt_packages
    provisioning_get_nodes
    provisioning_get_pip_packages
    provisioning_get_files \
        "${COMFYUI_DIR}/models/checkpoints" \
        "${CHECKPOINT_MODELS[@]}"
    provisioning_get_files \
        "${COMFYUI_DIR}/models/unet" \
        "${UNET_MODELS[@]}"
    provisioning_get_files \
        "${COMFYUI_DIR}/models/lora" \
        "${LORA_MODELS[@]}"
    provisioning_get_files \
        "${COMFYUI_DIR}/models/controlnet" \
        "${CONTROLNET_MODELS[@]}"
    provisioning_get_files \
        "${COMFYUI_DIR}/models/vae" \
        "${VAE_MODELS[@]}"
    provisioning_get_files \
        "${COMFYUI_DIR}/models/esrgan" \
        "${ESRGAN_MODELS[@]}"
    provisioning_print_end
}

function provisioning_get_apt_packages() {
    if [[ -n $APT_PACKAGES ]]; then
            sudo $APT_INSTALL ${APT_PACKAGES[@]}
    fi
}

function provisioning_get_pip_packages() {
    if [[ -n $PIP_PACKAGES ]]; then
            pip install --no-cache-dir ${PIP_PACKAGES[@]}
    fi
}

function provisioning_get_nodes() {
    for repo in "${NODES[@]}"; do
        dir="${repo##*/}"
        path="${COMFYUI_DIR}/custom_nodes/${dir}"
        requirements="${path}/requirements.txt"
        if [[ -d $path ]]; then
            if [[ ${AUTO_UPDATE,,} != "false" ]]; then
                printf "Updating node: %s...\n" "${repo}"
                ( cd "$path" && git pull )
                if [[ -e $requirements ]]; then
                   pip install --no-cache-dir -r "$requirements"
                fi
            fi
        else
            printf "Downloading node: %s...\n" "${repo}"
            git clone "${repo}" "${path}" --recursive
            if [[ -e $requirements ]]; then
                pip install --no-cache-dir -r "${requirements}"
            fi
        fi
    done
}

function provisioning_get_files() {
    if [[ -z $2 ]]; then return 1; fi
    
    dir="$1"
    mkdir -p "$dir"
    shift
    arr=("$@")
    printf "Downloading %s model(s) to %s...\n" "${#arr[@]}" "$dir"
    for url in "${arr[@]}"; do
        printf "Downloading: %s\n" "${url}"
        provisioning_download "${url}" "${dir}"
        printf "\n"
    done
}

function provisioning_print_header() {
    printf "\n##############################################\n#                                            #\n#          Provisioning container            #\n#                                            #\n#         This will take some time           #\n#                                            #\n# Your container will be ready on completion #\n#                                            #\n##############################################\n\n"
}

function provisioning_print_end() {
    printf "\nProvisioning complete:  Application will start now\n\n"
}

function provisioning_has_valid_hf_token() {
    [[ -n "$HF_TOKEN" ]] || return 1
    url="https://huggingface.co/api/whoami-v2"

    response=$(curl -o /dev/null -s -w "%{http_code}" -X GET "$url" \
        -H "Authorization: Bearer $HF_TOKEN" \
        -H "Content-Type: application/json")

    # Check if the token is valid
    if [ "$response" -eq 200 ]; then
        return 0
    else
        return 1
    fi
}

function provisioning_has_valid_civitai_token() {
    [[ -n "$CIVITAI_TOKEN" ]] || return 1
    url="https://civitai.com/api/v1/models?hidden=1&limit=1"

    response=$(curl -o /dev/null -s -w "%{http_code}" -X GET "$url" \
        -H "Authorization: Bearer $CIVITAI_TOKEN" \
        -H "Content-Type: application/json")

    # Check if the token is valid
    if [ "$response" -eq 200 ]; then
        return 0
    else
        return 1
    fi
}

# Download from $1 URL to $2 file path
function provisioning_download() {
    if [[ -n $HF_TOKEN && $1 =~ ^https://([a-zA-Z0-9_-]+\.)?huggingface\.co(/|$|\?) ]]; then
        auth_token="$HF_TOKEN"
    elif 
        [[ -n $CIVITAI_TOKEN && $1 =~ ^https://([a-zA-Z0-9_-]+\.)?civitai\.com(/|$|\?) ]]; then
        auth_token="$CIVITAI_TOKEN"
    fi
    if [[ -n $auth_token ]];then
        wget --header="Authorization: Bearer $auth_token" -qnc --content-disposition --show-progress -e dotbytes="${3:-4M}" -P "$2" "$1"
    else
        wget -qnc --content-disposition --show-progress -e dotbytes="${3:-4M}" -P "$2" "$1"
    fi
}

# Allow user to disable provisioning if they started with a script they didn't want
if [[ ! -f /.noprovisioning ]]; then
    provisioning_start
fi


echo "|||||||||||||||||||||||||||||||||||||||||||||||||||||"
echo "|||||||||||||||||||||||||||||||||||||||||||||||||||||"
echo "||||||||||||||||| STARTING INSTALL ||||||||||||||||||"
echo "||||||||||||||||| STARTING INSTALL ||||||||||||||||||"
echo "||||||||||||||||| STARTING INSTALL ||||||||||||||||||"
echo "|||||||||||||||||||||||||||||||||||||||||||||||||||||"
echo "|||||||||||||||||||||||||||||||||||||||||||||||||||||"


echo "- - - - - - - - - - - ||||||||| - - - - - - - - - - -"
echo "backing up current requirements to bak-requirements.txt"
cd /workspace
pip freeze > bak-requirements.txt
echo "- - - - - - - - - - --  DONE -- - - - - - - - - - - -"


echo "- - - - - - - - - - - ||||||||| - - - - - - - - - - -"
echo "installing/updating basic tooling and huggingface hub"
pip install -U pip
pip install huggingface-hub #hf_transfer
pip install hf_xet
pip install -U huggingface-hub #hf_transfer
pip install -U hf_xet
echo "- - - - - - - - - - --  DONE -- - - - - - - - - - - -"


echo "- - - - - - - - - - - ||||||||| - - - - - - - - - - -"
echo "logging in to huggingface hub"
hf auth login --token "$HF_TOKEN"
echo "- - - - - - - - - - --  DONE -- - - - - - - - - - - -"


echo "- - - - - - - - - - - ||||||||| - - - - - - - - - - -"
echo "updating ComfyUI"
cd /workspace/ComfyUI
git pull
git config --global --add safe.directory /workspace/ComfyUI
git checkout master
git pull
echo "- - - - - - - - - - --  DONE -- - - - - - - - - - - -"


echo "- - - - - - - - - - - ||||||||| - - - - - - - - - - -"
echo "installing base requirements"
pip3 install -r /workspace/ComfyUI/requirements.txt
pip3 install -r /workspace/ComfyUI/manager_requirements.txt
echo "- - - - - - - - - - --  DONE -- - - - - - - - - - - -"


echo "- - - - - - - - - - - ||||||||| - - - - - - - - - - -"
echo "removing bloat model files to save space"
rm -rf /workspace/ComfyUI/models/checkpoints/sd_xl_turbo_1.0_fp16.safetensors
rm -rf /workspace/ComfyUI/models/checkpoints/sd_xl_turbo_1.0_fp16.safetensors.lock
# rm -rf /workspace/ComfyUI/models/checkpoints/*.safetensors
# rm -rf /workspace/ComfyUI/models/checkpoints/*.safetensors.*
rm -rf /workspace/ComfyUI/models/checkpoints/.cache/
echo "- - - - - - - - - - --  DONE -- - - - - - - - - - - -"


echo "|||||||||||||||||||||||||||||||||||||||||||||||||||||"
echo "||||||||||||||||||| CUSTOM NODES ||||||||||||||||||||"
echo "|||||||||||||||||||||||||||||||||||||||||||||||||||||"


# echo "- - - - - - - - - - - ||||||||| - - - - - - - - - - -"
# echo "removing old custom node repositories"
# cd /workspace/ComfyUI/custom_nodes
# rm -rf ComfyUI-Manager/
# rm -rf Civicomfy/
# rm -rf ComfyUI-KJNodes/
# echo "- - - - - - - - - - --  DONE -- - - - - - - - - - - -"


# echo "- - - - - - - - - - - ||||||||| - - - - - - - - - - -"
# echo "cloning essential custom nodes repositories"
cd /workspace/ComfyUI/custom_nodes
# git clone https://github.com/Comfy-Org/ComfyUI-Manager
# git clone https://github.com/kijai/ComfyUI-KJNodes
# git clone https://github.com/city96/ComfyUI-GGUF
# git clone https://github.com/calcuis/gguf
# git clone https://github.com/MoonGoblinDev/Civicomfy
# git clone https://github.com/Azornes/Comfyui-Resolution-Master
# git clone https://github.com/Kosinkadink/ComfyUI-VideoHelperSuite
# echo "- - - - - - - - - - --  DONE -- - - - - - - - - - - -"


# echo "- - - - - - - - - - - ||||||||| - - - - - - - - - - -"
# echo "cloning general packs and misc custom nodes repositories"
cd /workspace/ComfyUI/custom_nodes
# git clone https://github.com/ltdrdata/ComfyUI-Impact-Pack
# git clone https://github.com/ltdrdata/ComfyUI-Inspire-Pack
# git clone https://github.com/djbielejeski/a-person-mask-generator
# git clone https://github.com/jags111/efficiency-nodes-comfyui
# git clone https://github.com/melMass/comfy_mtb
# git clone https://github.com/pythongosssss/ComfyUI-Custom-Scripts
# git clone https://github.com/cubiq/ComfyUI_essentials
# git clone https://github.com/TinyTerra/ComfyUI_tinyterraNodes
# git clone https://github.com/Derfuu/Derfuu_ComfyUI_ModdedNodes
# git clone https://github.com/rgthree/rgthree-comfy
# git clone https://github.com/evanspearman/ComfyMath
# git clone https://github.com/princepainter/Comfyui-PainterAudioCut
# git clone https://github.com/chflame163/ComfyUI_LayerStyle
# git clone https://github.com/ltdrdata/was-node-suite-comfyui
# git clone https://github.com/yolain/ComfyUI-Easy-Use
# echo "- - - - - - - - - - --  DONE -- - - - - - - - - - - -"


# echo "- - - - - - - - - - - ||||||||| - - - - - - - - - - -"
# echo "cloning functions and features custom nodes repositories"
cd /workspace/ComfyUI/custom_nodes
# git clone https://github.com/Fannovel16/ComfyUI-Frame-Interpolation
# git clone https://github.com/kijai/ComfyUI-WanVideoWrapper
# git clone https://github.com/yuvraj108c/ComfyUI-Video-Depth-Anything
# git clone https://github.com/1038lab/ComfyUI-RMBG
# git clone https://github.com/Fannovel16/comfyui_controlnet_aux
# git clone https://github.com/1038lab/ComfyUI-QwenVL
# git clone https://github.com/ai-shizuka/ComfyUI-tbox
# git clone https://github.com/ClownsharkBatwing/RES4LYF
# git clone https://github.com/pollockjj/ComfyUI-MultiGPU
# git clone https://github.com/kijai/ComfyUI-WanAnimatePreprocess/
# git clone https://github.com/kijai/ComfyUI-SCAIL-Pose
# git clone https://github.com/akatz-ai/ComfyUI-DepthCrafter-Nodes
# git clone https://github.com/kijai/ComfyUI-segment-anything-2
# git clone https://github.com/mengqin/ComfyUI-UnetBnbModelLoader
# git clone https://github.com/Nekodificador/ComfyUI-NKD-Klein-Tools
# git clone https://github.com/supermansundies/comfyui-klein-edit-composite
# git clone https://github.com/capitan01R/Comfyui-flux2klein-Lora-loader
# git clone https://github.com/capitan01R/ComfyUI-Flux2Klein-Enhancer
# git clone https://github.com/Bisnis3d/ComfyUI_KleinAngleSelector
# git clone https://github.com/alisson-anjos/ComfyUI-BFSNodes
# git clone https://github.com/liconstudio/ComfyUI-Licon-MSR
# git clone https://github.com/blepping/ComfyUI-bleh
# git clone https://github.com/LBH-123-AI/Comfyui_Minimax_h3_latent_Upscaler
# git clone https://github.com/imbutus/ComfyUI-MiniMaxDirector
# # git clone https://github.com/Lightricks/ComfyUI-LTXVideo
# git clone https://github.com/kijai/ComfyUI-SolAttn_triton
# git clone https://github.com/Speach1sdef178/MiniMax-H3-Semantic-Bridge
# git clone https://github.com/aa335615543-ux/BUNNY_H3_Conditioning_Bridge
# git clone https://github.com/yolain/ComfyUI-Easy-Media
# git clone https://github.com/Comfy-Org/Nvidia_RTX_Nodes_ComfyUI
# mv /workspace/ComfyUI/custom_nodes/Nvidia_RTX_Nodes_ComfyUI /workspace/ComfyUI/custom_nodes/comfyui_nvidia_rtx_nodes
# git clone https://github.com/Comfy-Org/Nvidia_RTX_Nodes_ComfyUI
# git clone https://github.com/Luisacaotica/ComfyUI-MiniMaxH3Mod.git
# git clone https://github.com/FranckyB/ComfyUI-H3RefModPicker
# git clone https://github.com/2929Dance/ComfyUI-Minimax-H3-Text-Embeddings
# git clone https://github.com/Adudeguyman/ComfyUI-Fantastic-MiniMaxH3-PromptBuilder
# git clone https://github.com/duckyshell/ComfyUI-MiniMaxH3-Prompt-Writer
# git clone https://github.com/Smite79/MiniMax-H3-LongVideos
# git clone https://github.com/willmiao/ComfyUI-Lora-Manager
# git clone https://github.com/erehr/ComfyUI-EreNodes
# git clone https://github.com/civitai/civitai-comfy-nodes
# git clone https://github.com/ethanfel/ComfyUI-MiniMax-H3-Guide
# echo "- - - - - - - - - - --  DONE -- - - - - - - - - - - -"


echo "- - - - - - - - - - - ||||||||| - - - - - - - - - - -"
echo "installing custom nodes requirements"
echo "installing essential custom nodes requirements"
pip install -r /workspace/ComfyUI/custom_nodes/ComfyUI-Manager/requirements.txt
pip install -r /workspace/ComfyUI/custom_nodes/ComfyUI-KJNodes/requirements.txt
pip install -r /workspace/ComfyUI/custom_nodes/ComfyUI-GGUF/requirements.txt
pip install -r /workspace/ComfyUI/custom_nodes/gguf/requirements.txt
pip install -r /workspace/ComfyUI/custom_nodes/Civicomfy/requirements.txt
pip install -r /workspace/ComfyUI/custom_nodes/Comfyui-Resolution-Master/requirements.txt
pip install -r /workspace/ComfyUI/custom_nodes/ComfyUI-VideoHelperSuite/requirements.txt
echo "- - - - - - - - - - --  DONE -- - - - - - - - - - - -"


echo "- - - - - - - - - - - ||||||||| - - - - - - - - - - -"
echo "installing general packs and misc custom nodes requirements"
pip install -r /workspace/ComfyUI/custom_nodes/ComfyUI-Impact-Pack/requirements.txt
pip install -r /workspace/ComfyUI/custom_nodes/ComfyUI-Inspire-Pack/requirements.txt
pip install -r /workspace/ComfyUI/custom_nodes/a-person-mask-generator/requirements.txt
pip install -r /workspace/ComfyUI/custom_nodes/efficiency-nodes-comfyui/requirements.txt
pip install -r /workspace/ComfyUI/custom_nodes/comfy_mtb/requirements.txt
pip install -r /workspace/ComfyUI/custom_nodes/ComfyUI-Custom-Scripts/requirements.txt
pip install -r /workspace/ComfyUI/custom_nodes/ComfyUI_essentials/requirements.txt
pip install -r /workspace/ComfyUI/custom_nodes/ComfyUI_tinyterraNodes/requirements.txt
pip install -r /workspace/ComfyUI/custom_nodes/Derfuu_ComfyUI_ModdedNodes/requirements.txt
pip install -r /workspace/ComfyUI/custom_nodes/rgthree-comfy/requirements.txt
pip install -r /workspace/ComfyUI/custom_nodes/ComfyMath/requirements.txt
pip install -r /workspace/ComfyUI/custom_nodes/Comfyui-PainterAudioCut/requirements.txt
pip install -r /workspace/ComfyUI/custom_nodes/ComfyUI_LayerStyle/requirements.txt
pip install -r /workspace/ComfyUI/custom_nodes/was-node-suite-comfyui/requirements.txt
pip install -r /workspace/ComfyUI/custom_nodes/ComfyUI-Easy-Use/requirements.txt
echo "- - - - - - - - - - --  DONE -- - - - - - - - - - - -"


echo "- - - - - - - - - - - ||||||||| - - - - - - - - - - -"
echo "installing functions and features custom nodes requirements"
pip install -r /workspace/ComfyUI/custom_nodes/ComfyUI-Frame-Interpolation/requirements.txt
pip install -r /workspace/ComfyUI/custom_nodes/ComfyUI-WanVideoWrapper/requirements.txt
pip install -r /workspace/ComfyUI/custom_nodes/ComfyUI-Video-Depth-Anything/requirements.txt
pip install -r /workspace/ComfyUI/custom_nodes/ComfyUI-RMBG/requirements.txt
pip install -r /workspace/ComfyUI/custom_nodes/comfyui_controlnet_aux/requirements.txt
pip install -r /workspace/ComfyUI/custom_nodes/ComfyUI-QwenVL/requirements.txt
pip install -r /workspace/ComfyUI/custom_nodes/ComfyUI-tbox/requirements.txt
pip install -r /workspace/ComfyUI/custom_nodes/RES4LYF/requirements.txt
pip install -r /workspace/ComfyUI/custom_nodes/ComfyUI-MultiGPU/requirements.txt
pip install -r /workspace/ComfyUI/custom_nodes/ComfyUI-WanAnimatePreprocess/requirements.txt
pip install -r /workspace/ComfyUI/custom_nodes/ComfyUI-SCAIL-Pose/requirements.txt
pip install -r /workspace/ComfyUI/custom_nodes/ComfyUI-DepthCrafter-Nodes/requirements.txt
pip install -r /workspace/ComfyUI/custom_nodes/ComfyUI-segment-anything-2/requirements.txt
pip install -r /workspace/ComfyUI/custom_nodes/ComfyUI-UnetBnbModelLoader/requirements.txt
pip install -r /workspace/ComfyUI/custom_nodes/ComfyUI-NKD-Klein-Tools/requirements.txt
pip install -r /workspace/ComfyUI/custom_nodes/comfyui-klein-edit-composite/requirements.txt
# pip install -r /workspace/ComfyUI/custom_nodes/Comfyui-flux2klein-Lora-loader/requirements.txt
# pip install -r /workspace/ComfyUI/custom_nodes/ComfyUI-Flux2Klein-Enhancer/requirements.txt
pip install -r /workspace/ComfyUI/custom_nodes/ComfyUI_KleinAngleSelector/requirements.txt
pip install -r /workspace/ComfyUI/custom_nodes/ComfyUI-BFSNodes/requirements.txt
pip install -r /workspace/ComfyUI/custom_nodes/ComfyUI-Licon-MSR/requirements.txt
pip install -r /workspace/ComfyUI/custom_nodes/ComfyUI-bleh/requirements.txt
pip install -r /workspace/ComfyUI/custom_nodes/Comfyui_Minimax_h3_latent_Upscaler/requirements.txt
# pip install -r /workspace/ComfyUI/custom_nodes/ComfyUI-MiniMaxDirector/requirements.txt
# pip install -r /workspace/ComfyUI/custom_nodes/ComfyUI-LTXVideo/requirements.txt
# pip install -r /workspace/ComfyUI/custom_nodes/ComfyUI-SolAttn_triton/requirements.txt
# pip install -r /workspace/ComfyUI/custom_nodes/MiniMax-H3-Semantic-Bridge/requirements.txt
# pip install -r /workspace/ComfyUI/custom_nodes/BUNNY_H3_Conditioning_Bridge/requirements.txt
# pip install -r /workspace/ComfyUI/custom_nodes/ComfyUI-Easy-Media/requirements.txt
pip install -r /workspace/ComfyUI/custom_nodes/comfyui_nvidia_rtx_nodes/requirements.txt
# pip install -r /workspace/ComfyUI/custom_nodes/ComfyUI-MiniMaxH3Mod/requirements.txt
# pip install -r /workspace/ComfyUI/custom_nodes/ComfyUI-H3RefModPicker/requirements.txt
# pip install -r /workspace/ComfyUI/custom_nodes/ComfyUI-Minimax-H3-Text-Embeddings/requirements.txt
# pip install -r /workspace/ComfyUI/custom_nodes/ComfyUI-Fantastic-MiniMaxH3-PromptBuilder/requirements.txt
# pip install -r /workspace/ComfyUI/custom_nodes/ComfyUI-MiniMaxH3-Prompt-Writer/requirements.txt
# pip install -r /workspace/ComfyUI/custom_nodes/MiniMax-H3-LongVideos/requirements.txt
pip install -r /workspace/ComfyUI/custom_nodes/ComfyUI-Lora-Manager/requirements.txt
pip install -r /workspace/ComfyUI/custom_nodes/ComfyUI-EreNodes/requirements.txt
pip install -r /workspace/ComfyUI/custom_nodes/civitai-comfy-nodes/requirements.txt
# pip install -r /workspace/ComfyUI/custom_nodes/ComfyUI-MiniMax-H3-Guide/requirements.txt
echo "- - - - - - - - - - --  DONE -- - - - - - - - - - - -"


echo "- - - - - - - - - - - ||||||||| - - - - - - - - - - -"
echo "removing xformers to avoid conflicts"
pip uninstall -y xformers
pip3 uninstall -y xformers
pip uninstall -y xformers
pip3 uninstall -y xformers
cd /workspace
echo "- - - - - - - - - - --  DONE -- - - - - - - - - - - -"


echo "- - - - - - - - - - - ||||||||| - - - - - - - - - - -"
echo "installing triton for faster attention"
pip install triton
echo "- - - - - - - - - - --  DONE -- - - - - - - - - - - -"


# echo "- - - - - - - - - - - ||||||||| - - - - - - - - - - -"
# echo "installing sageattention"
# pip install sageattention --no-build-isolation
# pip install sageattention==1.0.6
# echo "- - - - - - - - - - --  DONE -- - - - - - - - - - - -"


echo "- - - - - - - - - - - ||||||||| - - - - - - - - - - -"
echo "uninstalling numpy to restore correct version with ComfyUI requirements"
pip uninstall -y numpy
pip3 uninstall -y numpy
echo "- - - - - - - - - - --  DONE -- - - - - - - - - - - -"


echo "- - - - - - - - - - - ||||||||| - - - - - - - - - - -"
echo "installing base requirements again to ensure all dependencies are met"
pip install -r /workspace/ComfyUI/requirements.txt #numpy==1.26.4 torch torchvision torchaudio --extra-index-url https://download.pytorch.org/whl/cu128
pip install -r /workspace/ComfyUI/manager_requirements.txt #numpy==1.26.4 torch torchvision torchaudio --extra-index-url https://download.pytorch.org/whl/cu128
echo "- - - - - - - - - - --  DONE -- - - - - - - - - - - -"


# echo "- - - - - - - - - - - ||||||||| - - - - - - - - - - -"
# echo "reinstalling numpy to ensure compatibility"
# pip install numpy==1.26.4
# echo "- - - - - - - - - - --  DONE -- - - - - - - - - - - -"


echo "- - - - - - - - - - - ||||||||| - - - - - - - - - - -"
echo "installing wget2 to speed up downloads"
sudo apt install -y wget2
echo "- - - - - - - - - - --  DONE -- - - - - - - - - - - -"


echo "- - - - - - - - - - - ||||||||| - - - - - - - - - - -"
echo "fixing ComfyUI-WanAnimatePreprocess requirements with pip-tools"
cd /workspace/ComfyUI/custom_nodes/ComfyUI-WanAnimatePreprocess
pip install -r /workspace/ComfyUI/custom_nodes/ComfyUI-WanAnimatePreprocess/requirements.txt
pip install pip-tools
pip-compile pyproject.toml
pip install -r /workspace/ComfyUI/custom_nodes/ComfyUI-WanAnimatePreprocess/requirements.txt
cd /workspace/ComfyUI
echo "- - - - - - - - - - --  DONE -- - - - - - - - - - - -"

echo "- - - - - - - - - - - - ||||||||| - - - - - - - - - -"
echo "fixing rgthree-comfy custom node repository"
cd /workspace/ComfyUI/custom_nodes/rgthree-comfy
git switch -c main --track origin/main
git switch main
git reset --hard origin/main
echo "- - - - - - - - - - --  DONE -- - - - - - - - - - - -"


echo "- - - - - - - - - - - ||||||||| - - - - - - - - - - -"
echo "repairing was-node-suite-comfyui numpy requirements"
pip install -r /workspace/ComfyUI/custom_nodes/was-node-suite-comfyui/requirements.txt
echo "- - - - - - - - - - --  DONE -- - - - - - - - - - - -"


echo "- - - - - - - - - - - ||||||||| - - - - - - - - - - -"
echo "cleaning up pip cache to save space"
pip cache purge
pip3 cache purge
echo "- - - - - - - - - - --  DONE -- - - - - - - - - - - -"


echo "|||||||||||||||||||||||||||||||||||||||||||||||||||||"
echo "|||||||||||||||||||||||||||||||||||||||||||||||||||||"
echo "||||||||||||||||| STARTING DOWNLOADS ||||||||||||||||"
echo "||||||||||||||||| STARTING DOWNLOADS ||||||||||||||||"
echo "||||||||||||||||| STARTING DOWNLOADS ||||||||||||||||"
echo "|||||||||||||||||||||||||||||||||||||||||||||||||||||"
echo "|||||||||||||||||||||||||||||||||||||||||||||||||||||"


echo "- - - - - - - - - - - ||||||||| - - - - - - - - - - -"
echo "removing files and folders to be replaced by huggingface repo"
rm -rf /workspace/ComfyUI/user/default/comfy.settings.json
rm -rf /workspace/ComfyUI/comfy_extras/nodes_qwen.py
rm -rf /workspace/ComfyUI/custom_nodes/ComfyUI-QwenVL/hf_models.json
cd /workspace
echo "- - - - - - - - - - --  DONE -- - - - - - - - - - - -"


echo "- - - - - - - - - - - ||||||||| - - - - - - - - - - -"
echo "navigating to ComfyUI directory for repo downloads"
cd /workspace/ComfyUI
echo "- - - - - - - - - - --  DONE -- - - - - - - - - - - -"


echo "- - - - - - - - - - - ||||||||| - - - - - - - - - - -"
echo "logging in to huggingface hub again just in case"
hf auth login --token "$HF_TOKEN"
echo "- - - - - - - - - - --  DONE -- - - - - - - - - - - -"


echo "- - - - - - - - - - - ||||||||| - - - - - - - - - - -"
echo "- - - - - - |||| 49108215MI 0.013 GB |||| - - - - - -"
cd /workspace/ComfyUI
hf download LVMCS/49108215MI --local-dir .
rm -rf .cache/
echo "- - - - - - - - - - --  DONE -- - - - - - - - - - - -"


# echo "- - - - - - - - - - - ||||||||| - - - - - - - - - - -"
# echo "- - - - ||||| EXTRA MODEL PATHS 0.00 GB ||||| - - - -"
# cd /workspace/ComfyUI
# wget https://raw.githubusercontent.com/LVM-AS/train/refs/heads/main/extra_model_paths.yaml
# mkdir -p /workspace/extra
# echo "- - - - - - - - - - --  DONE -- - - - - - - - - - - -"


echo "- - - - - - - - - - - ||||||||| - - - - - - - - - - -"
echo "cleaning up pip cache to save space"
pip cache purge
echo "- - - - - - - - - - --  DONE -- - - - - - - - - - - -"


echo "- - - - - - - - - - - ||||||||| - - - - - - - - - - -"
echo "removing .cache folders to save space"
cd /workspace
rm -rf .cache/
rm -rf .cache/
rm -rf */.cache/
rm -rf */.cache/
rm -rf */*/.cache/
rm -rf */*/.cache/
rm -rf */*/*/.cache/
rm -rf */*/*/.cache/
rm -rf */*/*/*/.cache/
rm -rf */*/*/*/.cache/
rm -rf */*/*/*/*/.cache/
rm -rf */*/*/*/*/.cache/
rm -rf */*/*/*/*/*/.cache/
rm -rf */*/*/*/*/*/.cache/
rm -rf */*/*/*/*/*/*/.cache/
rm -rf */*/*/*/*/*/*/.cache/
rm -rf */*/*/*/*/*/*/*/.cache/
rm -rf */*/*/*/*/*/*/*/.cache/
rm -rf */*/*/*/*/*/*/*/*/.cache/
rm -rf */*/*/*/*/*/*/*/*/.cache/
echo "- - - - - - - - - - --  DONE -- - - - - - - - - - - -"

export COMFYUI_ARGS="$COMFYUI_ARGS $LVMCSARGS"

echo "|||||||||||||||||||||||||||||||||||||||||||||||||||||"
echo "|||||||||||||||||||||||||||||||||||||||||||||||||||||"
echo "||||||||||||||| INSTALLATION COMPLETE |||||||||||||||"
echo "||||||||||||||| INSTALLATION COMPLETE |||||||||||||||"
echo "||||||||||||||| INSTALLATION COMPLETE |||||||||||||||"
echo "|||||||||||||||||||||||||||||||||||||||||||||||||||||"
echo "|||||||||||||||||||||||||||||||||||||||||||||||||||||"
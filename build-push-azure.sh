#!/usr/bin/env bash

# Build và push images lên Azure ACR cho microservices-demo

set -euo pipefail
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
REPO_ROOT=$SCRIPT_DIR

log() { echo "$1" >&2; }

# Cấu hình Azure ACR
ACR_NAME="${ACR_NAME:?ACR_NAME env variable must be specified e.g. myacrregistry}"
TAG="${TAG:-latest}"
PROJECT_NAME="${PROJECT_NAME:-my-project}"

log "Building and pushing images to Azure ACR"
log "Registry: ${ACR_NAME}.azurecr.io"
log "Project: ${PROJECT_NAME}"
log "Tag: ${TAG}"

# Danh sách các services cần build
services=(
    "adservice"
    "cartservice"
    "checkoutservice"
    "currencyservice"
    "emailservice"
    "frontend"
    "loadgenerator"
    "paymentservice"
    "productcatalogservice"
    "recommendationservice"
    "shippingservice"
)

for service in "${services[@]}"; do
    log "Building and pushing ${service}..."
    
    builddir="src/${service}"
    
    # Cartservice có cấu trúc khác
    if [ "$service" == "cartservice" ]; then
        builddir="src/cartservice/src"
    fi
    
    if [ -d "$builddir" ]; then
        image="${ACR_NAME}.azurecr.io/${PROJECT_NAME}/${service}:${TAG}"
        
        (
            cd "${builddir}"
            log "Building image: ${image}"
            
            # Build image
            docker build -t "${image}" .
            
            # Push to Azure ACR
            docker push "${image}"
            
            log "Successfully pushed ${image}"
        )
    else
        log "Warning: Directory ${builddir} not found, skipping ${service}"
    fi
done

log "Successfully built and pushed all images to Azure ACR."

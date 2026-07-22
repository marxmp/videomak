#!/bin/sh
# ---------------------------------------------------------------------------
# Face swap em vídeo — versão mínima.
#
# Uso:
#   ./swap.sh <arquivo-do-video> <arquivo-do-rosto>
#
# Onde os DOIS arquivos ficam dentro da pasta ./entradas
# Exemplo:
#   ./swap.sh video.mp4 rosto.jpg
#
# O resultado sai em ./saidas/resultado-<data>.mp4
#
# Para ficar mais RÁPIDO (metade do tempo, com acabamento um pouco mais bruto),
# desligue o "enhancer" de rosto:
#   ENHANCER=off ./swap.sh video.mp4 rosto.jpg
#
# MODO DE TESTE — processa só os primeiros N quadros (valida a qualidade em
# segundos, sem esperar o vídeo inteiro). Ex.: só os primeiros 30 quadros:
#   FRAMES=30 ./swap.sh video.mp4 rosto.jpg
# Dá pra combinar:
#   FRAMES=30 ENHANCER=off ./swap.sh video.mp4 rosto.jpg
# ---------------------------------------------------------------------------
set -e

VIDEO="$1"
ROSTO="$2"

# --- 1. Validação simples das entradas -------------------------------------
if [ -z "$VIDEO" ] || [ -z "$ROSTO" ]; then
  echo "Uso: ./swap.sh <arquivo-do-video> <arquivo-do-rosto>"
  echo "     (os dois arquivos devem estar dentro da pasta ./entradas)"
  echo "Exemplo: ./swap.sh video.mp4 rosto.jpg"
  exit 1
fi

if [ ! -f "entradas/$VIDEO" ]; then
  echo "ERRO: não encontrei o vídeo em ./entradas/$VIDEO"
  exit 1
fi
if [ ! -f "entradas/$ROSTO" ]; then
  echo "ERRO: não encontrei a foto do rosto em ./entradas/$ROSTO"
  exit 1
fi

# --- 2. Nome do arquivo de saída -------------------------------------------
OUT="resultado-$(date +%Y%m%d-%H%M%S).mp4"

# --- 3. Monta a lista de "processadores" -----------------------------------
# face_swapper = troca o rosto (obrigatório)
# face_enhancer = melhora o acabamento do rosto (opcional; dobra o tempo)
if [ "$ENHANCER" = "off" ]; then
  PROCESSORS="face_swapper"
  ENHANCER_ARGS=""
  echo "[info] Enhancer de rosto DESLIGADO (mais rápido)."
else
  PROCESSORS="face_swapper face_enhancer"
  ENHANCER_ARGS="--face-enhancer-model gfpgan_1.4 --face-enhancer-blend 30"
  echo "[info] Enhancer de rosto LIGADO (melhor acabamento; use ENHANCER=off para acelerar)."
fi

# --- 3b. Modo de teste: limita a quantidade de quadros processados -----------
# FaceFusion processa os quadros do início até --trim-frame-end. Se FRAMES
# estiver definido, processamos só os primeiros N quadros (teste rápido).
if [ -n "$FRAMES" ]; then
  TRIM_ARGS="--trim-frame-start 0 --trim-frame-end $FRAMES"
  echo "[info] MODO DE TESTE: processando só os primeiros $FRAMES quadros."
else
  TRIM_ARGS=""
fi

echo "[info] Vídeo:  entradas/$VIDEO"
echo "[info] Rosto:  entradas/$ROSTO"
echo "[info] Saída:  saidas/$OUT"
echo "[info] Rodando FaceFusion... (a PRIMEIRA vez baixa modelos e demora bem mais)"

# --- 4. Roda o FaceFusion dentro do contêiner ------------------------------
# Config espelhada no serviço que já existe no projeto (infra/facefusion):
# swapper de alta resolução (hyperswap), máscara de oclusão para não sobrescrever
# cabelo/mãos na frente do rosto, e borda suave. Execução em CPU.
docker compose run --rm facefusion python facefusion.py headless-run \
  --processors $PROCESSORS \
  --face-swapper-model hyperswap_1a_256 \
  --face-swapper-pixel-boost 1024x1024 \
  --face-mask-types box occlusion \
  --face-mask-blur 0.2 \
  --execution-providers cpu \
  $ENHANCER_ARGS \
  $TRIM_ARGS \
  --source-paths "/work/entradas/$ROSTO" \
  --target-path "/work/entradas/$VIDEO" \
  --output-path "/work/saidas/$OUT"

echo ""
echo "[ok] Pronto! Resultado em: saidas/$OUT"

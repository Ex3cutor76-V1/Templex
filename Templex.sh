#!/data/data/com.termux/files/usr/bin/bash

# Instalação dos requisitos

echo "Instalando requisitos..."

pkg install root-repo
pkg install x11-repo
pkg install netcat-openbsd
pkg install qemu-system-x86_64
pkg install wget

echo "Instalação concluída, agora vamos iniciar a instalação e a execução."

# Cores
AZUL='\033[1;34m'
AMARELO='\033[1;33m'
VERDE='\033[1;32m'
VERMELHO='\033[1;31m'
RESET='\033[0m'

RAM_DEFAULT=512
ISO="$HOME/TempleOS.ISO"
CONFIG_FILE="$HOME/.temple_config"

# Som
play_sound() {
  termux-media-player play /system/media/audio/ui/Effect_Tick.ogg 2>/dev/null
}

# Barra de download
loading_bar() {
  echo -ne "${AZUL}Carregando: ${RESET}"
  for i in {1..20}; do
    echo -ne "${VERDE}#${RESET}"
    sleep 0.05
  done
  echo ""
}

# Logo
logo() {
  clear
  echo -e "${AMARELO}=========================================${RESET}"
  echo -e "${AZUL}"
  sleep 0.03
  echo "████████╗███████╗███╗   ███╗██████╗ ██╗     ███████╗"
  sleep 0.03
  echo "╚══██╔══╝██╔════╝████╗ ████║██╔══██╗██║     ██╔════╝"
  sleep 0.03
  echo "   ██║   █████╗  ██╔████╔██║██████╔╝██║     █████╗  "
  sleep 0.03
  echo "   ██║   ██╔══╝  ██║╚██╔╝██║██╔═══╝ ██║     ██╔══╝  "
  sleep 0.03
  echo "   ██║   ███████╗██║ ╚═╝ ██║██║     ███████╗███████╗"
  sleep 0.03
  echo "   ╚═╝   ╚══════╝╚═╝     ╚═╝╚═╝     ╚══════╝╚══════╝"
  echo ""
  echo -e "${AMARELO}"
  sleep 0.05
  echo "            ██████╗ ███████╗"
  sleep 0.05
  echo "           ██╔═══██╗██╔════╝"
  sleep 0.05
  echo "           ██║   ██║███████╗"
  sleep 0.05
  echo "           ██║   ██║╚════██║"
  sleep 0.05
  echo "           ╚██████╔╝███████║"
  sleep 0.05
  echo "            ╚═════╝ ╚══════╝"
  echo ""
  echo -e "${AZUL}TempleOS Virtual Machine Launcher Created by Drastick${RESET}"
  echo -e "${AMARELO}=========================================${RESET}"
  echo ""
}

# Primeira verificação RVNC =====
first_run_check() {
  if [ ! -f "$CONFIG_FILE" ]; then
    clear
    echo -e "${AMARELO}RVNC Viewer está instalado?${RESET}"
    echo "1 - Sim"
    echo "2 - Não"
    read -p "Escolha: " resp

    echo ""
    read -p "Tem certeza :/? (s/n): " confirm

    if [[ "$confirm" == "s" || "$confirm" == "S" ]]; then
      echo "ok" > "$CONFIG_FILE"
      echo -e "${VERDE}Configuração salva!${RESET}"
      sleep 1
    else
      echo -e "${VERMELHO}Cancelado, escolha novamente na próxima execução${RESET}"
      sleep 1
    fi
  fi
}

# ===== START VM =====
start_vm() {
  RAM="$1"
  [[ -z "$RAM" ]] && RAM="$RAM_DEFAULT"

  if ! [[ "$RAM" =~ ^[0-9]+$ ]]; then
    echo -e "${VERMELHO}RAM inválida${RESET}"
    return
  fi

  logo
  play_sound
  loading_bar

  echo -e "${AZUL}Verificando ISO...${RESET}"
  if [[ ! -f "$ISO" ]]; then
    echo -e "${AMARELO}Baixando...${RESET}"
    wget -O "$ISO" https://templeos.org/Downloads/TempleOS.ISO || return
  fi

  pkill -f qemu-system-x86_64 2>/dev/null

  PORT=5900
  DISPLAY=0

  while nc -z 127.0.0.1 $PORT >/dev/null 2>&1; do
    PORT=$((PORT+1))
    DISPLAY=$((DISPLAY+1))
  done

  echo -e "${VERDE}Porta $PORT | RAM ${RAM}MB${RESET}"

  qemu-system-x86_64 \
  -m "${RAM}M" \
  -cpu qemu64 \
  -cdrom "$ISO" \
  -boot d \
  -vga std \
  -vnc 127.0.0.1:$DISPLAY >/dev/null 2>&1 &

  sleep 2

  if ! pgrep -f qemu-system-x86_64 >/dev/null; then
    echo -e "${VERMELHO}Erro ao iniciar VM${RESET}"
    return
  fi

  echo -e "${AZUL}Aguardando VNC...${RESET}"
  for i in {1..30}; do
    nc -z 127.0.0.1 $PORT && break
    sleep 1
  done

  echo -e "${VERDE}Abrindo VNC...${RESET}"
  am start -a android.intent.action.VIEW -d vnc://127.0.0.1:$PORT
}

# Abrir a Play Sore manualmente
open_playstore() {
  echo -e "${AMARELO}Abrindo Play Store para instalar o RVNC Viewer...${RESET}"
  am start -a android.intent.action.VIEW -d https://play.google.com/store/apps/details?id=com.realvnc.viewer.android
  echo -e "${VERDE}Quando instalar, volte ao menu para iniciar a VM.${RESET}"
}

stop_vm() {
  pkill -f qemu-system-x86_64 2>/dev/null && echo -e "${VERDE}VM parada${RESET}" || echo -e "${VERMELHO}Nenhuma VM${RESET}"
}

status_vm() {
  pgrep -f qemu-system-x86_64 >/dev/null && echo -e "${VERDE}Rodando${RESET}" || echo -e "${VERMELHO}Parada${RESET}"
}

custom_ram() {
  read -p "RAM em MB: " RAM
  start_vm "$RAM"
}

# Executa o TempleOS
first_run_check

while true; do
  logo
  echo -e "${AMARELO}1${RESET} Iniciar VM"
  echo -e "${AMARELO}2${RESET} RAM personalizada"
  echo -e "${AMARELO}3${RESET} Parar VM"
  echo -e "${AMARELO}4${RESET} Status da VM"
  echo -e "${AMARELO}5${RESET} Instalar RVNC Viewer (Play Store)"
  echo -e "${AMARELO}6${RESET} Sair"
  echo ""
  read -p "Escolha: " opt

  case $opt in
    1) start_vm ;;
    2) custom_ram ;;
    3) stop_vm ;;
    4) status_vm ;;
    5) open_playstore ;;
    6) exit ;;
    *) echo -e "${VERMELHO}Inválido${RESET}" ;;
  esac

  echo ""
  read -p "ENTER para continuar..."
done

#!/usr/bin/env bash

# Encerra o script imediatamente se algum comando falhar
set -e

# Cores para deixar o visual mais profissional
VERDE='\033[0;32m'
AMARELO='\033[1;33m'
VERMELHO='\033[0;31m'
AZUL='\033[0;34m'
NC='\033[0m' # Sem cor

# Impede rodar como root direto (para não quebrar a variável $USER)
if [ "$EUID" -eq 0 ]; then
    echo -e "${VERMELHO}Erro: Não execute este script com 'sudo' ou como root.${NC}"
    echo "Execute apenas com: ./instalar-samba.sh"
    exit 1
fi

clear
echo -e "${AZUL}====================================================${NC}"
echo -e "${AZUL}       Instalador e Configurador do Samba           ${NC}"
echo -e "${AZUL}====================================================${NC}"
echo -e "Usuário que será configurado: ${VERDE}$USER${NC}\n"
read -p "Pressione [Enter] para iniciar a instalação..."

# 1 - Instalando Samba
echo -e "\n${AMARELO}[1/6] Atualizando repositórios e instalando pacotes do Samba...${NC}"
sudo apt update && sudo apt install -y samba samba-common libcups2 smbclient git

# 2 - Adicionando o usuário ativo aos grupos
echo -e "\n${AMARELO}[2/6] Configurando grupos para o usuário $USER...${NC}"
# Cria o grupo 'samba' caso ele ainda não exista no sistema
sudo groupadd -f samba
sudo usermod -aG samba "$USER"
sudo adduser "$USER" sambashare

# 3 - Permissões
echo -e "\n${AMARELO}[3/6] Ajustando permissões da pasta usershares...${NC}"
sudo mkdir -p /var/lib/samba/usershares
sudo chown root:sambashare /var/lib/samba/usershares
sudo chmod 1770 /var/lib/samba/usershares

# 4 - Definindo senha para o usuário ativo
echo -e "\n${AMARELO}[4/6] Defina a senha do Samba para o usuário $USER:${NC}"
sudo smbpasswd -a "$USER"
sudo smbpasswd -e "$USER"

# 5 - Configurando compartilhamento da pasta HOME
echo -e "\n${AMARELO}[5/6] Baixando arquivo smb.conf e aplicando configurações...${NC}"
# Faz backup do arquivo original antes de substituir
sudo cp /etc/samba/smb.conf /etc/samba/smb.conf.bkp

# Baixa o repositório em uma pasta temporária para não sujar seu diretório atual
TEMP_DIR=$(mktemp -d)
git clone https://github.com/roh031/conf.git "$TEMP_DIR"
sudo cp "$TEMP_DIR/smb.conf" /etc/samba/smb.conf
rm -rf "$TEMP_DIR"

# Testa se o smb.conf baixado não tem erros de sintaxe
echo -e "${AZUL}Verificando sintaxe do smb.conf...${NC}"
testparm -s > /dev/null

# 6 - Finalizar
echo -e "\n${AMARELO}[6/6] Habilitando e iniciando os serviços do Samba...${NC}"
sudo systemctl enable --now smbd.service nmbd.service

echo -e "\n${VERDE}====================================================${NC}"
echo -e "${VERDE}        Instalação concluída com sucesso!           ${NC}"
echo -e "${VERDE}====================================================${NC}"
echo -e "É necessário reiniciar o computador para aplicar as permissões de grupo."

read -p "Deseja reiniciar o computador agora? (s/N): " reiniciar
if [[ "$reiniciar" =~ ^[sS]$ ]]; then
    echo "Reiniciando..."
    sudo reboot
else
    echo -e "${AMARELO}Lembre-se de reiniciar manualmente antes de usar o compartilhamento.${NC}"
fi

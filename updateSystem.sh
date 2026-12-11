#!/usr/bin/env bash

pausar() {
    read -r -p "Concluído! Pressione [Enter] para voltar..."
}

confirmar() {
    local pergunta="$1"
    local resposta

    read -r -p "$pergunta (s/N): " resposta

    case "$resposta" in
        [sS]|[sS][iI][mM])
            return 0
            ;;
        *)
            return 1
            ;;
    esac
}

atualizar_sistema() {
    echo "Atualizando repositórios e pacotes do sistema..."
    sudo apt update && sudo apt dist-upgrade -y
}

atualizar_flatpak() {
    echo "Atualizando pacotes Flatpak..."

    if command -v flatpak >/dev/null 2>&1; then
        flatpak update -y
    else
        echo "Flatpak não encontrado. Etapa ignorada."
    fi
}

limpar_sistema() {
    echo "Limpando cache e removendo pacotes obsoletos..."
    sudo apt clean && sudo apt autoclean && sudo apt autoremove -y
}

limpar_docker() {
    echo "======================================"
    echo "      LIMPEZA DE RECURSOS DO DOCKER"
    echo "======================================"
    echo "Isto remove contêineres parados, imagens,"
    echo "redes e volumes não utilizados."
    echo

    if ! command -v docker >/dev/null 2>&1; then
        echo "Docker não encontrado. Etapa ignorada."
        return
    fi

    if confirmar "Deseja realmente continuar?"; then
        echo "Limpando recursos não utilizados do Docker..."

        # Executa como o usuário logado, sem sudo.
        # Se o script tiver sido iniciado com sudo, volta para esse usuário.
        if [ -n "${SUDO_USER:-}" ] && [ "$SUDO_USER" != "root" ]; then
            sudo -u "$SUDO_USER" docker system prune -a -f --volumes
        else
            docker system prune -a -f --volumes
        fi
    else
        echo "Limpeza do Docker cancelada."
    fi
}

configurar_swap() {
    echo "Configurando swappiness para 10..."
    sudo sysctl vm.swappiness=10
}

while true; do
    clear
    echo "======================================"
    echo "    Menu de Manutenção do Sistema     "
    echo "======================================"
    echo "1) Atualizar repositórios e pacotes do sistema"
    echo "2) Atualizar pacotes Flatpak"
    echo "3) Limpar cache e remover pacotes obsoletos"
    echo "4) Limpar recursos não utilizados do Docker"
    echo "5) Configurar swappiness (vm.swappiness=10)"
    echo "6) Executar manutenção completa (opções 1 a 4)"
    echo "7) Reiniciar o sistema"
    echo "0) Sair"
    echo "======================================"

    read -r -p "Escolha uma opção: " opcao

    case $opcao in
        1)
            atualizar_sistema
            pausar
            ;;
        2)
            atualizar_flatpak
            pausar
            ;;
        3)
            limpar_sistema
            pausar
            ;;
        4)
            limpar_docker
            pausar
            ;;
        5)
            configurar_swap
            pausar
            ;;
        6)
            echo "Executando rotina completa de manutenção..."
            atualizar_sistema
            atualizar_flatpak
            limpar_sistema
            limpar_docker
            echo "Rotina de manutenção concluída!"
            pausar
            ;;
        7)
            echo "======================================"
            echo "       REINICIAR O SISTEMA"
            echo "======================================"

            if confirmar "Deseja realmente reiniciar?"; then
                echo "Reiniciando o sistema..."
                sudo systemctl reboot
            else
                echo "Reinicialização cancelada."
                sleep 2
            fi
            ;;
        0)
            echo "Saindo..."
            exit 0
            ;;
        *)
            echo "Opção inválida! Tente novamente."
            sleep 1.5
            ;;
    esac
done

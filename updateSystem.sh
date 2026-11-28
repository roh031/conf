#!/usr/bin/env bash

while true; do
    clear
    echo "======================================"
    echo "    Menu de Manutenção do Sistema     "
    echo "======================================"
    echo "1) Atualizar repositórios"
    echo "2) Atualizar o sistema"
    echo "3) Atualizar Flatpak"
    echo "4) Limpar o sistema (clean/autoclean)"
    echo "5) Remover lixo (autoremove)"
    echo "6) Configurar swap (swappiness=10)"
    echo "7) Executar tudo (1 a 5)"
    echo "8) Reiniciar o sistema"
    echo "0) Sair"
    echo "======================================"

    read -r -p "Escolha uma opção: " opcao

    case $opcao in
        1)
            echo "Atualizando repositórios..."
            sudo apt update
            read -r -p "Concluído! Pressione [Enter] para voltar..."
            ;;
        2)
            echo "Atualizando o sistema..."
            sudo apt dist-upgrade -y
            read -r -p "Concluído! Pressione [Enter] para voltar..."
            ;;
        3)
            echo "Atualizando pacotes Flatpak..."
            flatpak update -y
            read -r -p "Concluído! Pressione [Enter] para voltar..."
            ;;
        4)
            echo "Limpando cache de pacotes..."
            sudo apt clean && sudo apt autoclean
            read -r -p "Concluído! Pressione [Enter] para voltar..."
            ;;
        5)
            echo "Removendo pacotes desnecessários..."
            sudo apt autoremove -y
            read -r -p "Concluído! Pressione [Enter] para voltar..."
            ;;
        6)
            echo "Configurando swappiness para 10..."
            sudo sysctl vm.swappiness=10
            read -r -p "Concluído! Pressione [Enter] para voltar..."
            ;;
        7)
            echo "Executando rotina completa de atualização e limpeza..."
            sudo apt update && sudo apt dist-upgrade -y
            flatpak update -y
            sudo apt clean && sudo apt autoclean
            sudo apt autoremove -y
            read -r -p "Rotina concluída! Pressione [Enter] para voltar..."
            ;;
        8)
            echo "======================================"
            echo "       REINICIAR O SISTEMA"
            echo "======================================"
            read -r -p "Deseja realmente reiniciar? (s/N): " confirmar

            case "$confirmar" in
                [sS]|[sS][iI][mM])
                    echo "Reiniciando o sistema..."
                    sudo systemctl reboot
                    ;;
                *)
                    echo "Reinicialização cancelada."
                    sleep 2
                    ;;
            esac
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

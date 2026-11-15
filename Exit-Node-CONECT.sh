#!/bin/bash

# Defina o IP do seu exit-node aqui
EXIT_NODE="###.###.###.###"

while true; do
    clear # Limpa a tela do terminal a cada repetição do menu
    echo "======================================"
    echo "   Gerenciador de Exit-Node Tailscale "
    echo "======================================"
    echo "1) Conectar ao Exit-Node (UP)"
    echo "2) Desconectar do Exit-Node (DOWN)"
    echo "3) Verificar status atual"
    echo "4) Sair"
    echo "======================================"

    read -p "Escolha uma opção [1-4]: " opcao

    case $opcao in
        1)
            echo "Conectando ao Exit-Node ($EXIT_NODE)..."
            sudo tailscale up --exit-node="$EXIT_NODE"
            echo "Conectado!"
            sleep 2 # Pausa de 2 segundos para você ler a mensagem
            ;;
        2)
            echo "Desconectando do Exit-Node..."
            sudo tailscale up --exit-node=
            echo "Desconectado!"
            sleep 2
            ;;
        3)
            echo ""
            tailscale status
            echo ""
            read -p "Pressione [Enter] para voltar ao menu..."
            ;;
        4)
            echo "Saindo..."
            exit 0
            ;;
        *)
            echo "Opção inválida! Tente novamente."
            sleep 1.5
            ;;
    esac
done

#!/bin/bash

while true
do
    clear
    echo "===== TALLER 2 - HARDWARE Y SISTEMAS OPERATIVOS ====="
    echo "1. Listar procesos"
    echo "2. Matar proceso"
    echo "3. Listar servicios detenidos"
    echo "4. Activar servicio"
    echo "5. Salir"
    echo
    read -p "Seleccione una opcion: " opcion

    case $opcion in
        1)
            echo "Listar procesos"
            ;;
        2)
            echo "Matar proceso"
            ;;
        3)
            echo "Listar servicios detenidos"
            ;;
        4)
            echo "Activar servicio"
            ;;
        5)
            echo "Saliendo..."
            break
            ;;
        *)
            echo "Opcion invalida"
            ;;
    esac

    echo
    read -p "Presione ENTER para continuar..."
done

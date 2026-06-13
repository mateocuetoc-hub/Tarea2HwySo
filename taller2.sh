#!/bin/bash

# Archivo temporal donde se guardara el ultimo listado de procesos.
# Esto sirve para que la opcion 2 pueda saber que PID corresponde
# al numero secuencial elegido por el usuario.
ARCHIVO_PROCESOS="/tmp/procesos_taller2.txt"

# Archivo temporal donde se guardara el ultimo listado de servicios.
# Esto servira para que la opcion 4 pueda activar un servicio
# usando su numero secuencial y no su nombre directamente.
ARCHIVO_SERVICIOS="/tmp/servicios_taller2.txt"

# Ciclo principal del menu.
# Se repetira hasta que el usuario elija la opcion 5.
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

    # Se lee la opcion ingresada por el usuario.
    read -p "Seleccione una opcion: " opcion

    # case funciona como un switch en C.
    case $opcion in

        1)
            # Opcion 1:
            # Permite ingresar un usuario o *.
            # Si se ingresa *, se listan todos los procesos.
            # Si se ingresa un usuario, se listan solo sus procesos.

            read -p "Ingrese nombre de usuario (* para todos): " usuario

            if [ "$usuario" = "*" ]; then
                # ps -e lista todos los procesos del sistema.
                # -o pid,user,comm indica que solo queremos mostrar:
                # PID, usuario y comando.
                # --no-headers elimina el encabezado de ps.
                ps -e -o pid,user,comm --no-headers > "$ARCHIVO_PROCESOS"
            else
                # ps -u lista los procesos pertenecientes a un usuario especifico.
                ps -u "$usuario" -o pid,user,comm --no-headers > "$ARCHIVO_PROCESOS"
            fi

            # -s verifica que el archivo exista y tenga contenido.
            if [ -s "$ARCHIVO_PROCESOS" ]; then
                echo
                echo "Listado de procesos:"
                echo "N°) PID USUARIO COMANDO"

                # nl enumera las lineas del archivo.
                # less permite mostrar el listado pagina por pagina.
                # Para salir de less se presiona q.
                nl -w1 -s") " "$ARCHIVO_PROCESOS" | less
            else
                echo "No se encontraron procesos para ese usuario."
            fi
            ;;

        2)
            # Opcion 2:
            # Usa el listado generado en la opcion 1.
            # El usuario ingresa un numero secuencial.
            # El script obtiene el PID real de esa linea y mata el proceso.

            if [ ! -s "$ARCHIVO_PROCESOS" ]; then
                echo "Primero debe listar procesos usando la opcion 1."
            else
                echo "Procesos listados anteriormente:"
                echo "N°) PID USUARIO COMANDO"

                # Se vuelve a mostrar el ultimo listado de procesos.
                nl -w1 -s") " "$ARCHIVO_PROCESOS"

                echo
                read -p "Ingrese el numero secuencial del proceso a matar: " numero

                # sed -n "${numero}p" obtiene la linea numero X del archivo.
                # awk '{print $1}' obtiene la primera columna, que corresponde al PID.
                pid=$(sed -n "${numero}p" "$ARCHIVO_PROCESOS" | awk '{print $1}')

                if [ -z "$pid" ]; then
                    echo "Numero invalido."
                else
                    echo "Proceso seleccionado:"
                    sed -n "${numero}p" "$ARCHIVO_PROCESOS"

                    echo
                    read -p "¿Esta seguro que desea matar este proceso? (s/n): " confirmar

                    if [ "$confirmar" = "s" ] || [ "$confirmar" = "S" ]; then
                        # kill envia una senal de termino al proceso indicado.
                        kill "$pid"

                        # $? guarda el resultado del ultimo comando ejecutado.
                        # Si es 0, significa que el comando funciono correctamente.
                        if [ $? -eq 0 ]; then
                            echo "Proceso con PID $pid finalizado correctamente."
                        else
                            echo "No se pudo matar el proceso. Puede que necesite permisos de administrador."
                        fi
                    else
                        echo "Operacion cancelada."
                    fi
                fi
            fi
            ;;

        3)
            # Opcion 3:
            # Lista los servicios instalados que NO estan corriendo.
            # Se usa systemctl para obtener los servicios del sistema.

            systemctl list-units --type=service --all --no-legend --no-pager | awk '$4 != "running" {print $1}' > "$ARCHIVO_SERVICIOS"

            if [ -s "$ARCHIVO_SERVICIOS" ]; then
                echo
                echo "Servicios que NO estan corriendo:"
                echo "N°) SERVICIO"

                # Se enumeran los servicios y se muestran pagina por pagina.
                nl -w1 -s") " "$ARCHIVO_SERVICIOS" | less
            else
                echo "No se encontraron servicios detenidos."
            fi
            ;;

        4)
            # Opcion 4:
            # Todavia falta implementarla.
            # Esta opcion debe activar un servicio usando el numero
            # secuencial mostrado en la opcion 3.

            echo "Activar servicio"
            ;;

        5)
            # Opcion 5:
            # Finaliza el ciclo y termina el script.

            echo "Saliendo..."
            break
            ;;

        *)
            # Cualquier opcion distinta de 1, 2, 3, 4 o 5 se considera invalida.

            echo "Opcion invalida"
            ;;
    esac

    echo
    read -p "Presione ENTER para continuar..."
done

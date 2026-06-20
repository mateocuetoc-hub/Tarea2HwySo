#!/bin/bash

# ============================================================
# Taller 2 - Hardware y Sistemas Operativos
# Script para administrar procesos y servicios usando Bash.
# Menú implementado con select, siguiendo el ejemplo del profesor.
# ============================================================

# Archivo temporal donde se guardará el último listado de procesos.
# Esto permite que la opción 2 pueda matar un proceso usando
# el número secuencial mostrado en la opción 1.
ARCHIVO_PROCESOS="/tmp/procesos_taller2.txt"

# Archivo temporal donde se guardará el último listado de servicios.
# Esto permite que la opción 4 pueda activar un servicio usando
# el número secuencial mostrado en la opción 3.
ARCHIVO_SERVICIOS="/tmp/servicios_taller2.txt"

# PS3 define el texto que aparece cuando select pide una opción.
# Esto es propio de los menús hechos con select en Bash.
PS3="Seleccione una opcion: "

# Vector con las opciones del menú.
# Bash usará este arreglo para mostrar automáticamente:
# 1) Listar procesos
# 2) Matar proceso
# etc.
opciones=(
    "Listar procesos"
    "Matar proceso"
    "Listar servicios detenidos"
    "Activar servicio"
    "Salir"
)

echo "===== TALLER 2 - HARDWARE Y SISTEMAS OPERATIVOS ====="
echo

# select crea automáticamente un menú usando el vector de opciones.
# La variable opc tomará el texto de la opción elegida.
select opc in "${opciones[@]}"
do
    case $opc in

        "Listar procesos")
            # ------------------------------------------------------------
            # Opción 1:
            # Lista procesos de un usuario específico o de todos los usuarios.
            # Si el usuario escribe *, se muestran todos los procesos.
            # Si escribe un nombre, se muestran solo los procesos de ese usuario.
            # ------------------------------------------------------------

            read -p "Ingrese nombre de usuario (* para todos): " usuario

            if [ "$usuario" = "*" ]; then
                # ps -e lista todos los procesos del sistema.
                # -o pid,user,comm indica que queremos mostrar PID, usuario y comando.
                # --no-headers elimina la cabecera para que el archivo quede limpio.
                ps -e -o pid,user,comm --no-headers > "$ARCHIVO_PROCESOS"
            else
                # ps -u lista los procesos pertenecientes a un usuario específico.
                ps -u "$usuario" -o pid,user,comm --no-headers > "$ARCHIVO_PROCESOS"
            fi

            # -s verifica si el archivo existe y tiene contenido.
            if [ -s "$ARCHIVO_PROCESOS" ]; then
                echo
                echo "Listado de procesos:"
                echo "N°) PID USUARIO COMANDO"

                # nl enumera las líneas del archivo.
                # less permite ver el listado página por página.
                # Para salir de less se presiona q.
                nl -w1 -s") " "$ARCHIVO_PROCESOS" | less
            else
                echo "No se encontraron procesos para ese usuario."
            fi
            ;;

        "Matar proceso")
            # ------------------------------------------------------------
            # Opción 2:
            # Mata un proceso usando el número secuencial mostrado en opción 1.
            # El usuario NO ingresa el PID directamente.
            # Primero se obtiene la línea elegida y luego se extrae el PID.
            # ------------------------------------------------------------

            if [ ! -s "$ARCHIVO_PROCESOS" ]; then
                echo "Primero debe listar procesos usando la opcion 1."
            else
                echo
                echo "Procesos listados anteriormente:"
                echo "N°) PID USUARIO COMANDO"
                nl -w1 -s") " "$ARCHIVO_PROCESOS"

                echo
                read -p "Ingrese el numero secuencial del proceso a matar: " numero

                # Validamos que el usuario haya ingresado solo números.
                if [[ ! "$numero" =~ ^[0-9]+$ ]]; then
                    echo "Numero invalido."
                else
                    # sed obtiene la línea número X del archivo.
                    # awk obtiene la primera columna de esa línea, que corresponde al PID.
                    pid=$(sed -n "${numero}p" "$ARCHIVO_PROCESOS" | awk '{print $1}')

                    if [ -z "$pid" ]; then
                        echo "Numero invalido."
                    else
                        echo
                        echo "Proceso seleccionado:"
                        sed -n "${numero}p" "$ARCHIVO_PROCESOS"

                        echo
                        read -p "¿Esta seguro que desea matar este proceso? (s/n): " confirmar

                        if [ "$confirmar" = "s" ] || [ "$confirmar" = "S" ]; then
                            # kill envía una señal de término al proceso indicado.
                            kill "$pid"

                            # $? contiene el resultado del último comando ejecutado.
                            # Si vale 0, significa que el comando funcionó correctamente.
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
            fi
            ;;

        "Listar servicios detenidos")
            # ------------------------------------------------------------
            # Opción 3:
            # Lista servicios que NO están corriendo.
            # Se usa systemctl para obtener servicios del sistema.
            # Luego awk filtra los servicios cuyo estado no sea running.
            # ------------------------------------------------------------

            systemctl list-units --type=service --all --no-legend --no-pager | awk '$4 != "running" {print $1}' > "$ARCHIVO_SERVICIOS"

            if [ -s "$ARCHIVO_SERVICIOS" ]; then
                echo
                echo "Servicios que NO estan corriendo:"
                echo "N°) SERVICIO"

                # Mostramos los servicios enumerados y página por página.
                nl -w1 -s") " "$ARCHIVO_SERVICIOS" | less
            else
                echo "No se encontraron servicios detenidos."
            fi
            ;;

        "Activar servicio")
            # ------------------------------------------------------------
            # Opción 4:
            # Activa/inicia un servicio usando el número secuencial
            # mostrado en la opción 3.
            # Se usa sudo systemctl start nombre_servicio.
            # ------------------------------------------------------------

            if [ ! -s "$ARCHIVO_SERVICIOS" ]; then
                echo "Primero debe listar servicios detenidos usando la opcion 3."
            else
                echo
                echo "Servicios listados anteriormente:"
                echo "N°) SERVICIO"
                nl -w1 -s") " "$ARCHIVO_SERVICIOS"

                echo
                read -p "Ingrese el numero secuencial del servicio a activar: " numero

                # Validamos que el usuario haya ingresado solo números.
                if [[ ! "$numero" =~ ^[0-9]+$ ]]; then
                    echo "Numero invalido."
                else
                    # Obtenemos el nombre del servicio desde la línea elegida.
                    servicio=$(sed -n "${numero}p" "$ARCHIVO_SERVICIOS")

                    if [ -z "$servicio" ]; then
                        echo "Numero invalido."
                    else
                        echo
                        echo "Servicio seleccionado: $servicio"

                        read -p "¿Esta seguro que desea activar este servicio? (s/n): " confirmar

                        if [ "$confirmar" = "s" ] || [ "$confirmar" = "S" ]; then
                            # systemctl start intenta iniciar el servicio.
                            # Se usa sudo porque normalmente iniciar servicios requiere permisos.
                            sudo systemctl start "$servicio"

                            if [ $? -eq 0 ]; then
                                echo "Servicio $servicio activado correctamente."
                            else
                                echo "No se pudo activar el servicio $servicio."
                            fi
                        else
                            echo "Operacion cancelada."
                        fi
                    fi
                fi
            fi
            ;;

        "Salir")
            # ------------------------------------------------------------
            # Opción 5:
            # Termina el menú usando break, igual que el ejemplo del profesor.
            # ------------------------------------------------------------

            echo "Finalizamos el menu con un break."
            break
            ;;

        *)
            # ------------------------------------------------------------
            # Caso por defecto:
            # Si el usuario ingresa una opción incorrecta.
            # ------------------------------------------------------------

            echo "Opcion incorrecta."
            ;;
    esac

    echo
    read -p "Presione ENTER para continuar..."
    echo
done

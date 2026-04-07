#!/bin/bash

# Función para agregar usuarios con home directory y shell bash
agregar_usuario() {
    local usuario=$(zenity --entry --title="Agregar Usuario" --text="Ingrese el nombre del usuario:")
    if [ -z "$usuario" ]; then
        zenity --error --text="No se ingresó nombre de usuario"
        return 1
    fi
    
    # Crear usuario con directorio home y shell bash
    sudo useradd -m -s /bin/bash "$usuario" 2>/tmp/error_usuario.txt
    if [ $? -eq 0 ]; then
        # Establecer contraseña
        local password=$(zenity --password --title="Contraseña" --text="Ingrese la contraseña para $usuario:")
        if [ -n "$password" ]; then
            echo -e "$password\n$password" | sudo passwd "$usuario" >/dev/null 2>>/tmp/error_usuario.txt
        fi
        zenity --info --text="Usuario $usuario creado correctamente con shell bash y directorio home"
    else
        zenity --error --text="Error al crear usuario:\n$(cat /tmp/error_usuario.txt)"
        return 1
    fi
}

# Función para agregar grupos
agregar_grupo() {
    local grupo=$(zenity --entry --title="Agregar Grupo" --text="Ingrese el nombre del grupo:")
    if [ -z "$grupo" ]; then
        zenity --error --text="No se ingresó nombre de grupo"
        return 1
    fi
    
    sudo groupadd "$grupo" 2>/tmp/error_grupo.txt
    if [ $? -eq 0 ]; then
        zenity --info --text="Grupo $grupo creado correctamente"
    else
        zenity --error --text="Error al crear grupo:\n$(cat /tmp/error_grupo.txt)"
        return 1
    fi
}

# Función para borrar usuarios
borrar_usuario() {
    local usuario=$(zenity --entry --title="Borrar Usuario" --text="Ingrese el nombre del usuario a borrar:")
    if [ -z "$usuario" ]; then
        zenity --error --text="No se ingresó nombre de usuario"
        return 1
    fi
    
    zenity --question --text="¿Desea borrar también el directorio home del usuario?" --ok-label="Sí" --cancel-label="No"
    local borrar_home=$?
    
    if [ $borrar_home -eq 0 ]; then
        sudo userdel -r "$usuario" 2>/tmp/error_borrar_usuario.txt
    else
        sudo userdel "$usuario" 2>/tmp/error_borrar_usuario.txt
    fi
    
    if [ $? -eq 0 ]; then
        zenity --info --text="Usuario $usuario borrado correctamente"
    else
        zenity --error --text="Error al borrar usuario:\n$(cat /tmp/error_borrar_usuario.txt)"
        return 1
    fi
}

# Función para borrar grupos
borrar_grupo() {
    local grupo=$(zenity --entry --title="Borrar Grupo" --text="Ingrese el nombre del grupo a borrar:")
    if [ -z "$grupo" ]; then
        zenity --error --text="No se ingresó nombre de grupo"
        return 1
    fi
    
    sudo groupdel "$grupo" 2>/tmp/error_borrar_grupo.txt
    if [ $? -eq 0 ]; then
        zenity --info --text="Grupo $grupo borrado correctamente"
    else
        zenity --error --text="Error al borrar grupo:\n$(cat /tmp/error_borrar_grupo.txt)"
        return 1
    fi
}

# Función para crear carpeta
crear_carpeta() {
    local ruta=$(zenity --file-selection --directory --title="Seleccione donde crear la carpeta" --save)
    if [ -z "$ruta" ]; then
        zenity --error --text="No se seleccionó ubicación para la carpeta"
        return 1
    fi
    
    local nombre_carpeta=$(zenity --entry --title="Nombre de Carpeta" --text="Ingrese el nombre de la carpeta:")
    if [ -z "$nombre_carpeta" ]; then
        zenity --error --text="No se ingresó nombre de carpeta"
        return 1
    fi
    
    mkdir -p "$ruta/$nombre_carpeta" 2>/tmp/error_carpeta.txt
    if [ $? -eq 0 ]; then
        zenity --info --text="Carpeta $nombre_carpeta creada correctamente en $ruta"
    else
        zenity --error --text="Error al crear carpeta:\n$(cat /tmp/error_carpeta.txt)"
        return 1
    fi
}

# Función para asignar grupo a carpeta
asignar_grupo() {
    local carpeta=$(zenity --file-selection --directory --title="Seleccione la carpeta")
    if [ -z "$carpeta" ]; then
        zenity --error --text="No se seleccionó carpeta"
        return 1
    fi
    
    local grupo=$(zenity --entry --title="Asignar Grupo" --text="Ingrese el nombre del grupo:")
    if [ -z "$grupo" ]; then
        zenity --error --text="No se ingresó nombre de grupo"
        return 1
    fi
    
    # Asignar grupo y permisos
    sudo chgrp "$grupo" "$carpeta" 2>/tmp/error_asignar_grupo.txt
    sudo chmod g+rwx "$carpeta" 2>>/tmp/error_asignar_grupo.txt
    
    if [ $? -eq 0 ]; then
        zenity --info --text="Grupo $grupo asignado correctamente a la carpeta con permisos rwx"
    else
        zenity --error --text="Error al asignar grupo:\n$(cat /tmp/error_asignar_grupo.txt)"
        return 1
    fi
}

# Función para agregar carpeta a Samba
agregar_samba() {
    local carpeta=$(zenity --file-selection --directory --title="Seleccione la carpeta para compartir")
    if [ -z "$carpeta" ]; then
        zenity --error --text="No se seleccionó carpeta"
        return 1
    fi
    
    local nombre_share=$(zenity --entry --title="Nombre del Share" --text="Ingrese el nombre para el recurso compartido:")
    if [ -z "$nombre_share" ]; then
        zenity --error --text="No se ingresó nombre para el recurso"
        return 1
    fi
    
    # Verificar si samba está instalado
    if ! command -v smbd &>/dev/null; then
        zenity --question --text="Samba no está instalado. ¿Desea instalarlo ahora?" --ok-label="Sí" --cancel-label="No"
        if [ $? -eq 0 ]; then
            sudo apt-get install samba -y 2>/tmp/error_samba_install.txt
            if [ $? -ne 0 ]; then
                zenity --error --text="Error al instalar Samba:\n$(cat /tmp/error_samba_install.txt)"
                return 1
            fi
        else
            return 1
        fi
    fi
    
    # Crear backup del archivo de configuración
    sudo cp /etc/samba/smb.conf /etc/samba/smb.conf.bak
    
    # Añadir la configuración al archivo smb.conf
    echo -e "\n[$nombre_share]" | sudo tee -a /etc/samba/smb.conf > /dev/null
    echo "path = $carpeta" | sudo tee -a /etc/samba/smb.conf > /dev/null
    echo "browseable = yes" | sudo tee -a /etc/samba/smb.conf > /dev/null
    echo "read only = no" | sudo tee -a /etc/samba/smb.conf > /dev/null
    echo "guest ok = no" | sudo tee -a /etc/samba/smb.conf > /dev/null
    echo "create mask = 0770" | sudo tee -a /etc/samba/smb.conf > /dev/null
    echo "directory mask = 0770" | sudo tee -a /etc/samba/smb.conf > /dev/null
    
    # Reiniciar Samba
    sudo systemctl restart smbd 2>/tmp/error_samba.txt
    if [ $? -eq 0 ]; then
        zenity --info --text="Carpeta compartida como $nombre_share en Samba correctamente"
    else
        sudo mv /etc/samba/smb.conf.bak /etc/samba/smb.conf
        zenity --error --text="Error al reiniciar Samba:\n$(cat /tmp/error_samba.txt)"
        return 1
    fi
}

# Función para mostrar el menú principal
mostrar_menu() {
    while true; do
        opcion=$(zenity --list --title="Menú de Administración del Sistema" \
            --text="Seleccione una opción:" \
            --column="Opción" --column="Descripción" \
            "1" "Agregar Usuarios" \
            "2" "Agregar Grupos" \
            "3" "Borrar Usuarios" \
            "4" "Borrar Grupos" \
            "5" "Crear Carpeta" \
            "6" "Asignar Grupo a una Carpeta" \
            "7" "Agregar la carpeta a Samba" \
            "8" "Salir" \
            --height=350 --width=500)
        
        # Salir si el usuario cierra la ventana
        if [ $? -ne 0 ]; then
            exit 0
        fi
        
        case "$opcion" in
            "1") agregar_usuario ;;
            "2") agregar_grupo ;;
            "3") borrar_usuario ;;
            "4") borrar_grupo ;;
            "5") crear_carpeta ;;
            "6") asignar_grupo ;;
            "7") agregar_samba ;;
            "8") exit 0 ;;
            *) zenity --error --text="Opción no válida" ;;
        esac
        
        # Pausa antes de mostrar el menú nuevamente
        zenity --question --text="¿Desea realizar otra operación?" --ok-label="Sí" --cancel-label="No"
        if [ $? -ne 0 ]; then
            exit 0
        fi
    done
}

# Verificar si zenity está instalado
if ! command -v zenity &>/dev/null; then
    echo "Zenity no está instalado. Instalándolo ahora..."
    sudo apt-get install zenity -y
    if [ $? -ne 0 ]; then
        echo "No se pudo instalar Zenity. Por favor instálelo manualmente."
        exit 1
    fi
fi

# Verificar si se está ejecutando como root
if [ "$(id -u)" -ne 0 ]; then
    zenity --error --text="Este script debe ejecutarse como root o con sudo"
    exit 1
fi

# Mostrar el menú principal
mostrar_menu

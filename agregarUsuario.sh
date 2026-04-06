#!/bin/bash
usuario=""
opcion=""
agregar_usaurio(){
	echo "Como se llama el usuario"
	read usuario
	sudo useradd -m $usuario -s /bin/bash
}

while [ "$opcion" != "0" ];do
	echo "Ingrese una opcion"
	echo "1)Crear un usuario"
	echo "2) Borrar un usuario"
	echo "3)Agregar una contra"
	echo "4)Cambiar contra"
	echo "5) Crear un grupo"
	echo "6) Agregar usuarios a un grupo"
	echo "0) Salir"
	read opcion
	case $opcion in 
		1) crear_usuario
		;;
        2)
        ;;
	esac
done



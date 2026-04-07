#!/bin/bash
usuario=""
usuarioB=""
usuarioC=""
usuarioD=""
grupo=""
grupoA=""
opcion=""
crear_usaurio(){
	echo "Como se llama el usuario"
	read usuario
	sudo useradd -m $usuario -s /bin/bash
}
borrar_usuario(){
	echo "Ingrese el nombre del usuario"
	read usuarioB
	sudo userdel -r $usuarioB
}
agregarContra(){
	echo "Ingrese el nombre del usuario"
	read usuarioC
	sudo passwd $usuarioC 
}
crear_grupo(){
	echo "Ingrese el nombre del grupo"
	read grupo
	sudo addgroup $grupo 
}
agregar_usuarios_grupo(){
	echo "ingrese el nombre del usuario"
	read usuarioD
	echo "Ingrese el nombre del grupo"
	read grupoA
	sudo usermod -aG $grupoA $usuarioD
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
        2)borrar_usuario
        ;;
		3) agregarContra
		;;
		4) agregarContra
		;;
		5)crear_grupo
		;;
		6) agregar_usuarios_grupo
		;;
		0) echo "Aplicacion finalizada"
		;;
		*) echo "Ingrese una opcion valida"
	esac
done



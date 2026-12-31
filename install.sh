#!/bin/bash
# Script de instalación para repositorio xfce422 (formato deb822, como gestiona Repo Selector)

# Colores para mensajes
GREEN="\033[0;32m"
RED="\033[0;31m"
NC="\033[0m"

# Verificar si se ejecuta como root
if [ "$(id -u)" != "0" ]; then
    echo -e "${RED}Este script debe ejecutarse como root${NC}"
    exit 1
fi

# Crear directorio de llavero GPG
mkdir -p /usr/share/keyrings

# Descargar e importar clave GPG
echo -e "${GREEN}Descargando clave GPG...${NC}"
if ! wget -qO - https://raw.githubusercontent.com/SoplosLinux/xfce422/main/public.key | gpg --dearmor --yes -o /usr/share/keyrings/xfce422.gpg; then
    echo -e "${RED}Error al descargar la clave GPG${NC}"
    exit 1
fi

# Verificar que la clave se descargó correctamente
if [ ! -s /usr/share/keyrings/xfce422.gpg ]; then
    echo -e "${RED}Error: La clave GPG está vacía o no se instaló${NC}"
    exit 1
fi

# Configurar repositorio (deb822). Mismo contenido que el paquete xfce422-repo.
echo -e "${GREEN}Configurando repositorio...${NC}"
cat > /etc/apt/sources.list.d/xfce422.sources <<'EOF'
# Xfce 4.22 for Soplos Linux Tyron
Types: deb
URIs: https://raw.githubusercontent.com/SoplosLinux/xfce422/main/
Suites: stable
Components: main
Signed-By: /usr/share/keyrings/xfce422.gpg
EOF

# Actualizar índices
echo -e "${GREEN}Actualizando índices...${NC}"
rm -f /var/lib/apt/lists/*xfce422*
if ! apt-get update; then
    echo -e "${RED}Error al actualizar los índices${NC}"
    exit 1
fi

# Verificar que el repositorio está configurado
if ! apt-cache policy | grep -q "raw.githubusercontent.com/SoplosLinux/xfce422/main"; then
    echo -e "${RED}Error: El repositorio no se configuró correctamente${NC}"
    exit 1
fi

echo -e "${GREEN}¡Repositorio instalado correctamente!${NC}"

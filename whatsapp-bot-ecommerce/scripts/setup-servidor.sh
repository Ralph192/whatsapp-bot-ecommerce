#!/bin/bash
# ================================================================
# setup-servidor.sh
# Script de configuración inicial del servidor Hetzner
# Ejecutar como root después de la primera conexión SSH
# ================================================================

set -e  # detiene el script si cualquier comando falla

echo "========================================"
echo "  CONFIGURACIÓN INICIAL DEL SERVIDOR"
echo "========================================"

# ─── 1. ACTUALIZAR EL SISTEMA ───────────────────────────────────
echo "[1/7] Actualizando el sistema..."
apt update && apt upgrade -y

# ─── 2. INSTALAR HERRAMIENTAS BÁSICAS ───────────────────────────
echo "[2/7] Instalando herramientas básicas..."
apt install -y curl wget git ufw nano htop

# ─── 3. CREAR USUARIO NO-ROOT ───────────────────────────────────
echo "[3/7] Creando usuario 'botadmin'..."
useradd -m -s /bin/bash botadmin
usermod -aG sudo botadmin
echo "IMPORTANTE: Establece la contraseña del usuario botadmin:"
passwd botadmin

# ─── 4. CONFIGURAR FIREWALL ─────────────────────────────────────
echo "[4/7] Configurando firewall UFW..."
ufw default deny incoming
ufw default allow outgoing
ufw allow ssh        # puerto 22
ufw allow 80         # HTTP
ufw allow 443        # HTTPS
ufw allow 81         # Panel Nginx Proxy Manager (temporal)
ufw --force enable
echo "Firewall configurado."
ufw status

# ─── 5. INSTALAR DOCKER ─────────────────────────────────────────
echo "[5/7] Instalando Docker..."
curl -fsSL https://get.docker.com | sh
usermod -aG docker botadmin
echo "Docker instalado."
docker --version

# ─── 6. INSTALAR DOCKER COMPOSE ─────────────────────────────────
echo "[6/7] Instalando Docker Compose..."
apt install -y docker-compose-plugin
echo "Docker Compose instalado."
docker compose version

# ─── 7. CLONAR EL REPOSITORIO ───────────────────────────────────
echo "[7/7] Clonando repositorio del proyecto..."
cd /opt
git clone https://github.com/Ralph192/whatsapp-bot-ecommerce.git bot
cd bot
echo "Repositorio clonado en /opt/bot"

echo ""
echo "========================================"
echo "  CONFIGURACIÓN COMPLETADA"
echo "========================================"
echo ""
echo "Próximos pasos:"
echo "  1. cd /opt/bot"
echo "  2. cp .env.example .env"
echo "  3. nano .env  (rellena tus variables)"
echo "  4. docker compose up -d"
echo ""
echo "IMPORTANTE: Reinicia la sesión SSH para que"
echo "los cambios de grupo de Docker tomen efecto."

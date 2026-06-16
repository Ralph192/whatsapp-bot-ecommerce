# ================================================================
# nginx-subdominios.md
# Guía para configurar subdominios en Nginx Proxy Manager
# ================================================================

## Subdominios a configurar

Una vez que Nginx Proxy Manager esté corriendo en http://IP:81,
configura estos Proxy Hosts:

| Subdominio           | Servicio interno  | Puerto |
|----------------------|-------------------|--------|
| chat.TUDOMINIO.com   | bot_chatwoot      | 3000   |
| n8n.TUDOMINIO.com    | bot_n8n           | 5678   |
| flowise.TUDOMINIO.com| bot_flowise       | 3000   |

## Pasos para cada subdominio

1. Panel Nginx (http://IP:81) → "Proxy Hosts" → "Add Proxy Host"
2. Domain Names: subdominio.tudominio.com
3. Forward Hostname: nombre_del_contenedor (ej: bot_n8n)
4. Forward Port: puerto del servicio
5. Pestaña "SSL" → Request a new SSL Certificate → Enable Force SSL
6. Guardar

## DNS — Apuntar dominio al servidor

En tu proveedor de dominio (Namecheap, GoDaddy, Porkbun, etc.):

Tipo  | Host              | Valor
------|-------------------|------------------
A     | @                 | IP_DEL_SERVIDOR
A     | chat              | IP_DEL_SERVIDOR
A     | n8n               | IP_DEL_SERVIDOR
A     | flowise           | IP_DEL_SERVIDOR

Espera 5-30 minutos para que propague el DNS antes de pedir SSL.

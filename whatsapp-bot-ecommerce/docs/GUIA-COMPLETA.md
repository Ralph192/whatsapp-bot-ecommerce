# ================================================================
# GUÍA COMPLETA — WhatsApp Bot E-commerce
# ================================================================

## RESUMEN DEL SISTEMA

Cliente WhatsApp → Meta API → n8n (webhook) → FlowiseAI (IA + RAG)
→ ¿Compra? → Wompi (pago) → Confirmación
→ ¿Asesor? → Chatwoot (humano)
Todo corre en un VPS Hetzner con Docker Compose.

---

## FASE 1 — PREPARACIÓN (antes del servidor)

### Paso 1.1 — Contratar servidor Hetzner
1. Ve a https://hetzner.com → Cloud → Registrate
2. Crea un proyecto → Add Server
3. Ubicación: Nuremberg o Helsinki (más baratos)
4. Sistema: Ubuntu 24.04
5. Tipo: CPX21 (~$7.5/mes)
6. Agrega tu SSH key si tienes, o usa contraseña
7. Guarda la IP que te dan

### Paso 1.2 — Comprar dominio
Opciones baratas:
- https://porkbun.com (más barato, ~$10/año)
- https://namecheap.com
Elige un .com relacionado a tu tienda.

### Paso 1.3 — Generar claves seguras
Ejecuta estos comandos en Git Bash para generar claves:
```bash
# Para N8N_ENCRYPTION_KEY
openssl rand -hex 32

# Para CHATWOOT_SECRET
openssl rand -hex 64
```
Guarda los resultados — los necesitas en el .env

---

## FASE 2 — SERVIDOR (semana 1)

### Paso 2.1 — Primera conexión SSH
```bash
ssh root@IP_DEL_SERVIDOR
```

### Paso 2.2 — Ejecutar script de configuración
```bash
# Sube el script al servidor
scp scripts/setup-servidor.sh root@IP:/root/

# Conéctate y ejecútalo
ssh root@IP
chmod +x setup-servidor.sh
./setup-servidor.sh
```

### Paso 2.3 — Configurar variables de entorno
```bash
cd /opt/bot
cp .env.example .env
nano .env
# Rellena todos los valores <CAMBIAR>
# Ctrl+X → Y → Enter para guardar
```

### Paso 2.4 — Levantar todos los servicios
```bash
docker compose up -d
```

Verificar que todos están corriendo:
```bash
docker ps
```
Deberías ver: nginx, postgres, redis, n8n, flowise, chatwoot_app, chatwoot_worker

### Paso 2.5 — Configurar Nginx Proxy Manager
1. Ve a http://IP_SERVIDOR:81
2. Login inicial: admin@example.com / changeme
3. Cambia email y contraseña inmediatamente
4. Configura los subdominios según nginx/subdominios.md

---

## FASE 3 — META CLOUD API (semana 3)

### Paso 3.1 — Crear cuenta Meta Business
1. Ve a https://business.facebook.com
2. Crea una cuenta Business
3. Verifica tu identidad (puede tomar 1-2 días)

### Paso 3.2 — Crear app en Meta Developers
1. Ve a https://developers.facebook.com
2. Create App → Business → Siguiente
3. Agrega producto: WhatsApp
4. Anota: Phone Number ID, WABA ID, Access Token

### Paso 3.3 — Configurar webhook en n8n
1. En n8n crea un workflow con trigger "Webhook"
2. Copia la URL del webhook (ej: https://n8n.tudominio.com/webhook/whatsapp)
3. En Meta Developers → WhatsApp → Configuration → Webhook
4. Pega la URL y el VERIFY_TOKEN que pusiste en .env
5. Suscríbete a: messages

---

## FASE 4 — FLOWISEAI Y RAG (semana 3)

### Paso 4.1 — Acceder a FlowiseAI
1. Ve a https://flowise.tudominio.com
2. Login con FLOWISE_USERNAME y FLOWISE_PASSWORD del .env

### Paso 4.2 — Crear el chatflow base
1. Add New Chatflow
2. Agrega estos nodos en orden:
   - Buffer Memory (memoria de conversación)
   - ChatAnthropic o ChatGroq (el LLM)
   - Conversational Retrieval QA Chain
   - Pinecone o Qdrant (Vector Store)

### Paso 4.3 — Cargar el catálogo (RAG)
1. Prepara tu catálogo en formato TXT o PDF
   Ejemplo de formato:
   ```
   Producto: Camiseta Azul Talla M
   Precio: $45.000 COP
   Stock: 15 unidades
   Descripción: Camiseta de algodón 100%...
   ```
2. En FlowiseAI → Document Loaders → Text File
3. Conecta al Vector Store
4. Click "Upsert" para cargar los documentos

### Paso 4.4 — Probar el chatflow
1. Click en el ícono de chat (esquina inferior derecha)
2. Pregunta: "¿Tienen camisetas azules talla M?"
3. Debería responder con info de tu catálogo

---

## FASE 5 — N8N WORKFLOWS (semana 3-4)

### Workflow 1 — Recibir mensaje de WhatsApp
```
Trigger: Webhook (POST /webhook/whatsapp)
→ Nodo: IF (¿es un mensaje de texto?)
→ Nodo: HTTP Request (envía a FlowiseAI)
→ Nodo: HTTP Request (responde por Meta API)
```

### Workflow 2 — Detectar intención de compra
```
Trigger: llamado desde Workflow 1
→ Nodo: IF (respuesta contiene "comprar/precio/pagar")
→ Nodo: HTTP Request (genera link Wompi)
→ Nodo: HTTP Request (envía link por WhatsApp)
```

### Workflow 3 — Confirmar pago Wompi
```
Trigger: Webhook (POST /webhook/wompi)
→ Nodo: IF (evento = "transaction.updated" y status = "APPROVED")
→ Nodo: PostgreSQL (actualiza inventario)
→ Nodo: HTTP Request (envía confirmación al cliente)
```

### Workflow 4 — Handoff a Chatwoot
```
Trigger: llamado cuando bot detecta necesidad de asesor
→ Nodo: HTTP Request (crea conversación en Chatwoot API)
→ Nodo: HTTP Request (notifica al cliente que un asesor lo atenderá)
```

---

## FASE 6 — WOMPI (semana 4)

### Paso 6.1 — Crear cuenta Wompi
1. Ve a https://wompi.com
2. Registrate como comercio
3. Verifica tu cuenta bancaria colombiana
4. En el dashboard: Developers → API Keys
5. Copia Public Key, Private Key y Events Secret al .env

### Paso 6.2 — Configurar webhook de pagos
1. En Wompi Dashboard → Webhooks
2. URL: https://n8n.tudominio.com/webhook/wompi
3. Eventos: transaction.updated

---

## FASE 7 — CHATWOOT (semana 5)

### Paso 7.1 — Configuración inicial
1. Ve a https://chat.tudominio.com
2. Crea cuenta de administrador
3. Settings → Inboxes → Add Inbox
4. Tipo: API (para conectar con n8n)
5. Guarda el API Access Token

### Paso 7.2 — Conectar con n8n
En el Workflow 4 de n8n:
- URL: https://chat.tudominio.com/api/v1/accounts/1/conversations
- Header: api_access_token: TU_TOKEN_CHATWOOT
- Body: { contact_id, inbox_id, additional_attributes }

---

## FASE 8 — PORTAFOLIO (semana 6)

### Checklist final
- [ ] README.md actualizado con arquitectura
- [ ] Diagrama del sistema (ver docs/arquitectura.md)
- [ ] Variables sensibles en .env (nunca en GitHub)
- [ ] Commits descriptivos en el historial
- [ ] Demo grabado del flujo completo
- [ ] LinkedIn actualizado con el proyecto

---

## COMANDOS ÚTILES DEL DÍA A DÍA

```bash
# Ver estado de todos los servicios
docker ps

# Ver logs de un servicio específico
docker compose logs -f n8n
docker compose logs -f flowise

# Reiniciar un servicio
docker compose restart n8n

# Actualizar imágenes a la última versión
docker compose pull
docker compose up -d

# Apagar todo (NO borra datos)
docker compose down

# Backup de la base de datos
docker exec bot_postgres pg_dumpall -U botuser > backup.sql
```

---

## COSTOS MENSUALES

| Concepto              | Costo        |
|-----------------------|--------------|
| Hetzner CPX21         | ~$7.5/mes    |
| Dominio .com          | ~$1/mes      |
| Backups Hetzner       | ~$1.5/mes    |
| Meta Cloud API        | $0 (1000 conv gratis) |
| IA (Groq gratis)      | $0           |
| Wompi                 | 2.49% + $900 COP/tx |
| **TOTAL**             | **~$10/mes** |

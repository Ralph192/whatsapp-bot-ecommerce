# 🤖 WhatsApp Bot E-commerce

Bot de ventas automatizadas por WhatsApp con IA, pagos automáticos y handoff a asesor humano.

## Stack

| Capa | Herramienta |
|------|-------------|
| Canal WhatsApp | Meta Cloud API |
| IA del bot | FlowiseAI + RAG |
| Automatización | n8n |
| Panel asesor | Chatwoot |
| Base de datos | PostgreSQL |
| Pagos | Wompi |
| Modelo IA | Claude Haiku / Groq |
| Infraestructura | Docker Compose en Hetzner CPX21 |

## Arquitectura

```
Cliente (WhatsApp)
       ↓
Meta Cloud API ←→ webhook
       ↓
n8n (automatización)
       ↓
FlowiseAI (IA + catálogo RAG)
       ↓
¿Compra?  → Wompi (link de pago)
¿Asesor?  → Chatwoot (humano)
       ↓
PostgreSQL (inventario + pedidos)
```

## Instalación

```bash
git clone https://github.com/Ralph192/whatsapp-bot-ecommerce.git
cd whatsapp-bot-ecommerce
cp .env.example .env
# Edita .env con tus credenciales
docker compose up -d
```

Ver `docs/GUIA-COMPLETA.md` para instrucciones detalladas.

## Estructura

```
├── docker-compose.yml      # Todos los servicios
├── .env.example            # Variables de entorno (template)
├── scripts/
│   └── setup-servidor.sh   # Configuración inicial del VPS
├── nginx/
│   └── subdominios.md      # Guía de subdominios
└── docs/
    └── GUIA-COMPLETA.md    # Paso a paso completo
```

## Costos

~$10/mes para empezar (servidor + dominio + backups).

---

Proyecto de portafolio — Integration Engineer / Backend Jr.

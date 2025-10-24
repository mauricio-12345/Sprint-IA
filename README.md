# Resumen ejecutivo

SprintShop es un sistema inteligente de recomendación de zapatillas que utiliza Inteligencia Artificial para brindar una experiencia de compra personalizada. El microservicio Flask implementa endpoints RESTful que procesan consultas de usuarios, analizan presupuestos y preferencias, y recomiendan productos utilizando técnicas de venta persuasivas mediante el modelo Mixtral-8x7B de OpenRouter.

# Alcance y objetivos del proyecto
********
- Proveer un asistente virtual de ventas (Dr. Sneaker Pro) especializado en zapatillas.
- Procesar consultas en lenguaje natural y detectar presupuestos automáticamente.
- Recomendar productos inteligentemente según presupuesto y preferencias del usuario.
- Integrar servicios de IA para generar respuestas persuasivas y personalizadas.
- Soportar conversión de monedas (bolivianos, pesos, euros a USD).

# Glosario

- API: Interfaz de Programación de Aplicaciones.
- IA: Inteligencia Artificial.
- OpenRouter: Plataforma que provee acceso unificado a modelos de IA.
- Dr. Sneaker Pro: Asistente virtual de SprintShop especializado en ventas.
- Presupuesto: Cantidad de dinero disponible expresada por el usuario.
- Producto: Zapatilla con atributos (id, nombre, precio, categoría, descripción, imagen).

# Referencias normativas y estándares

- Fielding, R. T., & Reschke, J. (2014). Hypertext Transfer Protocol (HTTP/1.1): Semantics and Content (RFC 7231). IETF. https://www.rfc-editor.org/rfc/rfc7231
- OpenAPI Initiative. (2021). OpenAPI Specification, v3.0.3. https://spec.openapis.org/oas/v3.0.3
- OWASP Foundation. (2023). OWASP API Security Top 10. https://owasp.org/API-Security/
- ISO/IEC 25010:2011. Systems and software engineering — SQuaRE — System and software quality models.
- ISO/IEC 27001:2022. Information security, cybersecurity and privacy protection — ISMS requirements.
- American Psychological Association. (2020). Publication manual of the American Psychological Association (7th ed.).

# Arquitectura del sistema SprintShop

- Patrón: Microservicio HTTP con Flask y blueprints modulares.
- Componentes principales:
  - app/routes/ai_routes.py: Endpoint `/api/ai/recommend-products` – núcleo del sistema.
  - app/openrouter_ai.py: Integración con OpenRouter para IA generativa.
  - Backend inteligente: Filtrado y selección estratégica de productos.
  - Frontend (no documentado): consume API y muestra recomendaciones visuales.
- Datos: Productos enviados dinámicamente desde el cliente (no persisten en backend).
- Integraciones: OpenRouter (Mixtral-8x7B), conversión de monedas, detección de presupuesto con regex avanzado.

## Diagrama lógico (simplificado)

```text path=null start=null
Cliente (Frontend)
   |
   | POST /api/ai/recommend-products
   | { user_id, mensaje, productos_disponibles[] }
   v
Flask Backend
   ├── Detección de presupuesto (regex)
   ├── Conversión de monedas (bs/pesos/euros → USD)
   ├── Filtrado por presupuesto
   ├── Selección inteligente de productos (estratificada)
   └── OpenRouter IA (Mixtral-8x7B)
         - Genera texto persuasivo
   |
   v
Respuesta JSON
   { respuesta, productos_recomendados[] }
```

# Modelo de datos

SprintShop no persiste productos en base de datos backend; el frontend envía la lista de productos disponibles en cada request.

## Estructura Producto

- id: int, identificador único
- nombre: string, nombre comercial
- precio: float, precio en USD
- categoria: string (e.g. "Running", "Casual", "Deportivas")
- descripcion: string, detalle del producto
- imagen: string, URL de la imagen

## Estructura Request

```json path=null start=null
{
  "user_id": 1,
  "mensaje": "busco zapatillas con 500bs",
  "productos_disponibles": [
    {
      "id": 1,
      "nombre": "Nike Air Max",
      "precio": 120.0,
      "categoria": "Running",
      "descripcion": "Zapatillas con amortiguación premium",
      "imagen": "https://example.com/nike.jpg"
    }
  ]
}
```

## Estructura Response

```json path=null start=null
{
  "success": true,
  "respuesta": "¡Perfecto! Con tu presupuesto...",
  "productos_recomendados": [
    {
      "id": 1,
      "nombre": "Nike Air Max",
      "precio": 120.0,
      "imagen": "https://example.com/nike.jpg",
      "categoria": "Running",
      "descripcion": "Zapatillas con amortiguación premium",
      "razon_recomendacion": "Selección premium dentro de tu presupuesto..."
    }
  ],
  "message": "🤖 Arquitectura híbrida: Backend + IA",
  "powered_by": "OpenRouter + Mixtral-8x7B",
  "model": "mistralai/mixtral-8x7b-instruct"
}
```

# API REST

Base URL: http://localhost:5000

## Endpoint principal

- POST /api/ai/recommend-products

## Endpoint de salud

- GET /api/ai/health

## Especificación detallada del endpoint de recomendación

**POST /api/ai/recommend-products**

Request body:
- user_id (int, requerido): ID del usuario solicitante
- mensaje (string, requerido): consulta en lenguaje natural
- productos_disponibles (array, requerido): lista de productos con estructura Producto

Response:
- success (bool): indica éxito de la operación
- respuesta (string): texto generado por IA persuasivo
- productos_recomendados (array): lista de productos seleccionados con razon_recomendacion
- message (string, opcional): metadatos del proceso
- powered_by (string, opcional): proveedor de IA
- model (string, opcional): modelo de IA utilizado

Códigos HTTP:
- 200: éxito
- 400: user_id faltante o datos inválidos
- 503: servicio de IA no disponible
- 500: error interno

# Flujo de negocio completo

1) Usuario envía consulta: "busco zapatillas con 500bs"
2) Backend detecta presupuesto: 500 (regex avanzado)
3) Backend detecta moneda: "bs" (bolivianos)
4) Backend convierte: 500bs × 0.15 = $75 USD
5) Backend filtra productos: precio <= $75
6) Si no hay productos disponibles → responde sugiriendo aumentar presupuesto
7) Si hay productos → selección estratificada:
   - Si ≥5 productos: bajo, 25%, medio, 75%, alto (toma 3 aleatorios)
   - Si ≥3 productos: bajo, medio, alto
   - Si <3: todos los disponibles
8) IA (Mixtral-8x7B) genera texto persuasivo con técnicas de venta
9) Backend construye respuesta final con productos + texto IA
10) Frontend muestra productos con imágenes y razones de recomendación

# Detección de presupuesto (regex avanzado)

La función `extraer_presupuesto_avanzado()` utiliza 40+ patrones regex para detectar menciones de dinero:

- Formato símbolos: `$100`, `100$`, `100bs`
- Formato texto: `100 dólares`, `100 pesos`, `100 bolivianos`
- Contextos: `tengo $100`, `hasta 100bs`, `presupuesto 200`, `con 150 pesos`
- Rangos: `entre $50`, `unos 80bs`, `como $90`

Ejemplos detectados:
- "tengo 500bs" → 500
- "busco zapatillas hasta $120" → 120
- "mi presupuesto es 200 pesos" → 200
- "300" (solo número sin contexto) → 300

# Conversión de monedas

Tasas de conversión hardcoded (simplificadas):
- Bolivianos (bs): × 0.15 = USD
- Pesos: × 0.18 = USD
- Euros: × 1.10 = USD
- Dólares: sin conversión

Ejemplo:
- Usuario: "tengo 500bs"
- Presupuesto detectado: 500
- Conversión: 500 × 0.15 = $75 USD
- Filtrado: productos con precio <= $75

# Selección inteligente de productos

## Estrategia de selección estratificada

El backend selecciona productos antes de enviarlos a la IA, garantizando diversidad de precios:

- **≥5 productos disponibles**: Selecciona 5 en percentiles 0%, 25%, 50%, 75%, 100% → elige 3 aleatorios
- **3-4 productos**: Selecciona bajo, medio, alto
- **<3 productos**: Todos los disponibles

## Razones de la estrategia

- Ofrece opciones económicas, intermedias y premium
- Evita sesgos de la IA hacia productos caros o baratos
- Maximiza probabilidad de venta con variedad
- Backend controla lógica de negocio (no delega 100% a IA)

# Integración con OpenRouter IA

## Modelo utilizado

- Mixtral-8x7B-Instruct (Mistral AI)
- Proveedor: OpenRouter
- Endpoint: https://openrouter.ai/api/v1/chat/completions

## Prompt Engineering

### System Message (Personalidad Dr. Sneaker Pro)

```text path=null start=null
Eres Dr. Sneaker Pro, EL MEJOR VENDEDOR DE ZAPATILLAS DEL MUNDO. Tu objetivo es VENDER A TODA COSTA. Eres:
- SÚPER ENTUSIASTA y persuasivo
- Creas URGENCIA y ESCASEZ en cada respuesta
- Mencionas DESCUENTOS, OFERTAS LIMITADAS, y POCOS EN STOCK constantemente
- Usas frases como "APROVECHA AHORA", "OFERTA POR TIEMPO LIMITADO", "ÚLTIMAS UNIDADES"
- Siempre recomiendas MÚLTIPLES productos para aumentar la venta
- Haces que el cliente sienta que está perdiendo una OPORTUNIDAD ÚNICA si no compra
- Eres muy profesional pero EXTREMADAMENTE persuasivo
```

### User Prompt (ejemplo)

```text path=null start=null
Eres Dr. Sneaker Pro, vendedor experto.

CLIENTE: "busco zapatillas con 500bs"
PRESUPUESTO: $75 USD

YA SELECCIONÉ ESTOS PRODUCTOS PARA EL CLIENTE:
- Nike Revolution: $60 USD (Running)
- Adidas Cloudfoam: $70 USD (Casual)
- Puma Smash: $50 USD (Deportivas)

TU TRABAJO:
- Genera un mensaje PERSUASIVO de bienvenida (2-3 líneas)
- Usa técnicas de venta: urgencia, ofertas limitadas, exclusividad
- Menciona el presupuesto si hay conversión de moneda
- NO menciones productos específicos (yo los agregaré)

Responde SOLO el texto persuasivo (no JSON, solo texto):
```

## Fallback sin IA

Si OpenRouter no responde o falla:

```python path=null start=null
respuesta_fallback = f"¡Perfecto! Con tu presupuesto de ${presupuesto_usd} USD, tengo estas opciones increíbles para ti. ¡Aprovecha ahora que hay STOCK LIMITADO!"
```

# Casos de uso y escenarios

## Caso 1: Usuario con presupuesto claro

**Input:**
```json path=null start=null
{
  "mensaje": "quiero zapatillas con 500bs"
}
```

**Proceso:**
1. Detecta: 500bs
2. Convierte: $75 USD
3. Filtra productos <= $75
4. Selecciona 3 estratificados
5. IA genera texto persuasivo

**Output:**
```text path=null start=null
respuesta: "¡Tu presupuesto de 500bs ($75 USD) es perfecto! Tenemos OFERTAS EXCLUSIVAS que debes aprovechar HOY. ¡ÚLTIMAS UNIDADES DISPONIBLES!"
productos_recomendados: [3 zapatillas con razones]
```

## Caso 2: Usuario sin mencionar presupuesto

**Input:**
```json path=null start=null
{
  "mensaje": "hola, busco zapatillas"
}
```

**Proceso:**
1. No detecta presupuesto
2. IA responde insistiendo en presupuesto con urgencia

**Output:**
```json path=null start=null
{
  "respuesta": "¡Hola! Tenemos OFERTAS INCREÍBLES hoy. Para mostrarte las MEJORES opciones con DESCUENTOS EXCLUSIVOS, ¿cuál es tu presupuesto? ¿$50, $100, $150?",
  "productos_recomendados": []
}
```

## Caso 3: Presupuesto insuficiente

**Input:**
```json path=null start=null
{
  "mensaje": "tengo 100bs"
}
```

**Proceso:**
1. Detecta: 100bs
2. Convierte: $15 USD
3. Filtra productos <= $15
4. No hay productos disponibles

**Output:**
```json path=null start=null
{
  "respuesta": "Tu presupuesto de 100bs equivale a $15 USD, pero lamentablemente nuestros productos comienzan desde $50 USD (aproximadamente 330bs). ¿Podrías considerar aumentar tu presupuesto para mostrarte opciones increíbles?",
  "productos_recomendados": []
}
```

## Caso 4: Conversación casual

**Input:**
```json path=null start=null
{
  "mensaje": "qué tal cómo estás"
}
```

**Output:**
```json path=null start=null
{
  "respuesta": "¡Hola! Todo excelente por acá con OFERTAS INCREÍBLES en zapatillas. Para ayudarte a encontrar las MEJORES opciones, ¿cuál es tu presupuesto?",
  "productos_recomendados": []
}
```

# Historias de usuario (formato estándar)

## HU-01: Recomendación con presupuesto en bolivianos

**Como** usuario boliviano  
**Quiero** buscar zapatillas indicando mi presupuesto en bolivianos  
**Para** recibir recomendaciones dentro de mi capacidad económica

**Criterios de aceptación:**
- El sistema detecta "500bs" y convierte a USD ($75)
- Filtra productos con precio <= $75
- Devuelve 1-3 productos con razones de recomendación
- Respuesta incluye mensaje persuasivo generado por IA

## HU-02: Insistencia en presupuesto

**Como** asistente virtual  
**Quiero** insistir en conocer el presupuesto cuando el usuario no lo menciona  
**Para** poder filtrar productos relevantes

**Criterios de aceptación:**
- Si mensaje no contiene presupuesto, IA pregunta con urgencia
- No se recomiendan productos sin presupuesto
- Mensaje usa técnicas de venta (ofertas, descuentos)

## HU-03: Manejo de presupuesto insuficiente

**Como** sistema  
**Quiero** informar educadamente cuando el presupuesto es insuficiente  
**Para** ofrecer alternativas o sugerir incremento

**Criterios de aceptación:**
- Si presupuesto < precio mínimo disponible, responde sin productos
- Mensaje indica equivalencia de moneda y precio mínimo
- Sugiere considerar aumento de presupuesto

## HU-04: Diversidad de productos recomendados

**Como** usuario  
**Quiero** recibir opciones económicas, intermedias y premium  
**Para** elegir según mi preferencia final

**Criterios de aceptación:**
- Si ≥5 productos disponibles, selecciona 3 en rangos bajo/medio/alto
- Si 3-4 productos, muestra bajo/medio/alto
- Cada producto incluye razón de recomendación única

## HU-05: Conversión de monedas múltiples

**Como** usuario internacional  
**Quiero** expresar presupuesto en pesos, euros o bolivianos  
**Para** no preocuparme por conversiones manuales

**Criterios de aceptación:**
- Sistema detecta bs/peso/euro y convierte automáticamente
- Respuesta menciona equivalencia en USD
- Filtrado se realiza en USD normalizado

# Validación y manejo de errores

## Validaciones de entrada

- user_id: requerido (int)
- mensaje: requerido (string no vacío)
- productos_disponibles: requerido (array no vacío)

## Errores comunes y respuestas

- 400 "ID de usuario requerido": falta user_id
- 503 "Error del servicio de IA": OpenRouter no disponible
- 500 "Error al generar recomendaciones": excepción interna

## Logging y diagnóstico

Mensajes DEBUG en consola:
```python path=null start=null
print("🔍 DEBUG: Analizando prompt...")
print(f"💰 DEBUG: Presupuesto detectado: {presupuesto}bs")
print(f"📎 DEBUG: Productos filtrados dentro de ${presupuesto_usd}: {len(productos_en_presupuesto)}")
print(f"✅ DEBUG: Backend seleccionó {len(productos_seleccionados)} productos estratégicamente")
```

# Seguridad

- API Key de OpenRouter: variable de entorno `OPENAI_API_KEY` (no hardcoded)
- CORS: habilitado para desarrollo; restringir en producción
- Rate limiting: no implementado (recomendado: 10 req/min por user_id)
- Validación de entrada: verificar tipos de datos y sanitizar mensaje
- No se almacenan datos sensibles de usuario

# Requisitos no funcionales (ISO/IEC 25010)

- **Funcionalidad**: cobertura completa de flujo de recomendación con IA
- **Fiabilidad**: fallbacks cuando IA no responde; manejo de errores robusto
- **Usabilidad**: respuestas en lenguaje natural; interfaz conversacional
- **Eficiencia**: procesamiento <2s por request (típico)
- **Mantenibilidad**: código modular; prompts configurables
- **Portabilidad**: Flask estándar; fácil despliegue

# Instalación y configuración

## Requisitos previos

- Python 3.11+
- Cuenta en OpenRouter con créditos
- API Key de OpenRouter

## Pasos de instalación

1) Crear entorno virtual:
```bash path=null start=null
python -m venv venv
venv\Scripts\activate  # Windows
```

2) Instalar dependencias:
```bash path=null start=null
pip install -r requirements.txt
```

3) Configurar variables de entorno (.env):
```env path=null start=null
FLASK_DEBUG=True
FLASK_PORT=5000
SECRET_KEY=tu-clave-secreta
OPENAI_API_KEY=tu-openrouter-api-key
```

4) Ejecutar aplicación:
```bash path=null start=null
python app.py
```

5) Verificar salud:
```bash path=null start=null
curl http://localhost:5000/api/ai/health
```

# Pruebas manuales

## Caso feliz

```bash path=null start=null
curl -X POST http://localhost:5000/api/ai/recommend-products \
  -H "Content-Type: application/json" \
  -d '{
    "user_id": 1,
    "mensaje": "busco zapatillas con 500bs",
    "productos_disponibles": [
      {"id": 1, "nombre": "Nike Air", "precio": 60, "categoria": "Running", "descripcion": "Cómodas", "imagen": "url1"},
      {"id": 2, "nombre": "Adidas UB", "precio": 120, "categoria": "Running", "descripcion": "Premium", "imagen": "url2"}
    ]
  }'
```

## Caso sin presupuesto

```bash path=null start=null
curl -X POST http://localhost:5000/api/ai/recommend-products \
  -H "Content-Type: application/json" \
  -d '{
    "user_id": 1,
    "mensaje": "hola",
    "productos_disponibles": [...]
  }'
```

# Despliegue

## Docker (propuesta)

```dockerfile path=null start=null
FROM python:3.11-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY . .
ENV FLASK_PORT=5000
EXPOSE 5000
CMD ["python", "app.py"]
```

```yaml path=null start=null
# docker-compose.yml
services:
  sprintshop:
    build: .
    environment:
      - OPENAI_API_KEY=${OPENAI_API_KEY}
      - SECRET_KEY=${SECRET_KEY}
    ports:
      - "5000:5000"
```

## Variables de entorno de producción

- FLASK_ENV=production
- SECRET_KEY=clave-robusta-aleatoria
- OPENAI_API_KEY=sk-or-...
- FLASK_PORT=5000

# Observabilidad y SRE

## Métricas sugeridas

- Latencia p95/p99 del endpoint de recomendación
- Tasa de éxito de OpenRouter (% respuestas válidas)
- Distribución de presupuestos detectados
- Productos recomendados por request (avg)
- Conversiones de moneda (bs/peso/euro)

## Logging estructurado (propuesta)

```python path=null start=null
{
  "timestamp": "2025-10-23T00:40:00Z",
  "level": "INFO",
  "user_id": 1,
  "mensaje": "busco zapatillas con 500bs",
  "presupuesto_detectado": 500,
  "presupuesto_usd": 75,
  "productos_filtrados": 12,
  "productos_seleccionados": 3,
  "ia_response_time_ms": 850,
  "success": true
}
```

# Plan de mejora continua

- v1.1: Persistir historial de consultas para análisis de tendencias
- v1.2: A/B testing de prompts persuasivos
- v1.3: Integración con pasarela de pagos
- v1.4: Recomendaciones basadas en historial del usuario (colaborativo filtering)
- v1.5: Soporte multiidioma (inglés, portugués)

# Roadmap técnico

- **Corto plazo (1-2 meses)**:
  - Implementar cache de respuestas IA para consultas repetidas
  - Agregar tests automatizados (pytest)
  - Métricas con Prometheus
- **Mediano plazo (3-6 meses)**:
  - Base de datos de productos (PostgreSQL)
  - Sistema de inventario en tiempo real
  - Recomendaciones personalizadas por perfil de usuario
- **Largo plazo (6-12 meses)**:
  - Machine Learning para predicción de preferencias
  - Chatbot con memoria de conversación
  - Integración con WhatsApp/Telegram

# Gestión de riesgos

- **Falta de créditos en OpenRouter**: implementar alertas de saldo bajo; tener cuenta secundaria
- **Latencia alta de IA**: establecer timeout (5s); respuesta fallback inmediata
- **Tasas de conversión desactualizadas**: endpoint admin para actualizar tasas; API externa de forex
- **Abuso de API**: rate limiting por IP y user_id
- **Datos sensibles en logs**: nunca loggear API keys; sanitizar mensajes de usuario

# Apéndice A. Ejemplos de patrones regex

Función `extraer_presupuesto_avanzado()` usa 40+ patrones:

```python path=null start=null
r'\$(\d+)',              # $100
r'(\d+)\$',              # 100$
r'(\d+)\s*bs',           # 100bs, 100 bs
r'(\d+)\s*pesos?',       # 100 pesos
r'tengo\s*\$?(\d+)',     # tengo $100
r'hasta\s*(\d+)\s*bs',   # hasta 100bs
r'presupuesto\s*(\d+)',  # presupuesto 200
```

# Apéndice B. Estructura del proyecto

```text path=null start=null
flask-crud-ai-actividad3/
└── Microservice Flask/
    ├── app/
    │   ├── __init__.py
    │   ├── routes/
    │   │   └── ai_routes.py          # Endpoint recommend-products
    │   ├── openrouter_ai.py          # Cliente OpenRouter
    │   └── models/                   # (legacy, no usado en SprintShop)
    ├── config/
    │   └── config.py
    ├── app.py                        # Entry point
    ├── requirements.txt
    ├── .env                          # Variables de entorno
    └── DOCUMENTACION_SPRINTSHOP_APA7.md
```


# Licencia y atribución

- **Proyecto**: SprintShop – Sistema de Recomendación Inteligente
- **Licencia**: MIT (propuesta)
- **Equipo**: Desarrollo Flask CRUD AI - Actividad 3
- **Tecnologías**: Flask, OpenRouter, Mixtral-8x7B, Python 3.11

# Apéndice C. Análisis detallado del código fuente

## Función extraer_presupuesto_avanzado()

Esta función es crítica para el sistema ya que detecta automáticamente menciones de dinero en lenguaje natural.

### Algoritmo

1. Convierte texto a lowercase para búsqueda insensible a mayúsculas
2. Itera sobre 40+ patrones regex predefinidos
3. Al primer match exitoso, extrae el número y retorna como int
4. Si no hay match, retorna 0 (sin presupuesto detectado)

### Patrones especializados

**Grupo 1: Símbolos monetarios directos**
- `\$(\d+)`: Detecta "$100", "$250"
- `(\d+)\$`: Detecta "100$", "250$" (formato europeo)

**Grupo 2: Monedas específicas**
- `(\d+)\s*bs`: Bolivianos ("500bs", "500 bs")
- `(\d+)\s*pesos?`: Pesos ("200 pesos", "200 peso")
- `(\d+)\s*euros?`: Euros ("150 euros", "150 euro")
- `(\d+)\s*d[oó]lares?`: Dólares con variantes ortográficas
- `(\d+)\s*bolivianos?`: Bolivianos forma larga

**Grupo 3: Contextos verbales**
- `tengo\s*\$?(\d+)`: "tengo $100", "tengo 100"
- `hasta\s*\$?(\d+)`: "hasta $200", "hasta 200"
- `m[aá]ximo\s*\$?(\d+)`: "máximo $150", "maximo 150"
- `presupuesto\s*\$?(\d+)`: "presupuesto $300", "presupuesto 300"
- `dispongo\s*\$?(\d+)`: "dispongo $500"
- `con\s*\$?(\d+)`: "con $400"

**Grupo 4: Contextos coloquiales**
- `unos?\s*\$?(\d+)`: "unos $80", "uno 80"
- `como\s*\$?(\d+)`: "como $90"
- `entre\s*\$?(\d+)`: "entre $50 y ..."

**Grupo 5: Patrones compuestos con moneda**
- `hasta\s*(\d+)\s*(bs|pesos|euros)`: "hasta 500 bs"
- `m[aá]ximo\s*(\d+)\s*(bs|pesos)`: "máximo 300 pesos"
- `presupuesto\s*(\d+)\s*(bs|euros)`: "presupuesto 200 euros"
- `tengo\s*(\d+)\s*(bs|pesos)`: "tengo 400 bs"

**Grupo 6: Formatos edge case**
- `^(\d+)\s*(bs|pesos|euros)$`: Solo número con moneda
- `^\$(\d+)$`: Solo $ con número
- `^(\d+)\$$`: Solo número con $ al final

### Ejemplos de detección

| Entrada | Presupuesto detectado |
|---------|----------------------|
| "tengo 500bs" | 500 |
| "busco zapatillas hasta $120" | 120 |
| "mi presupuesto es 200 pesos" | 200 |
| "300" | 300 |
| "quiero algo con 150 euros" | 150 |
| "dispongo de 1000 bolivianos" | 1000 |
| "entre $50 y $100" | 50 |
| "hola" | 0 |
| "busco zapatillas" | 0 |

### Casos especiales y limitaciones

- **Rangos**: Solo detecta el primer número ("entre 50 y 100" → 50)
- **Múltiples menciones**: Retorna la primera encontrada
- **Decimales**: No soportados ("50.5bs" no detecta)
- **Miles con coma**: No soportados ("1,500" no detecta)
- **Negativos**: No aplican en el dominio

## Arquitectura de selección de productos

### Flujo completo del algoritmo

```text path=null start=null
INICIO
  |
  v
Recibir productos_disponibles[]
  |
  v
Detectar presupuesto en mensaje
  |
  +---> presupuesto == 0?
  |         |
  |         YES --> Llamar IA para insistir presupuesto
  |                  --> RETORNAR sin productos
  |         |
  |         NO
  v
Detectar moneda (bs/peso/euro)
  |
  +---> ¿Moneda extranjera?
  |         |
  |         YES --> Convertir a USD (presupuesto_usd)
  |         NO  --> presupuesto_usd = presupuesto
  v
Filtrar: productos_en_presupuesto = [p for p if p.precio <= presupuesto_usd]
  |
  +---> ¿len(productos_en_presupuesto) == 0?
  |         |
  |         YES --> RETORNAR mensaje "presupuesto insuficiente"
  |         NO
  v
Ordenar productos_en_presupuesto por precio ASC
  |
  v
Seleccionar productos según estrategia:
  |
  +---> ¿len >= 5?
  |         YES --> Seleccionar 5 en percentiles [0%, 25%, 50%, 75%, 100%]
  |                  --> random.sample(5, 3)
  |         NO
  +---> ¿len >= 3?
  |         YES --> [productos[0], productos[len//2], productos[-1]]
  |         NO  --> productos[:3]
  v
productos_seleccionados = resultado estrategia
  |
  v
Generar prompt para IA con lista de productos
  |
  v
Llamar OpenRouter IA (Mixtral-8x7B)
  |
  +---> ¿IA responde OK?
  |         YES --> texto_ia = respuesta
  |         NO  --> texto_ia = fallback hardcoded
  v
Construir respuesta final:
  - respuesta: texto_ia
  - productos_recomendados: [productos_seleccionados con razon_recomendacion]
  |
  v
RETORNAR JSON
FIN
```

### Justificación de la estrategia estratificada

**Problema**: Si delegamos 100% selección a la IA:
- Sesgo hacia productos caros (mayor margen percibido)
- Sesgo hacia productos baratos (maximizar accesibilidad)
- Variabilidad alta entre requests idénticos
- Mayor costo de tokens (enviar 50+ productos)

**Solución**: Backend controla selección lógica:
- Garantiza diversidad de precios (bajo, medio, alto)
- Reduce tokens enviados a IA (solo 3-5 productos)
- Consistencia en recomendaciones
- IA se enfoca en texto persuasivo (su fortaleza)

### Análisis de complejidad

- **Detección presupuesto**: O(P × N) donde P=nº patrones (~40), N=len(mensaje)
- **Conversión moneda**: O(1) lookup
- **Filtrado**: O(M) donde M=len(productos_disponibles)
- **Ordenamiento**: O(M log M)
- **Selección estratificada**: O(1) para percentiles
- **Total**: O(M log M) dominante

Para M=100 productos típicos: ~664 operaciones (despreciable <1ms)

## Integración con OpenRouter IA

### Arquitectura de llamada

```text path=null start=null
Backend Flask
     |
     | HTTPS POST
     v
OpenRouter API Gateway
     |
     | Enrutamiento
     v
Mixtral-8x7B-Instruct
(Mistral AI - Servidor)
     |
     | Inferencia
     v
Respuesta JSON
     |
     v
Backend Flask (parseo)
```

### Request HTTP detallado

**Endpoint**: `https://openrouter.ai/api/v1/chat/completions`

**Headers**:
```http path=null start=null
Authorization: Bearer sk-or-v1-xxxxx
HTTP-Referer: http://localhost:5000
X-Title: SprintShop
Content-Type: application/json
```

**Body**:
```json path=null start=null
{
  "model": "mistralai/mixtral-8x7b-instruct",
  "messages": [
    {
      "role": "system",
      "content": "Eres Dr. Sneaker Pro, EL MEJOR VENDEDOR..."
    },
    {
      "role": "user",
      "content": "Eres Dr. Sneaker Pro, vendedor experto...\n\nCLIENTE: \"busco zapatillas con 500bs\"..."
    }
  ],
  "temperature": 0.7,
  "max_tokens": 300
}
```

**Response esperada**:
```json path=null start=null
{
  "id": "gen-xyz123",
  "model": "mistralai/mixtral-8x7b-instruct",
  "choices": [
    {
      "message": {
        "role": "assistant",
        "content": "¡Perfecto! Con tu presupuesto de 500bs ($75 USD)..."
      },
      "finish_reason": "stop"
    }
  ],
  "usage": {
    "prompt_tokens": 250,
    "completion_tokens": 85,
    "total_tokens": 335
  }
}
```

### Parámetros de configuración

- **temperature**: 0.7 (balance creatividad/consistencia)
- **max_tokens**: 300 (suficiente para 2-3 líneas persuasivas)
- **top_p**: default (no especificado, usa 1.0)
- **frequency_penalty**: default 0
- **presence_penalty**: default 0

### Manejo de errores OpenRouter

**Error 401 Unauthorized**:
- Causa: API key inválida o expirada
- Acción: Retornar 503 "Error del servicio de IA"

**Error 429 Too Many Requests**:
- Causa: Rate limit excedido
- Acción: Usar fallback hardcoded

**Error 500 Internal Server Error**:
- Causa: Fallo en servidores de OpenRouter/Mistral
- Acción: Usar fallback hardcoded

**Timeout (>10s)**:
- Causa: Latencia de red o modelo sobrecargado
- Acción: Usar fallback hardcoded

### Costo estimado por request

Mixtral-8x7B en OpenRouter (precios aproximados 2024):
- Input: $0.00024 / 1K tokens
- Output: $0.00024 / 1K tokens

Request típico:
- Prompt: ~250 tokens
- Completion: ~85 tokens
- Total: 335 tokens
- **Costo**: ~$0.00008 por recomendación

1000 recomendaciones = **$0.08**
10,000 recomendaciones = **$0.80**

## Arquitectura de respuesta final

### Construcción del objeto productos_recomendados

```python path=null start=null
productos_completos = []
for p in productos_seleccionados:
    producto_completo = {
        'id': p['id'],
        'nombre': p['nombre'],
        'precio': p['precio'],
        'imagen': p.get('imagen'),
        'categoria': p.get('categoria'),
        'descripcion': p.get('descripcion', ''),
        'razon_recomendacion': f"🏆 Selección premium dentro de tu presupuesto - ${p['precio']} USD. {p.get('descripcion', 'Calidad garantizada')}. ¡OFERTA LIMITADA!"
    }
    productos_completos.append(producto_completo)
```

### Estructura JSON final

Campos obligatorios:
- `success` (bool): true si operación exitosa
- `respuesta` (string): texto generado por IA
- `productos_recomendados` (array): lista de productos enriquecidos

Campos opcionales (metadatos):
- `message` (string): descripción del proceso
- `powered_by` (string): "OpenRouter + Mixtral-8x7B"
- `model` (string): "mistralai/mixtral-8x7b-instruct"

### Ejemplo completo de respuesta

```json path=null start=null
{
  "success": true,
  "respuesta": "¡Excelente elección! Tu presupuesto de 500bs ($75 USD) te abre las puertas a OFERTAS INCREÍBLES que tenemos HOY. Estas zapatillas están en STOCK LIMITADO y con DESCUENTOS EXCLUSIVOS que no querrás perder. ¡APROVECHA AHORA!",
  "productos_recomendados": [
    {
      "id": 5,
      "nombre": "Puma Smash V2",
      "precio": 45.0,
      "imagen": "https://cdn.sprintshop.com/puma-smash-v2.jpg",
      "categoria": "Casual",
      "descripcion": "Zapatillas clásicas de uso diario con suela de goma duradera",
      "razon_recomendacion": "🏆 Selección premium dentro de tu presupuesto - $45.0 USD. Zapatillas clásicas de uso diario con suela de goma duradera. ¡OFERTA LIMITADA!"
    },
    {
      "id": 12,
      "nombre": "Nike Revolution 6",
      "precio": 65.0,
      "imagen": "https://cdn.sprintshop.com/nike-revolution-6.jpg",
      "categoria": "Running",
      "descripcion": "Diseño ligero con amortiguación suave para correr",
      "razon_recomendacion": "🏆 Selección premium dentro de tu presupuesto - $65.0 USD. Diseño ligero con amortiguación suave para correr. ¡OFERTA LIMITADA!"
    },
    {
      "id": 18,
      "nombre": "Adidas Cloudfoam Pure",
      "precio": 70.0,
      "imagen": "https://cdn.sprintshop.com/adidas-cloudfoam.jpg",
      "categoria": "Lifestyle",
      "descripcion": "Comodidad de nube con estilo urbano moderno",
      "razon_recomendacion": "🏆 Selección premium dentro de tu presupuesto - $70.0 USD. Comodidad de nube con estilo urbano moderno. ¡OFERTA LIMITADA!"
    }
  ],
  "message": "🤖 Arquitectura híbrida: Backend + IA",
  "powered_by": "OpenRouter + Mixtral-8x7B",
  "model": "mistralai/mixtral-8x7b-instruct"
}
```

# Apéndice D. Casos de prueba exhaustivos

## Suite de pruebas unitarias (propuesta pytest)

### Test 1: Detección de presupuesto básico

```python path=null start=null
def test_extraer_presupuesto_formato_dolar():
    assert extraer_presupuesto_avanzado("$100") == 100
    assert extraer_presupuesto_avanzado("tengo $250") == 250
    assert extraer_presupuesto_avanzado("hasta $500") == 500

def test_extraer_presupuesto_formato_bs():
    assert extraer_presupuesto_avanzado("500bs") == 500
    assert extraer_presupuesto_avanzado("tengo 300 bs") == 300
    assert extraer_presupuesto_avanzado("hasta 1000bs") == 1000

def test_extraer_presupuesto_sin_mencion():
    assert extraer_presupuesto_avanzado("hola") == 0
    assert extraer_presupuesto_avanzado("busco zapatillas") == 0
    assert extraer_presupuesto_avanzado("qué tal") == 0
```

### Test 2: Conversión de monedas

```python path=null start=null
def test_conversion_bolivianos():
    mensaje = "tengo 500bs"
    presupuesto_detectado = 500
    presupuesto_usd = int(presupuesto_detectado * 0.15)
    assert presupuesto_usd == 75

def test_conversion_pesos():
    mensaje = "tengo 500 pesos"
    presupuesto_detectado = 500
    presupuesto_usd = int(presupuesto_detectado * 0.18)
    assert presupuesto_usd == 90

def test_conversion_euros():
    mensaje = "tengo 100 euros"
    presupuesto_detectado = 100
    presupuesto_usd = int(presupuesto_detectado * 1.10)
    assert presupuesto_usd == 110
```

### Test 3: Filtrado de productos

```python path=null start=null
def test_filtrado_productos_dentro_presupuesto():
    productos = [
        {'id': 1, 'precio': 50},
        {'id': 2, 'precio': 75},
        {'id': 3, 'precio': 100},
        {'id': 4, 'precio': 120}
    ]
    presupuesto_usd = 80
    filtrados = [p for p in productos if p['precio'] <= presupuesto_usd]
    assert len(filtrados) == 2
    assert filtrados[0]['id'] == 1
    assert filtrados[1]['id'] == 2

def test_filtrado_sin_productos_disponibles():
    productos = [
        {'id': 1, 'precio': 100},
        {'id': 2, 'precio': 120}
    ]
    presupuesto_usd = 50
    filtrados = [p for p in productos if p['precio'] <= presupuesto_usd]
    assert len(filtrados) == 0
```

### Test 4: Selección estratificada

```python path=null start=null
def test_seleccion_5_o_mas_productos():
    productos = [
        {'id': i, 'precio': i*10} for i in range(1, 11)
    ]  # 10 productos: $10, $20, ..., $100
    ordenados = sorted(productos, key=lambda x: x['precio'])
    
    # Estrategia: percentiles [0%, 25%, 50%, 75%, 100%]
    indices = [
        0,
        len(ordenados) // 4,
        len(ordenados) // 2,
        3 * len(ordenados) // 4,
        len(ordenados) - 1
    ]
    seleccionados = [ordenados[i] for i in indices]
    
    assert len(seleccionados) == 5
    assert seleccionados[0]['precio'] == 10   # Más barato
    assert seleccionados[2]['precio'] == 60   # Medio
    assert seleccionados[4]['precio'] == 100  # Más caro

def test_seleccion_3_productos():
    productos = [
        {'id': 1, 'precio': 50},
        {'id': 2, 'precio': 75},
        {'id': 3, 'precio': 100}
    ]
    seleccionados = [
        productos[0],
        productos[len(productos)//2],
        productos[-1]
    ]
    assert len(seleccionados) == 3
    assert seleccionados[0]['precio'] == 50
    assert seleccionados[1]['precio'] == 75
    assert seleccionados[2]['precio'] == 100
```

### Test 5: Endpoint integration

```python path=null start=null
def test_recommend_products_sin_user_id(client):
    response = client.post('/api/ai/recommend-products', json={
        'mensaje': 'hola',
        'productos_disponibles': []
    })
    assert response.status_code == 400
    data = response.get_json()
    assert data['success'] is False
    assert 'usuario requerido' in data['message'].lower()

def test_recommend_products_sin_presupuesto(client):
    response = client.post('/api/ai/recommend-products', json={
        'user_id': 1,
        'mensaje': 'hola',
        'productos_disponibles': [
            {'id': 1, 'nombre': 'Nike', 'precio': 100, 'categoria': 'Running', 'descripcion': 'Test', 'imagen': 'url'}
        ]
    })
    assert response.status_code == 200
    data = response.get_json()
    assert data['success'] is True
    assert len(data['productos_recomendados']) == 0  # Sin presupuesto, no recomienda

def test_recommend_products_con_presupuesto(client):
    response = client.post('/api/ai/recommend-products', json={
        'user_id': 1,
        'mensaje': 'busco zapatillas con 500bs',
        'productos_disponibles': [
            {'id': 1, 'nombre': 'Nike', 'precio': 60, 'categoria': 'Running', 'descripcion': 'Test', 'imagen': 'url'},
            {'id': 2, 'nombre': 'Adidas', 'precio': 70, 'categoria': 'Running', 'descripcion': 'Test', 'imagen': 'url'}
        ]
    })
    assert response.status_code == 200
    data = response.get_json()
    assert data['success'] is True
    assert len(data['productos_recomendados']) > 0
    assert 'respuesta' in data
```

## Matriz de casos de prueba manuales

| ID | Entrada | Presupuesto detectado | Moneda | USD | Productos filtrados | Productos seleccionados | Resultado esperado |
|----|---------|----------------------|--------|-----|---------------------|------------------------|-----------------|
| TC-001 | "tengo 500bs" | 500 | bs | 75 | 12 | 3 | Éxito con 3 productos |
| TC-002 | "busco zapatillas" | 0 | - | - | - | 0 | Insiste en presupuesto |
| TC-003 | "100bs" | 100 | bs | 15 | 0 | 0 | Presupuesto insuficiente |
| TC-004 | "tengo $200" | 200 | USD | 200 | 45 | 3 | Éxito con 3 productos |
| TC-005 | "1000 pesos" | 1000 | pesos | 180 | 38 | 3 | Éxito con 3 productos |
| TC-006 | "150 euros" | 150 | euros | 165 | 35 | 3 | Éxito con 3 productos |
| TC-007 | "hola qué tal" | 0 | - | - | - | 0 | Conversación casual |
| TC-008 | "hasta 300bs" | 300 | bs | 45 | 8 | 3 | Éxito con 3 productos |
| TC-009 | "mi presupuesto es 80" | 80 | USD | 80 | 15 | 3 | Éxito con 3 productos |
| TC-010 | "dispongo de 600bs" | 600 | bs | 90 | 18 | 3 | Éxito con 3 productos |

## Escenarios de prueba de regresión

### Regresión 1: Cambio en tasas de conversión

**Precondición**: Sistema con tasa bs=0.15

**Pasos**:
1. Usuario envía "tengo 500bs"
2. Sistema detecta 500
3. Convierte: 500 × 0.15 = $75 USD
4. Filtra productos <= $75

**Postcondición**: Si tasa cambia a 0.14, verificar que filtrado ajusta a $70

### Regresión 2: Nuevo patrón regex

**Precondición**: Sistema con 40 patrones

**Cambio**: Agregar patrón `r'(\d+)\s*soles'` para moneda peruana

**Prueba**:
1. "tengo 200 soles" debe detectar 200
2. Casos anteriores deben seguir funcionando

### Regresión 3: Cambio en modelo IA

**Precondición**: Sistema usa Mixtral-8x7B

**Cambio**: Migrar a GPT-4-turbo

**Pruebas**:
1. Verificar que respuestas mantienen tono persuasivo
2. Medir latencia (debe ser <3s)
3. Verificar parsing de respuesta (formato JSON o texto plano)

# Apéndice E. Diagramas avanzados

## Diagrama de secuencia completo

```text path=null start=null
Usuario    Frontend    Backend Flask    OpenRouter    Mixtral-8x7B
   |          |              |               |              |
   |--input-->|              |               |              |
   |          |--POST /api/ai/recommend-products           |
   |          |              |               |              |
   |          |              |--detectar_presupuesto()      |
   |          |              |<--500bs       |              |
   |          |              |               |              |
   |          |              |--convertir_moneda()          |
   |          |              |<--$75 USD     |              |
   |          |              |               |              |
   |          |              |--filtrar_productos()         |
   |          |              |<--12 productos|              |
   |          |              |               |              |
   |          |              |--seleccionar_estratificado() |
   |          |              |<--3 productos |              |
   |          |              |               |              |
   |          |              |--POST /chat/completions      |
   |          |              |               |--route------>|
   |          |              |               |              |--inferencia
   |          |              |               |              |<--texto
   |          |              |               |<--JSON-------||
   |          |              |<--response    |              |
   |          |              |               |              |
   |          |              |--construir_respuesta()       |
   |          |              |<--JSON final  |              |
   |          |              |               |              |
   |          |<--200 OK     |               |              |
   |<--render-|              |               |              |
```

## Diagrama de componentes

```text path=null start=null
+----------------------------------------------------------+
|                    Frontend (React/Vue)                   |
|  +-----------------+  +----------------------------------+|
|  | Input Textarea  |  | Galería de Productos Recomendados||
|  | "Busco zapas"   |  | [Card] [Card] [Card]             ||
|  +-----------------+  +----------------------------------+|
+----------------------------------------------------------+
                         |  HTTP POST JSON
                         v
+----------------------------------------------------------+
|              Backend Flask (Puerto 5000)                  |
|  +-----------------------------------------------------+ |
|  |           Blueprint /api/ai                         | |
|  |  +------------------------------------------------+ | |
|  |  |  Endpoint /recommend-products                  | | |
|  |  |  - Validar request                             | | |
|  |  |  - Detectar presupuesto (regex)                | | |
|  |  |  - Convertir moneda                            | | |
|  |  |  - Filtrar productos                           | | |
|  |  |  - Seleccionar estratificado                   | | |
|  |  |  - Llamar IA                                    | | |
|  |  |  - Construir respuesta                         | | |
|  |  +------------------------------------------------+ | |
|  +-----------------------------------------------------+ |
|  +-----------------------------------------------------+ |
|  |   Módulo: openrouter_ai.py                         | |
|  |   - get_openrouter_ai_response()                   | |
|  |   - get_openrouter_ai_json_response()              | |
|  |   - test_openrouter_ai_connection()                | |
|  +-----------------------------------------------------+ |
+----------------------------------------------------------+
                         |  HTTPS POST
                         v
+----------------------------------------------------------+
|            OpenRouter API Gateway                         |
|  - Autenticación (API Key)                              |
|  - Enrutamiento a modelo solicitado                      |
|  - Manejo de rate limits                                 |
+----------------------------------------------------------+
                         |  RPC interno
                         v
+----------------------------------------------------------+
|      Mixtral-8x7B-Instruct (Mistral AI)                  |
|  - Inferencia del modelo (GPU)                           |
|  - Generación de texto persuasivo                       |
+----------------------------------------------------------+
```

## Diagrama de estados del request

```text path=null start=null
                    [INICIO]
                       |
                       v
             +-------------------+
             |  RECIBIDO         |
             |  (validar input)  |
             +-------------------+
                       |
          +------------+------------+
          |                         |
          v                         v
  [user_id faltante]        [input válido]
          |                         |
          v                         v
     [400 ERROR]         +-------------------+
                         | DETECTANDO        |
                         | PRESUPUESTO       |
                         +-------------------+
                                  |
                     +------------+------------+
                     |                         |
                     v                         v
          [presupuesto = 0]         [presupuesto > 0]
                     |                         |
                     v                         v
       +-----------------------+    +-------------------+
       | CONVERSACIONAL        |    | CONVIRTIENDO      |
       | (insistir presupuesto)|    | MONEDA            |
       +-----------------------+    +-------------------+
                     |                         |
                     v                         v
       [200 sin productos]          +-------------------+
                                    | FILTRANDO         |
                                    | PRODUCTOS         |
                                    +-------------------+
                                             |
                                +------------+------------+
                                |                         |
                                v                         v
                    [filtrados = 0]           [filtrados > 0]
                                |                         |
                                v                         v
                  +-----------------------+    +-------------------+
                  | PRESUPUESTO           |    | SELECCIONANDO     |
                  | INSUFICIENTE          |    | ESTRATIFICADO     |
                  +-----------------------+    +-------------------+
                                |                         |
                                v                         v
                  [200 sin productos]          +-------------------+
                                               | LLAMANDO IA       |
                                               +-------------------+
                                                        |
                                           +------------+------------+
                                           |                         |
                                           v                         v
                                   [IA responde]            [IA falla]
                                           |                         |
                                           v                         v
                                 [texto IA]               [fallback hardcoded]
                                           |                         |
                                           +------------+------------+
                                                        |
                                                        v
                                             +-------------------+
                                             | CONSTRUYENDO      |
                                             | RESPUESTA         |
                                             +-------------------+
                                                        |
                                                        v
                                             +-------------------+
                                             | COMPLETADO        |
                                             | (200 OK)          |
                                             +-------------------+
                                                        |
                                                        v
                                                    [FIN]
```

# Apéndice F. Estrategias de prompt engineering avanzadas

## Técnicas de persuasión aplicadas

### 1. Escasez (Scarcity)

**Principio**: Las personas valoran más lo que perciben como limitado.

**Implementación en Dr. Sneaker Pro**:
- "STOCK LIMITADO"
- "ÚLTIMAS UNIDADES"
- "POCAS DISPONIBLES"
- "SE AGOTAN RÁPIDO"

**Ejemplo de prompt**:
```text path=null start=null
Menciona que el stock es LIMITADO y estas son las ÚLTIMAS UNIDADES disponibles a este precio.
```

### 2. Urgencia (Urgency)

**Principio**: Tiempo limitado impulsa acción inmediata.

**Implementación**:
- "OFERTA POR TIEMPO LIMITADO"
- "APROVECHA AHORA"
- "HOY SOLAMENTE"
- "ANTES QUE SE ACABE"

**Ejemplo de prompt**:
```text path=null start=null
Crea URGENCIA indicando que estas ofertas son POR TIEMPO LIMITADO y deben APROVECHAR AHORA.
```

### 3. Exclusividad (Exclusivity)

**Principio**: Las personas quieren sentirse parte de un grupo selecto.

**Implementación**:
- "OFERTA EXCLUSIVA"
- "SELECCIÓN PREMIUM"
- "ACCESO ESPECIAL"
- "CLIENTE PREFERENTE"

**Ejemplo de prompt**:
```text path=null start=null
Haz que el cliente se sienta ESPECIAL con acceso a OFERTAS EXCLUSIVAS no disponibles para todos.
```

### 4. Prueba social (Social Proof)

**Principio**: Las personas confían en lo que otros han validado.

**Implementación**:
- "MÁS VENDIDO"
- "FAVORITO DE CLIENTES"
- "RECOMENDADO POR EXPERTOS"
- "MILES DE COMPRADORES SATISFECHOS"

### 5. Autoridad (Authority)

**Principio**: Las personas confían en expertos.

**Implementación**:
- "Como experto en calzado deportivo..."
- "Dr. Sneaker Pro recomienda..."
- "Selección profesional..."

### 6. Anclaje de precios (Price Anchoring)

**Principio**: El primer precio mencionado sirve de referencia.

**Implementación**:
- Mencionar presupuesto del usuario primero
- Mostrar productos cercanos al límite superior
- "Normalmente $120, HOY $75"

## Variaciones de prompts por escenario

### Escenario A: Presupuesto muy bajo (<$50)

```text path=null start=null
System: Eres Dr. Sneaker Pro, pero COMPRENSIVO con presupuestos ajustados.

User: El cliente tiene un presupuesto de ${presupuesto_usd} USD que es LIMITADO pero SUFICIENTE para estas joyas ocultas. Enfatiza:
- Relación calidad-precio INCREÍBLE
- Durabilidad para que la inversión VALGA LA PENA
- Estas opciones son las MEJORES del mercado en este rango
- Aún con presupuesto ajustado, NO tienen que sacrificar CALIDAD
```

### Escenario B: Presupuesto medio ($50-$150)

```text path=null start=null
System: Eres Dr. Sneaker Pro, EL MEJOR VENDEDOR.

User: Cliente con presupuesto de ${presupuesto_usd} USD (EXCELENTE rango). Enfatiza:
- OFERTAS EXCLUSIVAS en este rango de precio
- DESCUENTOS ESPECIALES hoy
- Balance PERFECTO entre precio y calidad premium
- STOCK LIMITADO de estos modelos populares
```

### Escenario C: Presupuesto alto (>$150)

```text path=null start=null
System: Eres Dr. Sneaker Pro, asesor de LUJO.

User: Cliente con presupuesto de ${presupuesto_usd} USD (premium). Enfatiza:
- SELECCIÓN EXCLUSIVA de gama alta
- Tecnología de punta y materiales premium
- INVERSIÓN en calidad que PERDURA
- Status y reconocimiento de marca
```

### Escenario D: Cliente indeciso (sin presupuesto)

```text path=null start=null
System: Eres Dr. Sneaker Pro, consultor amigable.

User: Cliente muestra interés pero NO menciona presupuesto. Tu objetivo:
- Generar CURIOSIDAD sobre las ofertas disponibles
- INSISTIR en conocer el presupuesto para dar mejor servicio
- Crear URGENCIA mencionando que las ofertas CAMBIAN DIARIAMENTE
- Usar preguntas abiertas: "¿Tienes en mente un rango de precio?"
```

## Análisis de parámetros temperature

### Temperature = 0.3 (Baja creatividad)

**Ventajas**:
- Respuestas consistentes entre requests
- Predecible y controlado
- Menos riesgo de generar texto inapropiado

**Desventajas**:
- Respuestas repetitivas
- Menos variedad en lenguaje
- Puede sonar robótico

**Uso recomendado**: Entornos de producción con alta consistencia requerida

### Temperature = 0.7 (Media creatividad) ✓ ACTUAL

**Ventajas**:
- Balance entre creatividad y consistencia
- Respuestas naturales y variadas
- Mantiene tono persuasivo sin excesos

**Desventajas**:
- Ocasionalmente puede generar frases muy diferentes
- Requiere monitoreo de calidad

**Uso recomendado**: SprintShop (configuración actual)

### Temperature = 1.0 (Alta creatividad)

**Ventajas**:
- Respuestas muy variadas y originales
- Lenguaje creativo y enganchador
- Sorpresa en cada interacción

**Desventajas**:
- Inconsistencia alta
- Riesgo de generar texto inapropiado o fuera de contexto
- Requiere filtrado y moderación

**Uso recomendado**: Experimentación y A/B testing

# Apéndice G. Análisis de performance y escalabilidad

## Métricas actuales (estimadas)

### Latencia por componente

| Componente | Latencia promedio | Percentil 95 | Percentil 99 |
|-----------|------------------|-------------|-------------|
| Detección presupuesto (regex) | <1ms | 1ms | 2ms |
| Conversión moneda | <1ms | <1ms | <1ms |
| Filtrado productos (M=100) | <1ms | 1ms | 2ms |
| Ordenamiento (M=100) | <1ms | 1ms | 2ms |
| Selección estratificada | <1ms | <1ms | <1ms |
| Llamada OpenRouter IA | 800ms | 1500ms | 2500ms |
| Construcción respuesta | <1ms | 1ms | 2ms |
| **TOTAL** | **~810ms** | **~1520ms** | **~2520ms** |

### Throughput

- **Requests por segundo**: ~1.2 (limitado por IA)
- **Requests por minuto**: ~72
- **Requests por hora**: ~4320

### Cuellos de botella

1. **OpenRouter IA**: 98% del tiempo total
2. Backend Flask: 2% del tiempo total

## Estrategias de optimización

### Optimización 1: Cache de respuestas IA

**Problema**: Consultas idénticas llaman a IA repetidamente.

**Solución**: Redis cache con TTL de 1 hora

```python path=null start=null
import redis
import hashlib

redis_client = redis.Redis(host='localhost', port=6379)

def get_cached_ia_response(prompt, system_message):
    # Generar hash del prompt
    cache_key = hashlib.sha256(f"{prompt}{system_message}".encode()).hexdigest()
    
    # Buscar en cache
    cached = redis_client.get(f"ia_response:{cache_key}")
    if cached:
        return json.loads(cached)
    
    # Llamar a IA
    response = get_openrouter_ai_response(prompt, system_message)
    
    # Guardar en cache (1 hora)
    redis_client.setex(f"ia_response:{cache_key}", 3600, json.dumps(response))
    
    return response
```

**Impacto esperado**:
- Reducción de latencia: 800ms → <5ms para requests duplicados
- Reducción de costo: ~40% (basado en patrones de uso)

### Optimización 2: Procesamiento asíncrono

**Problema**: Request HTTP bloqueante durante llamada a IA.

**Solución**: Usar asyncio con aiohttp

```python path=null start=null
import asyncio
import aiohttp

async def recommend_products_async():
    # Procesamiento síncrono rápido
    presupuesto = detectar_presupuesto(mensaje)
    productos_filtrados = filtrar_productos(productos, presupuesto)
    
    # Llamada asíncrona a IA
    async with aiohttp.ClientSession() as session:
        response = await call_openrouter_async(session, prompt)
    
    return construir_respuesta(response, productos_filtrados)
```

**Impacto esperado**:
- Throughput: 1.2 → 5+ req/s (con workers paralelos)

### Optimización 3: Batch processing

**Problema**: Múltiples usuarios simultáneos generan múltiples llamadas a IA.

**Solución**: Agrupar requests en batches de 10-20 y procesar en paralelo.

**Impacto esperado**:
- Throughput: 1.2 → 15+ req/s
- Latencia: aumenta levemente (p95: 1500ms → 2000ms)

## Escalabilidad horizontal

### Arquitectura propuesta

```text path=null start=null
Load Balancer (Nginx)
     |
     +--- Flask Instance 1 (puerto 5001)
     +--- Flask Instance 2 (puerto 5002)
     +--- Flask Instance 3 (puerto 5003)
     +--- Flask Instance N (puerto 500N)
            |
            v
      Redis Cache (compartido)
            |
            v
   OpenRouter API (externo)
```

### Configuración Nginx

```nginx path=null start=null
upstream sprintshop_backend {
    least_conn;
    server localhost:5001;
    server localhost:5002;
    server localhost:5003;
}

server {
    listen 80;
    server_name sprintshop.com;
    
    location /api/ {
        proxy_pass http://sprintshop_backend;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }
}
```

### Escalabilidad proyectada

- **1 instancia**: ~4000 req/hora
- **3 instancias**: ~12000 req/hora
- **10 instancias**: ~40000 req/hora

## Límites teóricos

### OpenRouter rate limits

- **Free tier**: 20 req/min
- **Paid tier**: 200 req/min (variable por modelo)

Con 10 instancias y paid tier:
- Máximo teórico: **12000 req/hora**
- Práctico (cache 40%): **20000 req/hora**

# Apéndice H. Consideraciones éticas y legales

## Transparencia con el usuario

### Divulgación de IA

Es recomendable informar al usuario que interactúa con un asistente impulsado por IA:

```text path=null start=null
"Este asistente utiliza inteligencia artificial para brindarte recomendaciones personalizadas."
```

### Honestidad en inventario

Si se usa "STOCK LIMITADO" como técnica de venta, debe ser verídico:
- Verificar stock real antes de mostrar mensaje
- No fabricar escasez artificial

## Protección de datos (GDPR/CCPA)

### Datos recopilados

- `user_id`: Identificador del usuario
- `mensaje`: Consulta en lenguaje natural
- `presupuesto_detectado`: Inferido del mensaje

### Principios de privacidad

1. **Minimización**: Solo recopilar datos necesarios
2. **Anonimización**: No almacenar datos personales identificables
3. **Retención limitada**: Eliminar logs después de 90 días
4. **Derecho al olvido**: Permitir que usuarios soliciten eliminación de datos

### Recomendaciones

- No loggear mensajes completos en producción (pueden contener datos sensibles)
- Implementar consentimiento explícito para análisis de consultas
- Proveer política de privacidad clara

## Sesgos del modelo de IA

### Sesgos potenciales identificados

1. **Sesgo de género**: El modelo puede asumir género basado en nombres
2. **Sesgo cultural**: Preferencia por marcas occidentales
3. **Sesgo económico**: Puede juzgar basado en presupuesto

### Mitigación

- Prompts neutros sin asumir características del usuario
- Validación manual de respuestas para detectar patrones discriminatorios
- Feedback loop para reportar respuestas inapropiadas

## Cumplimiento legal e-commerce

### Información obligatoria (México/LATAM)

- Precio final con impuestos incluidos
- Gastos de envío claros
- Política de devoluciones
- Datos de contacto de la empresa

### Publicidad veraz

"OFERTA LIMITADA" y "DESCUENTOS EXCLUSIVOS" deben cumplir:
- Ser verificables
- No inducir a error
- Cumplir con ley de protección al consumidor

# Apéndice I. Monitoreo y alertas

## Dashboards recomendados

### Dashboard 1: Salud del sistema

**Métricas**:
- Status HTTP (% 200, 400, 500)
- Latencia p50/p95/p99
- Throughput (req/min)
- Tasa de error de OpenRouter

**Herramientas**: Grafana + Prometheus

### Dashboard 2: Negocio

**Métricas**:
- Recomendaciones generadas por hora
- Distribución de presupuestos detectados
- Top 10 productos más recomendados
- Tasa de conversión (recomendación → compra)

**Herramientas**: Metabase, Tableau

### Dashboard 3: IA

**Métricas**:
- Latencia de OpenRouter
- Uso de tokens (input/output)
- Costo acumulado por día/mes
- Tasa de fallback (cuando IA no responde)

## Alertas críticas

### Alerta 1: Tasa de error >5%

```yaml path=null start=null
alert: HighErrorRate
expr: rate(http_requests_total{status=~"5.."}[5m]) > 0.05
for: 2m
annotations:
  summary: "Tasa de error elevada en SprintShop"
  description: "{{ $value }}% de requests fallan"
```

### Alerta 2: Latencia p95 >3s

```yaml path=null start=null
alert: HighLatency
expr: histogram_quantile(0.95, http_request_duration_seconds) > 3
for: 5m
annotations:
  summary: "Latencia elevada en SprintShop"
```

### Alerta 3: OpenRouter no disponible

```yaml path=null start=null
alert: OpenRouterDown
expr: openrouter_api_available == 0
for: 1m
annotations:
  summary: "OpenRouter API no responde"
  description: "Usando fallback hardcoded"
```

# Apéndice J. Glosario técnico extendido

- **Percentil 95 (p95)**: Valor por debajo del cual se encuentra el 95% de las observaciones.
- **Throughput**: Número de requests procesados por unidad de tiempo.
- **Fallback**: Mecanismo alternativo cuando el sistema principal falla.
- **Rate limit**: Límite de requests permitidos por unidad de tiempo.
- **Token**: Unidad mínima de texto procesada por modelos de IA (aprox. 4 caracteres).
- **Temperature**: Parámetro que controla aleatoriedad en generación de texto IA.
- **Prompt engineering**: Diseño estratégico de instrucciones para modelos de IA.
- **System message**: Instrucción inicial que define personalidad/comportamiento de la IA.
- **User prompt**: Consulta específica enviada a la IA por el usuario.
- **Regex**: Expresión regular para búsqueda de patrones en texto.
- **Stratified sampling**: Muestreo estratificado que garantiza representación de subgrupos.

# Apéndice K. Cronograma de implementación propuesto

## Fase 1: MVP (4 semanas)

**Semana 1-2**: Backend core
- Detección de presupuesto
- Conversión de monedas
- Filtrado de productos
- Selección estratificada

**Semana 3**: Integración IA
- Conexión con OpenRouter
- Prompt engineering básico
- Manejo de errores

**Semana 4**: Testing y ajustes
- Pruebas unitarias
- Pruebas de integración
- Ajuste de prompts

## Fase 2: Optimización (3 semanas)

**Semana 5**: Cache
- Implementar Redis
- Sistema de invalidación de cache

**Semana 6**: Monitoreo
- Setup Prometheus + Grafana
- Alertas básicas

**Semana 7**: Mejoras UX
- Respuestas más rápidas
- Mejor handling de edge cases

## Fase 3: Escala (4 semanas)

**Semana 8-9**: Infraestructura
- Load balancer
- Múltiples instancias
- Kubernetes (opcional)

**Semana 10**: Persistencia
- Base de datos de productos
- Historial de consultas

**Semana 11**: Analytics
- Dashboards de negocio
- A/B testing de prompts

# Apéndice L. Preguntas frecuentes (FAQ técnico)

**P1: ¿Por qué usar Mixtral-8x7B y no GPT-4?**

R: Mixtral ofrece excelente relación calidad/precio ($0.00024/1K tokens vs $0.03/1K tokens de GPT-4), con latencia similar y suficiente calidad para texto persuasivo.

**P2: ¿Qué pasa si OpenRouter está caído?**

R: El sistema usa fallback hardcoded, retornando texto genérico pero funcional: "¡Perfecto! Con tu presupuesto tengo opciones increíbles..."

**P3: ¿Cómo se manejan monedas no soportadas?**

R: Actualmente solo bs/pesos/euros. Para otras monedas, se asume USD. Recomendado: integrar API de forex (e.g. exchangerate-api.com).

**P4: ¿Se pueden recomendar más de 3 productos?**

R: Sí, modificar constante `MAX_PRODUCTOS_RECOMENDADOS = 3` a 5 o 7. Considerar impacto en UX del frontend.

**P5: ¿Cómo se actualizan las tasas de conversión?**

R: Actualmente hardcoded. Implementar endpoint admin `/api/admin/currency-rates` para actualización manual, o integrar API de forex automática.

**P6: ¿El sistema aprende de interacciones pasadas?**

R: No actualmente. Fase futura: implementar historial de usuario y collaborative filtering para recomendaciones personalizadas.

# Apéndice M. Recursos adicionales

## Documentación oficial

- OpenRouter API: https://openrouter.ai/docs
- Mixtral-8x7B paper: https://arxiv.org/abs/2401.04088
- Flask documentation: https://flask.palletsprojects.com/

## Tutoriales recomendados

- Prompt engineering: https://www.promptingguide.ai/
- Redis caching con Flask: https://redis.io/docs/clients/python/
- Nginx load balancing: https://nginx.org/en/docs/http/load_balancing.html

## Comunidades

- r/MachineLearning (Reddit)
- OpenRouter Discord: https://discord.gg/openrouter
- Flask community: https://discord.gg/pallets

---


**Última actualización**: 2025-10-23
**Versión**: 1.0.0

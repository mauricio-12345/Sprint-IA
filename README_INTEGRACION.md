# 👟 Sprint - Tienda de Zapatillas con IA

**Sistema completo integrado y funcional** - Tienda online + IA + Base de datos local

## ✨ Características principales

✅ **Login/Registro funcional** - Cuentas demo incluidas  
✅ **Base de datos SQLite** - Datos persistentes locales  
✅ **Catálogo de productos** - 10 zapatillas precargadas  
✅ **Carrito de compras** - Persistente por usuario  
✅ **Chat IA inteligente** - Recomendaciones personalizadas  
✅ **Sistema limpio** - Solo archivos esenciales  

## 🔑 Cuentas Demo

| Usuario | Contraseña | Descripción |
|---------|-------------|---------------|
| `demo`  | `demo`      | Cuenta demo principal |
| `admin` | `admin123`  | Cuenta de administrador |

## 🚀 Inicio rápido

### 1️⃣ Iniciar el sistema
```bash
# Opción A: Automático
doble-click en: start_services.bat

# Opción B: Manual
cd Front
npm start
```

### 2️⃣ Abrir el navegador
**🌐 http://localhost:3000**

### 3️⃣ Iniciar sesión
- **Usuario:** `demo`
- **Contraseña:** `demo`
- O crear una nueva cuenta

### 4️⃣ ¡Listo!
- Explora el catálogo 🛍️
- Agrega al carrito 🛌
- Chatea con la IA 🤖

## 🎯 Funcionalidades principales

### 🔐 Sistema de usuarios
- Registro y login con SQLite
- Sesiones persistentes
- Validación de datos

### 🛍️ Tienda de productos
- Productos cargados desde base de datos
- Filtros por categoría
- Carrito de compras persistente
- Favoritos (localStorage)

### 🤖 Chat IA inteligente
- Conectado al microservicio Flask
- Recomendaciones basadas en:
  - Categoría (hombre, mujer, niños)
  - Presupuesto (extrae números del texto)
  - Preferencias del usuario
- Respuesta de respaldo local si IA no disponible

## 💬 Ejemplos de consultas IA

```
"Quiero zapatillas para hombre"
"Algo por menos de $80"
"Zapatillas deportivas para mujer"
"Recomienda algo con descuento"
"Necesito zapatos para niños baratos"
```

## 🔧 Configuración IA (Opcional)

Para IA avanzada con OpenAI, configurar en `Microservice Flask/.env`:
```
OPENAI_API_KEY=tu_api_key_aqui
```

Sin configuración, el sistema funciona con respuestas locales inteligentes.

## 📁 Archivos principales

```
📂 Front/
 ├── 🌐 server.js        # Backend API + SQLite
 ├── 🏠 login.html       # Página de login con cuentas demo
 ├── 📝 register.html    # Registro de usuarios
 ├── 🏠 home.html        # Tienda + Chat IA
 ├── 🛌 cart.html        # Carrito de compras
 ├── 🖾 tienda.db        # Base de datos (se crea automáticamente)
 └── 📦 package.json     # Dependencias Node.js

🤖 Microservice Flask/ (Opcional para IA avanzada)
 ├── app.py
 └── app/routes/ai_routes.py

🚀 start_services.bat  # Iniciador automático
```

## 🎆 Sistema completamente funcional

✅ **Autenticación** - Login/registro con base de datos  
✅ **Catálogo** - 10 zapatillas organizadas por categoría  
✅ **Carrito** - Persistente por usuario en SQLite  
✅ **Chat IA** - Recomendaciones inteligentes  
✅ **Responsive** - Funciona en móvil y desktop  

## 🔧 Todo funciona sin configuración adicional

✨ Base de datos se crea automáticamente  
✨ Productos se cargan en el primer inicio  
✨ Cuentas demo listas para usar  
✨ IA funciona con respuestas locales inteligentes

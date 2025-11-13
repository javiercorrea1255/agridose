# AgriDose-Directoalcampo

**Sistema Completo de Cálculo de Fertilización Agrícola**  
**Desarrollado por**: [Directo al Campo](https://directoalcampo.com)

Plataforma web para calcular dosis de fertilización de suelo (N, P₂O₅, K₂O) y programas de fertilización foliar, siguiendo las normativas **NOM-021-RECNAT-2000** (México), tablas **INIFAP/SADER**, criterios **FAO** y principios **4R Nutrient Stewardship**.

---

## Características

### Fertilización de Suelo
- Múltiples métodos de cálculo:
  - Extracción y Balance
  - Suficiencia y Umbral Crítico con Build-up
  - Mantenimiento
- Conversión ppm → kg/ha según NOM-021-RECNAT-2000
- Ajuste por eficiencia de uso de nutrientes (NUE)
- Sugerencias de mezcla granular (DAP, Urea, MOP)
- Build-up automático para suelos deficientes

### Fertilización Foliar
- Cálculo de concentración y dosis de productos
- Alertas de seguridad (temperatura, humedad, pH)
- Verificación de compatibilidad de mezclas
- Rangos seguros por cultivo y etapa fenológica

### Asistente de IA
- Interpretación inteligente de resultados
- Plan 4R (Fuente, Dosis, Momento, Lugar)
- Análisis de riesgos y plan de monitoreo
- Integración con OpenAI (opcional) o modo local

### Gestión de Datos
- Configuraciones editables vía API REST
- Datos semilla para 8 cultivos comunes
- Persistencia en JSON (migrable a PostgreSQL)
- Exportación de resultados a CSV

---

## Inicio Rápido

### Requisitos Previos
- Docker & Docker Compose
- (Opcional) Clave de API de OpenAI para interpretaciones avanzadas

### Instalación

1. **Clonar el repositorio**
```bash
git clone <repository-url>
cd agridose-directoalcampo
```

2. **Configurar variables de entorno** (opcional)
```bash
cp .env.example .env
# Editar .env y agregar OPENAI_API_KEY si se desea usar IA
```

3. **Levantar servicios con Docker Compose**
```bash
docker-compose up --build
```

4. **Acceder a la aplicación**
- Frontend: http://localhost:5000
- Backend API: http://localhost:8000
- Documentación API: http://localhost:8000/docs

---

## Estructura del Proyecto

```
agridose-directoalcampo/
├── backend/                    # API FastAPI
│   ├── app/
│   │   ├── core/              # Funciones de cálculo
│   │   ├── models/            # Esquemas Pydantic
│   │   ├── routers/           # Endpoints de API
│   │   ├── services/          # Lógica de negocio
│   │   ├── data/              # Configuraciones JSON
│   │   └── main.py            # Aplicación principal
│   ├── Dockerfile
│   └── requirements.txt
├── frontend/                   # Aplicación React
│   ├── src/
│   │   ├── components/        # Componentes React
│   │   ├── utils/             # Utilidades
│   │   ├── App.jsx            # Componente principal
│   │   └── main.jsx           # Punto de entrada
│   ├── Dockerfile
│   └── package.json
├── tests/                      # Tests unitarios
├── docker-compose.yml
├── .env.example
├── api-examples.http           # Ejemplos de requests
├── LICENSE
└── README.md
```

---

## API Endpoints

### Cálculos

**POST** `/api/calc/soil` - Calcular fertilización de suelo
```json
{
  "crop_slug": "maiz",
  "yield_target_t_ha": 8,
  "soil_n_kg_ha": 40,
  "soil_p_ppm": 12,
  "soil_k_ppm": 150,
  "method": "extraccion_balance",
  "p_method": "olsen"
}
```

**POST** `/api/calc/foliar` - Calcular programa foliar
```json
{
  "crop_slug": "maiz",
  "stage": "V6-V8",
  "volume_l_ha": 200,
  "product": {
    "name": "NPK 15-5-30",
    "n_pct": 15,
    "p2o5_pct": 5,
    "k2o_pct": 30
  },
  "temp_c": 25,
  "rh_pct": 50,
  "water_ph": 7.0
}
```

**POST** `/api/ai/interpret` - Generar interpretación con IA
```json
{
  "language": "es",
  "crop_name": "Maíz",
  "soil_result": {...},
  "foliar_result": {...},
  "user_notes": "Rastrojo incorporado"
}
```

### Configuración

- **GET/POST** `/api/config/crops` - Gestionar cultivos
- **GET/POST** `/api/config/thresholds` - Gestionar umbrales críticos
- **GET/POST** `/api/config/foliar` - Gestionar rangos foliares
- **GET/POST** `/api/config/settings` - Gestionar configuración por defecto

### Salud

**GET** `/api/health` - Verificar estado del servicio

---

## Pruebas

### Ejecutar tests unitarios
```bash
# Desde el directorio raíz
python -m pytest tests/ -v

# Con cobertura
python -m pytest tests/ --cov=backend/app --cov-report=html
```

### Tests implementados
- ✅ Conversión ppm → kg/ha (NOM-021)
- ✅ Conversiones elementales (P → P₂O₅, K → K₂O)
- ✅ Cálculo de extracción y balance
- ✅ Cálculo de build-up
- ✅ Dosis de fertilizante con eficiencia
- ✅ Mezcla granular sugerida
- ✅ Advertencias de seguridad foliar
- ✅ Protección contra división por cero

---

## Datos de Cultivos

### Cultivos incluidos (semillas)
1. Maíz (Zea mays)
2. Trigo (Triticum aestivum)
3. Arroz (Oryza sativa)
4. Papa (Solanum tuberosum)
5. Soya (Glycine max)
6. Alfalfa (Medicago sativa)
7. Tomate (Solanum lycopersicum)
8. Chile (Capsicum spp.)

Todos los coeficientes son editables vía API.

---

## Variables de Entorno

| Variable | Descripción | Por defecto |
|----------|-------------|-------------|
| `CORS_ORIGINS` | Orígenes permitidos para CORS | `*` |
| `OPENAI_API_KEY` | Clave API de OpenAI (opcional) | - |
| `LLM_PROVIDER` | Proveedor de LLM | `openai` |
| `LLM_MODEL` | Modelo de LLM a usar | `gpt-4o-mini` |

---

## Metodologías y Referencias

### Normas y Estándares
- **NOM-021-RECNAT-2000**: Especificaciones de fertilidad, salinidad y clasificación de suelos
- **INIFAP/SADER**: Instituto Nacional de Investigaciones Forestales, Agrícolas y Pecuarias
- **FAO**: Organización de las Naciones Unidas para la Alimentación y la Agricultura
- **4R Nutrient Stewardship**: Fuente correcta, Dosis correcta, Momento correcto, Lugar correcto

### Fórmulas Implementadas

**Conversión ppm → kg/ha:**
```
kg/ha = ppm × 0.1 × profundidad(cm) × densidad_aparente(g/cm³)
```

**Conversiones elementales:**
```
P₂O₅ = P_elemental × 2.29
K₂O = K_elemental × 1.20
```

**Dosis de fertilizante:**
```
Fertilizante = (Requerimiento - Crédito_Suelo + BuildUp) / Eficiencia
```

---

## Licencia

MIT License - Ver archivo `LICENSE` para más detalles.

---

## Soporte y Contribuciones

**Directo al Campo**  
Web: https://directoalcampo.com  
Email: soporte@directoalcampo.com

Para reportar problemas o sugerir mejoras, contactar al equipo de Directo al Campo.

---

## Desarrollo

### Ejecutar sin Docker

**Backend:**
```bash
cd backend
pip install -r requirements.txt
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

**Frontend:**
```bash
cd frontend
npm install
npm run dev
```

### Estructura de datos JSON

Los archivos de configuración se encuentran en `backend/app/data/`:
- `crops.json` - Coeficientes de extracción por cultivo
- `thresholds.json` - Umbrales críticos por método de análisis
- `foliar.json` - Rangos seguros de concentración foliar
- `settings.json` - Configuración por defecto del sistema

---

## Acerca de Directo al Campo

**Directo al Campo** es una plataforma dedicada a brindar soluciones tecnológicas para el sector agrícola, combinando conocimiento agronómico con herramientas digitales modernas para mejorar la productividad y sostenibilidad del campo.

**Desarrollado siguiendo las mejores prácticas agronómicas y los estándares internacionales de fertilización de cultivos.**

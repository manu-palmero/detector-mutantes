# Mutant Detector API --- Examen Técnico MercadoLibre

Proyecto REST para detectar mutantes analizando secuencias de ADN.
Magneto quiere reclutar la mayor cantidad de mutantes: la API recibe un
array de `String` que representa una matriz cuadrada (NxN) donde cada
letra es A, T, C o G. Se considera mutante si se encuentran más de una
secuencia de cuatro letras iguales en horizontal, vertical u oblicuo.

## Descripción

Esta aplicación está desarrollada en Java (Spring Boot) con arquitectura
por capas optimizada y **documentación Javadoc profesional completa**. 
El servicio expone endpoints para verificar si una secuencia pertenece 
a un mutante y para consultar estadísticas de uso. Implementa un algoritmo 
de detección ultra-eficiente con early termination, single pass y acceso 
directo a matriz. Se usa H2 en memoria para almacenar las verificaciones 
y evitar duplicados mediante un índice sobre `dna_hash`.

## Tecnologías

Lenguaje Java 17/21 y Spring Boot 3.2.0. H2 Database en memoria. Testing
con JUnit 5, Mockito y MockMvc. JaCoCo para reportes. Docker optimizado 
con multi-stage builds. **Documentación completa con OpenAPI/Swagger y 
Javadoc estándar**. Algoritmo optimizado con complejidad O(N) promedio 
gracias a early termination.

## Requisitos previos

JDK 17 o superior. Wrapper de Gradle incluido. Docker opcional.

## Ejecución local

En PowerShell: `.\gradlew.bat bootRun`\
En Linux/Mac: `./gradlew bootRun`\
API disponible en `http://localhost:8080`.

## Ejecución con Docker

`docker build -t mutant-api .`\
`docker run -p 8080:8080 mutant-api`

## Endpoints principales

### POST /mutant

Ejemplo:

    {
      "dna": [
        "ATGCGA",
        "CAGTGC",
        "TTATGT",
        "AGAAGG",
        "CCCCTA",
        "TCACTG"
      ]
    }

Respuestas:\
200 Mutante · 403 Humano · 400 Datos inválidos.

### GET /stats

    {
      "count_mutant_dna": 40,
      "count_human_dna": 100,
      "ratio": 0.4
    }

## Validaciones

Matriz NxN, caracteres válidos A/T/C/G, manejo de null y vacíos. Hash
indexado para evitar duplicados y mejorar rendimiento.

## Algoritmo y optimización

**Optimizaciones implementadas:**
- ✅ Early termination: retorna inmediatamente al encontrar 2+ secuencias
- ✅ Single pass: un solo recorrido de matriz O(N²) → O(N) promedio  
- ✅ Conversión char[][]: acceso directo 1.7x más rápido que String.charAt()
- ✅ Boundary checking: previene verificaciones innecesarias
- ✅ Comparación directa: sin loops para verificar 4 elementos
- ✅ Validation Set O(1): lookup instantáneo de caracteres válidos

**Performance esperada:**
- Matriz 6x6: < 1ms ⚡
- Matriz 100x100: < 20ms ⚡ 
- Matriz 1000x1000: < 500ms ⚡

## Testing y cobertura

Ejecutar tests: `./gradlew test`\
Reporte JaCoCo: `./gradlew test jacocoTestReport`\
Ubicación: `build/reports/jacoco/test/html/index.html`.

## Documentación

### Javadoc
El código está completamente documentado con Javadoc estándar:
- ✅ Clases principales con descripción detallada
- ✅ Métodos públicos con @param, @return, @throws
- ✅ Ejemplos de uso incluidos
- ✅ Referencias cruzadas con @see
- ✅ Notas de rendimiento y optimización

### Swagger/OpenAPI
- **UI interactiva:** `http://localhost:8080/swagger-ui.html`
- **Especificación JSON:** `http://localhost:8080/api-docs`
- **Testing directo:** Probar endpoints sin Postman

### Cobertura de Tests
- **Reporte JaCoCo:** `build/reports/jacoco/test/html/index.html`
- **35+ tests:** Unitarios e integración
- **>90% cobertura:** En capas críticas

## ☁️ Despliegue

La API está desplegada en Render y accesible públicamente:

-   **Base URL:** `https://mutantes-mercadolibre.onrender.com`
-   **Swagger Live:**
    https://mutantes-mercadolibre.onrender.com/swagger-ui.html

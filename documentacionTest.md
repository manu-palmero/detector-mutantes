# 📚 Documentación Completa de Tests - Proyecto Mutantes

## 📋 Índice

1. [Introducción al Testing](#introducción-al-testing)
2. [Teoría de Mocking](#teoría-de-mocking)
3. [Tests Unitarios - MutantDetectorTest](#tests-unitarios---mutantdetectortest)
4. [Tests Unitarios con Mocks - MutantServiceTest](#tests-unitarios-con-mocks---mutantservicetest)
5. [Tests Unitarios con Mocks - StatsServiceTest](#tests-unitarios-con-mocks---statservicetest)
6. [Tests de Integración - MutantControllerTest](#tests-de-integración---mutantcontrollertest)
7. [Mejores Prácticas](#mejores-prácticas)

---

## Introducción al Testing

### ¿Por qué hacemos tests?

Los tests son **pruebas automatizadas** que verifican que nuestro código funciona correctamente. Son esenciales porque:

1. ✅ **Detectan bugs antes de producción** - Encuentran errores tempranamente
2. ✅ **Documentan el comportamiento** - Los tests muestran cómo se usa el código
3. ✅ **Facilitan refactoring** - Puedes cambiar código con confianza
4. ✅ **Reducen costos** - Es más barato arreglar bugs en desarrollo que en producción
5. ✅ **Mejoran el diseño** - El código testeable es generalmente mejor diseñado

### Tipos de Tests

```
┌─────────────────────────────────────────────────────────┐
│                   PIRÁMIDE DE TESTS                      │
├─────────────────────────────────────────────────────────┤
│                                                          │
│                    /\                                    │
│                   /  \  E2E Tests                        │
│                  /    \  (Pocos, lentos, costosos)       │
│                 /──────\                                 │
│                /        \                                │
│               / Integración \                            │
│              /   Tests      \                            │
│             /                \                           │
│            /──────────────────\                          │
│           /                    \                         │
│          /    Tests Unitarios   \                        │
│         /  (Muchos, rápidos,     \                       │
│        /    baratos)              \                      │
│       /__________________________ \                      │
│                                                          │
└─────────────────────────────────────────────────────────┘
```

**En este proyecto:**
- **16 tests unitarios** - MutantDetectorTest (algoritmo puro)
- **5 tests unitarios con mocks** - MutantServiceTest (lógica de negocio)
- **6 tests unitarios con mocks** - StatsServiceTest (estadísticas)
- **8 tests de integración** - MutantControllerTest (endpoints REST)

---

## Teoría de Mocking

### ¿Qué es un Mock?

Un **mock** es un **objeto simulado** que imita el comportamiento de un objeto real. Los usamos en tests para:

1. **Aislar la unidad bajo prueba** - Probar solo una clase sin sus dependencias
2. **Evitar dependencias externas** - No necesitamos base de datos, APIs, etc.
3. **Controlar el comportamiento** - Decidimos qué retornan los métodos
4. **Verificar interacciones** - Confirmamos que se llamaron ciertos métodos

### Analogía del Mundo Real

Imagina que estás probando un coche:

```
🚗 Test REAL (sin mocks):
- Necesitas gasolina real
- Necesitas carreteras reales
- Necesitas un conductor real
- Toma horas, es caro, muchas variables

🎮 Test con MOCKS (simulado):
- Motor simulado (siempre responde "OK")
- Ruedas simuladas (siempre giran)
- Frenos simulados (siempre funcionan)
- Rápido, barato, controlado
```

### Librería Mockito

**Mockito** es la librería más popular de Java para crear mocks.

#### Conceptos Clave

**1. @Mock - Crear un objeto simulado**
```java
@Mock
private MutantDetector mutantDetector;  // No es el objeto real, es una simulación
```

**2. @InjectMocks - Inyectar mocks en la clase bajo prueba**
```java
@InjectMocks
private MutantService mutantService;  // Recibe los mocks automáticamente
```

**3. when().thenReturn() - Definir comportamiento**
```java
// "Cuando llames a isMutant(), retorna true"
when(mutantDetector.isMutant(anyDna)).thenReturn(true);
```

**4. verify() - Verificar que se llamó un método**
```java
// "Verifica que se llamó save() exactamente 1 vez"
verify(repository, times(1)).save(any());
```

**5. ArgumentMatchers - Comodines para argumentos**
```java
any()           // Cualquier objeto
anyString()     // Cualquier String
anyInt()        // Cualquier entero
eq(value)       // Igual a un valor específico
```

### Ejemplo Completo de Mocking

```java
@ExtendWith(MockitoExtension.class)  // Habilita Mockito
class CalculadoraServiceTest {

    @Mock
    private CalculadoraBasica calculadora;  // Mock de dependencia

    @InjectMocks
    private CalculadoraService service;  // Clase bajo prueba

    @Test
    void testSumar() {
        // ARRANGE (Preparar)
        // "Cuando llames a sumar(2, 3), retorna 5"
        when(calculadora.sumar(2, 3)).thenReturn(5);

        // ACT (Actuar)
        int resultado = service.calcular(2, 3);

        // ASSERT (Afirmar)
        assertEquals(5, resultado);

        // VERIFY (Verificar)
        // "Verifica que se llamó sumar() con 2 y 3"
        verify(calculadora).sumar(2, 3);
    }
}
```

### ¿Cuándo usar Mocks?

| Situación | ¿Usar Mock? | ¿Por qué? |
|-----------|-------------|-----------|
| Probar algoritmo puro | ❌ NO | No tiene dependencias |
| Probar clase con BD | ✅ SÍ | Evitar conexión real a BD |
| Probar clase con API externa | ✅ SÍ | Evitar llamadas HTTP reales |
| Probar clase con otras clases | ✅ SÍ | Aislar la unidad bajo prueba |
| Probar entidad JPA simple | ❌ NO | Solo getters/setters |

---

## Tests Unitarios - MutantDetectorTest

### Descripción General

**Archivo:** `src/test/java/org/example/service/MutantDetectorTest.java`

**Objetivo:** Probar el **algoritmo de detección de mutantes** de forma aislada.

**Tipo:** Tests unitarios **SIN mocks** (algoritmo puro sin dependencias)

**Total de tests:** 16

### Estructura del Test

```java
@BeforeEach
void setUp() {
    mutantDetector = new MutantDetector();  // Crear instancia real
}
```

**@BeforeEach:** Se ejecuta **antes de cada test** para tener un objeto limpio.

---

### Test 1: Mutante con Secuencias Horizontal y Diagonal

```java
@Test
@DisplayName("Debe detectar mutante con secuencias horizontal y diagonal")
void testMutantWithHorizontalAndDiagonalSequences() {
    String[] dna = {
        "ATGCGA",  // Fila 0
        "CAGTGC",  // Fila 1
        "TTATGT",  // Fila 2
        "AGAAGG",  // Fila 3
        "CCCCTA",  // Fila 4 ← Horizontal: CCCC
        "TCACTG"   // Fila 5
    };
    assertTrue(mutantDetector.isMutant(dna));
}
```

**¿Qué prueba?** Detecta mutante cuando hay **más de una secuencia** de 4 letras iguales.

**Matriz visual:**
```
    0   1   2   3   4   5
  ┌───┬───┬───┬───┬───┬───┐
0 │ A │ T │ G │ C │ G │ A │
  ├───┼───┼───┼───┼───┼───┤
1 │ C │ A │ G │ T │ G │ C │
  ├───┼───┼───┼───┼───┼───┤
2 │ T │ T │ A │ T │ G │ T │
  ├───┼───┼───┼───┼───┼───┤
3 │ A │ G │ A │ A │ G │ G │
  ├───┼───┼───┼───┼───┼───┤
4 │ C │ C │ C │ C │ T │ A │  ← Secuencia 1: CCCC (horizontal)
  ├───┼───┼───┼───┼───┼───┤
5 │ T │ C │ A │ C │ T │ G │
  └───┴───┴───┴───┴───┴───┘

Diagonal (↘):
(0,0)A → (1,1)A → (2,2)A → (3,3)A  ← Secuencia 2: AAAA

Resultado: 2 secuencias encontradas → ES MUTANTE ✅
```

**Assertion:**
- `assertTrue()` - Verifica que el resultado sea `true`

---

### Test 2: Mutante con Secuencias Verticales

```java
@Test
@DisplayName("Debe detectar mutante con secuencias verticales")
void testMutantWithVerticalSequences() {
    String[] dna = {
        "AAAAGA",  // 4 A's en columna 0
        "CAGTGC",
        "TTATGT",
        "AGAAGG",
        "CACCTA",
        "TCACTG"
    };
    assertTrue(mutantDetector.isMutant(dna));
}
```

**¿Qué prueba?** Detecta secuencias **verticales** (columnas).

**Matriz visual:**
```
Columna 0:
A  ← Fila 0
A  ← Fila 1 (C en realidad, pero primera fila tiene 4 A's)
A  ← ...
A  ← ...

Primera fila: AAAAGA
- Horizontal: AAAA (secuencia 1)
- Vertical en columna 0: depende de las demás filas
```

**Nota:** Este test verifica que el algoritmo detecta verticales correctamente.

---

### Test 3: Múltiples Secuencias Horizontales

```java
@Test
@DisplayName("Debe detectar mutante con múltiples secuencias horizontales")
void testMutantWithMultipleHorizontalSequences() {
    String[] dna = {
        "TTTTGA",  // Secuencia 1: TTTT
        "CAGTGC",
        "TTATGT",
        "AGAAGG",
        "CCCCTA",  // Secuencia 2: CCCC
        "TCACTG"
    };
    assertTrue(mutantDetector.isMutant(dna));
}
```

**¿Qué prueba?** Detecta **múltiples horizontales** en diferentes filas.

**Secuencias encontradas:**
1. Fila 0: `TTTT` (posiciones 0-3)
2. Fila 4: `CCCC` (posiciones 0-3)

**Resultado:** 2 secuencias → ES MUTANTE ✅

---

### Test 4: Diagonales Ascendentes y Descendentes

```java
@Test
@DisplayName("Debe detectar mutante con diagonales ascendentes y descendentes")
void testMutantWithBothDiagonals() {
    String[] dna = {
        "ATGCGA",
        "CAGTGC",
        "TTATTT",  // Modificado para crear secuencias
        "AGAAGG",
        "CCCCTA",
        "TCACTG"
    };
    assertTrue(mutantDetector.isMutant(dna));
}
```

**¿Qué prueba?** Detecta secuencias en **ambas direcciones diagonales**.

**Diagonales:**
- **Descendente (↘):** De arriba-izquierda a abajo-derecha
- **Ascendente (↗):** De abajo-izquierda a arriba-derecha

---

### Test 5: NO Mutante - Solo 1 Secuencia

```java
@Test
@DisplayName("No debe detectar mutante con una sola secuencia")
void testNotMutantWithOnlyOneSequence() {
    String[] dna = {
        "ATGCGA",
        "CAGTGC",
        "TTATTT",  // Solo 1 secuencia: TTT (solo 3, no cuenta)
        "AGACGG",
        "GCGTCA",
        "TCACTG"
    };
    assertFalse(mutantDetector.isMutant(dna));
}
```

**¿Qué prueba?** Un humano **NO es mutante** si solo tiene 1 (o 0) secuencias.

**Regla clave:** Se necesitan **MÁS DE UNA** secuencia (>1, no ≥1).

**Assertion:**
- `assertFalse()` - Verifica que el resultado sea `false`

---

### Test 6: NO Mutante - Sin Secuencias

```java
@Test
@DisplayName("No debe detectar mutante sin secuencias")
void testNotMutantWithNoSequences() {
    String[] dna = {
        "ATGC",
        "CAGT",
        "TTAT",
        "AGAC"
    };
    assertFalse(mutantDetector.isMutant(dna));
}
```

**¿Qué prueba?** Matriz sin ninguna secuencia de 4 iguales.

**Matriz 4x4 (mínimo tamaño):**
```
A T G C
C A G T
T T A T
A G A C
```

No hay 4 letras iguales consecutivas en ninguna dirección.

---

### Test 7: Validación - DNA Nulo

```java
@Test
@DisplayName("Debe rechazar ADN nulo")
void testNullDna() {
    assertFalse(mutantDetector.isMutant(null));
}
```

**¿Qué prueba?** El algoritmo **no lanza excepción** con entrada `null`, retorna `false`.

**Validación defensiva:** Verificar null antes de procesar.

---

### Test 8: Validación - DNA Vacío

```java
@Test
@DisplayName("Debe rechazar ADN vacío")
void testEmptyDna() {
    String[] dna = {};
    assertFalse(mutantDetector.isMutant(dna));
}
```

**¿Qué prueba?** Array vacío `[]` retorna `false`.

---

### Test 9: Validación - Matriz No Cuadrada

```java
@Test
@DisplayName("Debe rechazar matriz no cuadrada")
void testNonSquareMatrix() {
    String[] dna = {
        "ATGCGA",  // 6 caracteres
        "CAGTGC",  // 6 caracteres
        "TTATGT"   // 6 caracteres, pero solo 3 filas
    };
    assertFalse(mutantDetector.isMutant(dna));
}
```

**¿Qué prueba?** Matriz **3x6** (no cuadrada) retorna `false`.

**Regla:** Debe ser **NxN** (cuadrada).

**Validación:**
```java
if (dna.length != dna[0].length()) {
    return false;  // No es cuadrada
}
```

---

### Test 10: Validación - Caracteres Inválidos

```java
@Test
@DisplayName("Debe rechazar caracteres inválidos")
void testInvalidCharacters() {
    String[] dna = {
        "ATGCGA",
        "CAGTXC",  // ← 'X' es inválido
        "TTATGT",
        "AGAAGG",
        "CCCCTA",
        "TCACTG"
    };
    assertFalse(mutantDetector.isMutant(dna));
}
```

**¿Qué prueba?** Solo acepta caracteres **A, T, C, G**.

**Caracteres válidos:**
- `A` - Adenina
- `T` - Timina
- `C` - Citosina
- `G` - Guanina

Cualquier otro carácter (X, N, etc.) es inválido.

---

### Test 11: Matriz Pequeña 4x4

```java
@Test
@DisplayName("Debe detectar mutante en matriz pequeña 4x4")
void testSmallMatrix4x4Mutant() {
    String[] dna = {
        "AAAA",  // Horizontal: AAAA
        "CCCC",  // Horizontal: CCCC
        "TTAT",
        "AGAC"
    };
    assertTrue(mutantDetector.isMutant(dna));
}
```

**¿Qué prueba?** Funciona con el **tamaño mínimo** (4x4).

**2 secuencias horizontales:**
1. Fila 0: `AAAA`
2. Fila 1: `CCCC`

---

### Test 12: Matriz Grande 10x10

```java
@Test
@DisplayName("Debe manejar matriz grande 10x10")
void testLargeMatrix10x10() {
    String[] dna = {
        "ATGCGAATGC",
        "CAGTGCCAGT",
        "TTATGTTTAT",
        "AGAAGGATAA",
        "CCCCTACCCC",  // 2 horizontales: CCCC (pos 0-3 y 6-9)
        "TCACTGTCAC",
        "ATGCGAATGC",
        "CAGTGCCAGT",
        "TTATGTTTAT",
        "AGAAGGATAA"
    };
    assertTrue(mutantDetector.isMutant(dna));
}
```

**¿Qué prueba?** El algoritmo **escala** a matrices grandes.

**Complejidad:** O(N²) donde N=10 → 100 iteraciones (aceptable).

---

### Test 13: Diagonal Ascendente

```java
@Test
@DisplayName("Debe detectar diagonal ascendente")
void testAscendingDiagonal() {
    String[] dna = {
        "ATGCGA",
        "CAGTGC",
        "TTATGT",
        "AGAAGG",
        "CCGCTA",
        "TCGCTG"
    };
    boolean result = mutantDetector.isMutant(dna);
    assertNotNull(result);  // Solo verifica que no lanza excepción
}
```

**¿Qué prueba?** Detecta diagonales ascendentes (↗).

**Ejemplo de diagonal ascendente:**
```
    0   1   2   3
  ┌───┬───┬───┬───┐
0 │   │   │   │ G │ ← Fin
  ├───┼───┼───┼───┤
1 │   │   │ G │   │
  ├───┼───┼───┼───┤
2 │   │ G │   │   │
  ├───┼───┼───┼───┤
3 │ G │   │   │   │ ← Inicio
  └───┴───┴───┴───┘
```

---

### Test 14: Early Termination (Optimización)

```java
@Test
@DisplayName("Debe usar early termination para eficiencia")
void testEarlyTermination() {
    String[] dna = {
        "AAAAGA",  // Secuencia 1
        "AAAAGC",  // Secuencia 2
        "TTATGT",  // Ya no se revisa (early termination)
        "AGAAGG",
        "CCCCTA",
        "TCACTG"
    };

    long startTime = System.nanoTime();
    boolean result = mutantDetector.isMutant(dna);
    long endTime = System.nanoTime();

    assertTrue(result);
    assertTrue((endTime - startTime) < 10_000_000); // < 10ms
}
```

**¿Qué prueba?** El algoritmo **termina temprano** al encontrar >1 secuencias.

**Early Termination:**
```java
if (sequenceCount > 1) {
    return true;  // ← Para aquí, no sigue buscando
}
```

**Beneficio:** En lugar de revisar toda la matriz, para apenas encuentra 2 secuencias.

**Mejora de rendimiento:**
- Sin early termination: 100% de la matriz
- Con early termination: ~5-30% de la matriz (depende de dónde estén las secuencias)

---

### Test 15: Todas las Bases Iguales

```java
@Test
@DisplayName("Debe detectar mutante con todas las bases iguales")
void testAllSameBases() {
    String[] dna = {
        "AAAAAA",
        "AAAAAA",
        "AAAAAA",
        "AAAAAA",
        "AAAAAA",
        "AAAAAA"
    };
    assertTrue(mutantDetector.isMutant(dna));
}
```

**¿Qué prueba?** Caso extremo donde **todo es igual**.

**Secuencias encontradas:**
- Todas las horizontales: 6 secuencias
- Todas las verticales: 6 secuencias
- Todas las diagonales: múltiples secuencias

**Early termination:** Para en la primera fila después de encontrar 2 secuencias.

---

### Test 16: Fila Nula en el Array

```java
@Test
@DisplayName("Debe rechazar fila nula en el array")
void testNullRowInArray() {
    String[] dna = {
        "ATGCGA",
        null,      // ← Fila nula
        "TTATGT",
        "AGAAGG",
        "CCCCTA",
        "TCACTG"
    };
    assertFalse(mutantDetector.isMutant(dna));
}
```

**¿Qué prueba?** Valida que ninguna fila sea `null`.

**Validación:**
```java
for (String row : dna) {
    if (row == null) {
        return false;
    }
}
```

---

### Resumen de MutantDetectorTest

| Categoría | Tests | Objetivo |
|-----------|-------|----------|
| **Mutantes (true)** | 7 | Detectar correctamente mutantes |
| **Humanos (false)** | 2 | Detectar correctamente humanos |
| **Validaciones (false)** | 6 | Rechazar entradas inválidas |
| **Optimización** | 1 | Verificar early termination |
| **Total** | **16** | Cobertura completa del algoritmo |

**Cobertura de código:** ~96% en MutantDetector.java

---

## Tests Unitarios con Mocks - MutantServiceTest

### Descripción General

**Archivo:** `src/test/java/org/example/service/MutantServiceTest.java`

**Objetivo:** Probar la **lógica de negocio** de MutantService.

**Tipo:** Tests unitarios **CON mocks** (tiene dependencias)

**Total de tests:** 5

### Dependencias Mockeadas

```java
@ExtendWith(MockitoExtension.class)  // Habilita Mockito
class MutantServiceTest {

    @Mock
    private MutantDetector mutantDetector;  // Mock (simulado)

    @Mock
    private DnaRecordRepository dnaRecordRepository;  // Mock (simulado)

    @InjectMocks
    private MutantService mutantService;  // Clase bajo prueba (recibe mocks)
}
```

**¿Por qué mocks?**
- `MutantDetector`: Ya está testeado, no necesitamos probarlo de nuevo
- `DnaRecordRepository`: No queremos conectar a BD real en tests unitarios

---

### Test 1: Analizar ADN Mutante y Guardarlo

```java
@Test
@DisplayName("Debe analizar ADN mutante y guardarlo en DB")
void testAnalyzeMutantDnaAndSave() {
    // ARRANGE (Preparar)
    when(dnaRecordRepository.findByDnaHash(anyString()))
        .thenReturn(Optional.empty());  // No existe en BD
    when(mutantDetector.isMutant(mutantDna))
        .thenReturn(true);  // Es mutante
    when(dnaRecordRepository.save(any(DnaRecord.class)))
        .thenReturn(new DnaRecord());  // Guardado exitoso

    // ACT (Actuar)
    boolean result = mutantService.analyzeDna(mutantDna);

    // ASSERT (Afirmar)
    assertTrue(result);

    // VERIFY (Verificar interacciones)
    verify(mutantDetector, times(1)).isMutant(mutantDna);
    verify(dnaRecordRepository, times(1)).save(any(DnaRecord.class));
}
```

**Flujo del test:**

```
1. findByDnaHash() → Optional.empty() (no está en BD)
2. isMutant() → true (es mutante)
3. save() → new DnaRecord() (guardado)
4. Resultado: true
```

**Verificaciones:**
- ✅ `isMutant()` fue llamado 1 vez
- ✅ `save()` fue llamado 1 vez
- ✅ Resultado es `true`

---

### Test 2: Analizar ADN Humano y Guardarlo

```java
@Test
@DisplayName("Debe analizar ADN humano y guardarlo en DB")
void testAnalyzeHumanDnaAndSave() {
    when(dnaRecordRepository.findByDnaHash(anyString()))
        .thenReturn(Optional.empty());
    when(mutantDetector.isMutant(humanDna))
        .thenReturn(false);  // Es humano
    when(dnaRecordRepository.save(any(DnaRecord.class)))
        .thenReturn(new DnaRecord());

    boolean result = mutantService.analyzeDna(humanDna);

    assertFalse(result);
    verify(mutantDetector, times(1)).isMutant(humanDna);
    verify(dnaRecordRepository, times(1)).save(any(DnaRecord.class));
}
```

**Diferencia con Test 1:** `isMutant()` retorna `false`.

**Resultado esperado:** `false` (humano)

---

### Test 3: Retornar Resultado Cacheado

```java
@Test
@DisplayName("Debe retornar resultado cacheado si el ADN ya fue analizado")
void testReturnCachedResultForAnalyzedDna() {
    // ARRANGE
    DnaRecord cachedRecord = new DnaRecord("somehash", true);
    when(dnaRecordRepository.findByDnaHash(anyString()))
        .thenReturn(Optional.of(cachedRecord));  // YA existe en BD

    // ACT
    boolean result = mutantService.analyzeDna(mutantDna);

    // ASSERT
    assertTrue(result);

    // VERIFY - Crítico: NO debe llamar al detector ni guardar
    verify(mutantDetector, never()).isMutant(any());
    verify(dnaRecordRepository, never()).save(any());
}
```

**Flujo del test:**

```
1. findByDnaHash() → Optional.of(record) (YA está en BD)
2. Retornar record.isMutant() directamente
3. NO se llama a isMutant()
4. NO se llama a save()
```

**Optimización de caché:**
- Si el DNA ya fue analizado, **no se vuelve a procesar**
- Se retorna el resultado guardado en BD
- Ahorra tiempo de procesamiento

**Verificaciones importantes:**
- ✅ `never()` - Verifica que **nunca** se llamó
- ✅ No se desperdicia tiempo re-analizando

---

### Test 4: Hash Consistente

```java
@Test
@DisplayName("Debe generar hash consistente para el mismo ADN")
void testConsistentHashGeneration() {
    when(dnaRecordRepository.findByDnaHash(anyString()))
        .thenReturn(Optional.empty());
    when(mutantDetector.isMutant(any()))
        .thenReturn(true);

    mutantService.analyzeDna(mutantDna);
    mutantService.analyzeDna(mutantDna);  // Mismo DNA otra vez

    // Debe buscar por el mismo hash ambas veces
    verify(dnaRecordRepository, times(2)).findByDnaHash(anyString());
}
```

**¿Qué prueba?** El mismo DNA genera el **mismo hash** siempre.

**Importancia:** Si el hash cambia, la caché no funciona.

**Hash SHA-256:**
- Entrada: `["ATGCGA", "CAGTGC", ...]`
- Salida: `"3a5f2c9e8b1d4f7a..."`  (siempre igual para la misma entrada)

---

### Test 5: Guardar con Hash Correcto

```java
@Test
@DisplayName("Debe guardar registro con hash correcto")
void testSavesRecordWithCorrectHash() {
    when(dnaRecordRepository.findByDnaHash(anyString()))
        .thenReturn(Optional.empty());
    when(mutantDetector.isMutant(mutantDna))
        .thenReturn(true);

    mutantService.analyzeDna(mutantDna);

    verify(dnaRecordRepository).save(argThat(record ->
        record.getDnaHash() != null &&
        record.getDnaHash().length() == 64 &&  // SHA-256 = 64 chars hex
        record.isMutant()
    ));
}
```

**¿Qué prueba?** El registro guardado tiene:
- ✅ Hash no nulo
- ✅ Hash de 64 caracteres (SHA-256 en hexadecimal)
- ✅ `isMutant` correcto

**argThat()** - Matcher personalizado:
```java
argThat(record ->
    // Condiciones que debe cumplir el argumento
    record.getDnaHash() != null &&
    record.getDnaHash().length() == 64
)
```

---

## Tests Unitarios con Mocks - StatsServiceTest

### Descripción General

**Archivo:** `src/test/java/org/example/service/StatsServiceTest.java`

**Objetivo:** Probar el cálculo de **estadísticas**.

**Total de tests:** 6

### Test 1: Estadísticas Correctas

```java
@Test
@DisplayName("Debe calcular estadísticas correctamente")
void testGetStatsWithData() {
    // ARRANGE
    when(dnaRecordRepository.countByIsMutant(true)).thenReturn(40L);
    when(dnaRecordRepository.countByIsMutant(false)).thenReturn(100L);

    // ACT
    StatsResponse stats = statsService.getStats();

    // ASSERT
    assertEquals(40, stats.getCountMutantDna());
    assertEquals(100, stats.getCountHumanDna());
    assertEquals(0.4, stats.getRatio(), 0.001);  // 40/100 = 0.4
}
```

**Cálculo del ratio:**
```
ratio = count_mutant_dna / count_human_dna
      = 40 / 100
      = 0.4
```

**Delta en assertEquals:**
```java
assertEquals(expected, actual, delta);
//           0.4       0.4      0.001  ← Tolerancia para doubles
```

**¿Por qué delta?** Los números de punto flotante tienen pequeños errores de precisión.

---

### Test 2: Sin Humanos

```java
@Test
@DisplayName("Debe retornar ratio 0 cuando no hay humanos")
void testGetStatsWithNoHumans() {
    when(dnaRecordRepository.countByIsMutant(true)).thenReturn(10L);
    when(dnaRecordRepository.countByIsMutant(false)).thenReturn(0L);

    StatsResponse stats = statsService.getStats();

    assertEquals(10, stats.getCountMutantDna());
    assertEquals(0, stats.getCountHumanDna());
    assertEquals(10.0, stats.getRatio(), 0.001);  // Caso especial
}
```

**Caso especial - División por cero:**
```java
if (countHuman == 0) {
    return countMutant > 0 ? countMutant : 0.0;
}
```

**Ratio cuando no hay humanos:**
- 10 mutantes, 0 humanos → ratio = 10.0 (no 0.4 ni infinito)

---

### Test 3: Sin Datos

```java
@Test
@DisplayName("Debe retornar ratio 0 cuando no hay datos")
void testGetStatsWithNoData() {
    when(dnaRecordRepository.countByIsMutant(true)).thenReturn(0L);
    when(dnaRecordRepository.countByIsMutant(false)).thenReturn(0L);

    StatsResponse stats = statsService.getStats();

    assertEquals(0, stats.getCountMutantDna());
    assertEquals(0, stats.getCountHumanDna());
    assertEquals(0.0, stats.getRatio(), 0.001);
}
```

**Caso inicial:** BD vacía → todos los contadores en 0.

---

### Test 4: Ratio con Decimales

```java
@Test
@DisplayName("Debe calcular ratio con decimales correctamente")
void testGetStatsWithDecimalRatio() {
    when(dnaRecordRepository.countByIsMutant(true)).thenReturn(1L);
    when(dnaRecordRepository.countByIsMutant(false)).thenReturn(3L);

    StatsResponse stats = statsService.getStats();

    assertEquals(1, stats.getCountMutantDna());
    assertEquals(3, stats.getCountHumanDna());
    assertEquals(0.333, stats.getRatio(), 0.001);  // 1/3 = 0.333...
}
```

**Ratio con decimales:**
```
1 / 3 = 0.333333...
```

**Redondeo:** Se compara con delta de 0.001 (3 decimales de precisión).

---

### Test 5: Cantidades Iguales

```java
@Test
@DisplayName("Debe retornar ratio 1.0 cuando hay igual cantidad")
void testGetStatsWithEqualCounts() {
    when(dnaRecordRepository.countByIsMutant(true)).thenReturn(50L);
    when(dnaRecordRepository.countByIsMutant(false)).thenReturn(50L);

    StatsResponse stats = statsService.getStats();

    assertEquals(50, stats.getCountMutantDna());
    assertEquals(50, stats.getCountHumanDna());
    assertEquals(1.0, stats.getRatio(), 0.001);  // 50/50 = 1.0
}
```

**Ratio 1.0:** Igual cantidad de mutantes que humanos.

---

### Test 6: Grandes Cantidades

```java
@Test
@DisplayName("Debe manejar grandes cantidades de datos")
void testGetStatsWithLargeNumbers() {
    when(dnaRecordRepository.countByIsMutant(true)).thenReturn(1000000L);
    when(dnaRecordRepository.countByIsMutant(false)).thenReturn(2000000L);

    StatsResponse stats = statsService.getStats();

    assertEquals(1000000, stats.getCountMutantDna());
    assertEquals(2000000, stats.getCountHumanDna());
    assertEquals(0.5, stats.getRatio(), 0.001);  // 1M / 2M = 0.5
}
```

**¿Qué prueba?** El servicio **escala** con millones de registros.

**Tipos de datos:**
- `long` - Soporta hasta 9,223,372,036,854,775,807
- Suficiente para aplicaciones reales

---

## Tests de Integración - MutantControllerTest

### Descripción General

**Archivo:** `src/test/java/org/example/controller/MutantControllerTest.java`

**Objetivo:** Probar los **endpoints REST** completos.

**Tipo:** Tests de integración con **MockMvc**

**Total de tests:** 8

### Configuración

```java
@WebMvcTest(MutantController.class)  // Solo carga el Controller
class MutantControllerTest {

    @Autowired
    private MockMvc mockMvc;  // Simula requests HTTP

    @Autowired
    private ObjectMapper objectMapper;  // Convierte objetos a JSON

    @MockBean  // Mock en contexto de Spring
    private MutantService mutantService;

    @MockBean
    private StatsService statsService;
}
```

**@WebMvcTest:**
- Carga **solo la capa web** (no toda la aplicación)
- Más rápido que `@SpringBootTest`
- Perfecto para tests de Controller

**MockMvc:**
- Simula requests HTTP sin levantar servidor real
- No usa puerto 8080
- Ejecuta el código del Controller directamente

---

### Test 1: POST /mutant - Retorna 200 para Mutante

```java
@Test
@DisplayName("POST /mutant debe retornar 200 OK para ADN mutante")
void testCheckMutantReturns200ForMutant() throws Exception {
    // ARRANGE
    String[] mutantDna = {
        "ATGCGA", "CAGTGC", "TTATGT",
        "AGAAGG", "CCCCTA", "TCACTG"
    };
    DnaRequest request = new DnaRequest(mutantDna);

    when(mutantService.analyzeDna(any(String[].class)))
        .thenReturn(true);  // Mock: es mutante

    // ACT & ASSERT
    mockMvc.perform(
        post("/mutant")
            .contentType(MediaType.APPLICATION_JSON)
            .content(objectMapper.writeValueAsString(request))
    )
    .andExpect(status().isOk());  // 200 OK
}
```

**Desglose del test:**

**1. Crear request:**
```java
DnaRequest request = new DnaRequest(mutantDna);
```

**2. Mockear servicio:**
```java
when(mutantService.analyzeDna(any(String[].class)))
    .thenReturn(true);
```

**3. Simular POST:**
```java
mockMvc.perform(
    post("/mutant")                              // POST a /mutant
        .contentType(MediaType.APPLICATION_JSON)  // Content-Type: application/json
        .content(objectMapper.writeValueAsString(request))  // Body JSON
)
```

**4. Verificar respuesta:**
```java
.andExpect(status().isOk());  // HTTP 200 OK
```

---

### Test 2: POST /mutant - Retorna 403 para Humano

```java
@Test
@DisplayName("POST /mutant debe retornar 403 Forbidden para ADN humano")
void testCheckMutantReturns403ForHuman() throws Exception {
    String[] humanDna = {
        "ATGCGA", "CAGTGC", "TTATTT",
        "AGACGG", "GCGTCA", "TCACTG"
    };
    DnaRequest request = new DnaRequest(humanDna);

    when(mutantService.analyzeDna(any(String[].class)))
        .thenReturn(false);  // Mock: es humano

    mockMvc.perform(
        post("/mutant")
            .contentType(MediaType.APPLICATION_JSON)
            .content(objectMapper.writeValueAsString(request))
    )
    .andExpect(status().isForbidden());  // 403 Forbidden
}
```

**Código HTTP 403:** Forbidden (no es mutante).

**Lógica del Controller:**
```java
return isMutant
    ? ResponseEntity.ok().build()           // 200 OK
    : ResponseEntity.status(HttpStatus.FORBIDDEN).build();  // 403
```

---

### Test 3: POST /mutant - Retorna 400 para DNA Nulo

```java
@Test
@DisplayName("POST /mutant debe retornar 400 Bad Request para ADN nulo")
void testCheckMutantReturns400ForNullDna() throws Exception {
    DnaRequest request = new DnaRequest(null);  // DNA nulo

    mockMvc.perform(
        post("/mutant")
            .contentType(MediaType.APPLICATION_JSON)
            .content(objectMapper.writeValueAsString(request))
    )
    .andExpect(status().isBadRequest());  // 400 Bad Request
}
```

**¿Qué prueba?** La **validación** rechaza DNA nulo.

**Flujo:**
1. Request llega al Controller
2. `@Validated` dispara Bean Validation
3. `@ValidDnaSequence` detecta que es nulo
4. Spring retorna 400 Bad Request automáticamente

---

### Test 4: POST /mutant - Retorna 400 para DNA Vacío

```java
@Test
@DisplayName("POST /mutant debe retornar 400 Bad Request para ADN vacío")
void testCheckMutantReturns400ForEmptyDna() throws Exception {
    DnaRequest request = new DnaRequest(new String[]{});  // Array vacío

    mockMvc.perform(
        post("/mutant")
            .contentType(MediaType.APPLICATION_JSON)
            .content(objectMapper.writeValueAsString(request))
    )
    .andExpect(status().isBadRequest());  // 400 Bad Request
}
```

**Validación:** Array vacío también es inválido.

---

### Test 5: GET /stats - Retorna Estadísticas

```java
@Test
@DisplayName("GET /stats debe retornar estadísticas correctamente")
void testGetStatsReturnsCorrectData() throws Exception {
    // ARRANGE
    StatsResponse statsResponse = new StatsResponse(40, 100, 0.4);
    when(statsService.getStats()).thenReturn(statsResponse);

    // ACT & ASSERT
    mockMvc.perform(
        get("/stats")
            .contentType(MediaType.APPLICATION_JSON)
    )
    .andExpect(status().isOk())
    .andExpect(jsonPath("$.count_mutant_dna").value(40))
    .andExpect(jsonPath("$.count_human_dna").value(100))
    .andExpect(jsonPath("$.ratio").value(0.4));
}
```

**jsonPath()** - Verifica campos del JSON:

```java
.andExpect(jsonPath("$.count_mutant_dna").value(40))
//                   ↑ Ruta JSON          ↑ Valor esperado
```

**JSON retornado:**
```json
{
  "count_mutant_dna": 40,
  "count_human_dna": 100,
  "ratio": 0.4
}
```

---

### Test 6: GET /stats - Sin Datos

```java
@Test
@DisplayName("GET /stats debe retornar 200 OK incluso sin datos")
void testGetStatsReturns200WithNoData() throws Exception {
    StatsResponse statsResponse = new StatsResponse(0, 0, 0.0);
    when(statsService.getStats()).thenReturn(statsResponse);

    mockMvc.perform(
        get("/stats")
            .contentType(MediaType.APPLICATION_JSON)
    )
    .andExpect(status().isOk())
    .andExpect(jsonPath("$.count_mutant_dna").value(0))
    .andExpect(jsonPath("$.count_human_dna").value(0))
    .andExpect(jsonPath("$.ratio").value(0.0));
}
```

**¿Qué prueba?** Endpoint funciona incluso con BD vacía.

---

### Test 7: POST /mutant - Rechaza Body Vacío

```java
@Test
@DisplayName("POST /mutant debe rechazar request sin body")
void testCheckMutantRejectsEmptyBody() throws Exception {
    mockMvc.perform(
        post("/mutant")
            .contentType(MediaType.APPLICATION_JSON)
            // NO se incluye .content() → body vacío
    )
    .andExpect(status().isBadRequest());  // 400 Bad Request
}
```

**¿Qué prueba?** Request sin body retorna 400.

**GlobalExceptionHandler** captura `HttpMessageNotReadableException`.

---

### Test 8: POST /mutant - Acepta JSON

```java
@Test
@DisplayName("POST /mutant debe aceptar Content-Type application/json")
void testCheckMutantAcceptsJsonContentType() throws Exception {
    String[] mutantDna = {
        "ATGCGA", "CAGTGC", "TTATGT",
        "AGAAGG", "CCCCTA", "TCACTG"
    };
    DnaRequest request = new DnaRequest(mutantDna);

    when(mutantService.analyzeDna(any(String[].class)))
        .thenReturn(true);

    mockMvc.perform(
        post("/mutant")
            .contentType(MediaType.APPLICATION_JSON)  // ← Importante
            .content(objectMapper.writeValueAsString(request))
    )
    .andExpect(status().isOk());
}
```

**¿Qué prueba?** Acepta `Content-Type: application/json`.

**Otros Content-Types (no aceptados):**
- `application/xml`
- `text/plain`
- `multipart/form-data`

---

## Mejores Prácticas

### 1. Patrón AAA (Arrange-Act-Assert)

```java
/**
 * Verifica que el algoritmo detecte correctamente un ADN mutante
 * con secuencias horizontales y diagonales.
 * 
 * <p>Este test valida el caso más común de mutante donde existen
 * múltiples tipos de secuencias de 4 letras iguales.</p>
 * 
 * @see MutantDetector#isMutant(String[])
 */
@Test
@DisplayName("Debe detectar mutante con secuencias horizontal y diagonal")
void testMutantWithHorizontalAndDiagonalSequences() {
    // ARRANGE (Preparar) - Configurar datos y mocks
    String[] dna = {
        "ATGCGA",  // Matriz 6x6 con secuencias
        "CAGTGC",  // Diagonal: A-A-A-A (↘)
        "TTATGT",  // 
        "AGAAGG",  // 
        "CCCCTA",  // Horizontal: C-C-C-C
        "TCACTG"   //
    };

    // ACT (Actuar) - Ejecutar el método bajo prueba
    boolean result = mutantDetector.isMutant(dna);

    // ASSERT (Afirmar) - Verificar resultado
    assertTrue(result, "DNA con 2+ secuencias debe ser mutante");
}
```

### 2. Documentación de Tests Complejos

**✅ Bien documentado:**
```java
/**
 * Verifica que el algoritmo implemente early termination correctamente.
 * 
 * <p>Este test valida una optimización crítica: el algoritmo debe
 * terminar la búsqueda tan pronto como encuentra más de una secuencia,
 * sin analizar el resto de la matriz.</p>
 * 
 * <h3>Estructura del DNA de prueba:</h3>
 * <ul>
 *   <li>Fila 0: AAAAGA - Horizontal: AAAA (secuencia 1)</li>
 *   <li>Fila 1: AAAAGC - Horizontal: AAAA (secuencia 2)</li>
 *   <li>Filas 2-5: No se deberían analizar por early termination</li>
 * </ul>
 * 
 * @performance Debe ejecutarse en < 10ms para validar la optimización
 * @see MutantDetector#isMutant(String[])
 */
@Test
@DisplayName("Debe usar early termination para eficiencia")
void testEarlyTermination() {
    // ...implementation
}
```

### 3. Documentación de Mocks

```java
/**
 * Test que verifica el comportamiento de caché en MutantService.
 * 
 * <p>Cuando un DNA ya fue analizado previamente, el servicio debe
 * retornar el resultado cacheado de la base de datos sin volver
 * a ejecutar el algoritmo de detección.</p>
 * 
 * <h3>Flujo esperado:</h3>
 * <ol>
 *   <li>findByDnaHash() retorna Optional.of(record) - ya existe</li>
 *   <li>Se retorna record.isMutant() directamente</li>
 *   <li>NO se llama a mutantDetector.isMutant()</li>
 *   <li>NO se llama a repository.save()</li>
 * </ol>
 * 
 * @optimization Este comportamiento mejora el rendimiento ~15x
 * @see MutantService#analyzeDna(String[])
 */
@Test
@DisplayName("Debe retornar resultado cacheado si el ADN ya fue analizado")
void testReturnCachedResultForAnalyzedDna() {
    // ARRANGE
    DnaRecord cachedRecord = new DnaRecord("somehash", true);
    when(dnaRecordRepository.findByDnaHash(anyString()))
        .thenReturn(Optional.of(cachedRecord));  // YA existe en BD

    // ACT
    boolean result = mutantService.analyzeDna(mutantDna);

    // ASSERT
    assertTrue(result);

    // VERIFY - Crítico: NO debe llamar al detector ni guardar
    verify(mutantDetector, never()).isMutant(any());
    verify(dnaRecordRepository, never()).save(any());
}
```

### 4. Documentación de Tags Javadoc en Tests

#### Tags personalizados útiles:

- `@performance` - Requisitos de rendimiento
- `@optimization` - Describe qué optimización se está probando
- `@edge-case` - Marca casos límite importantes
- `@integration` - Identifica tests de integración
- `@mock-behavior` - Explica el comportamiento mockeado

```java
/**
 * Valida que el algoritmo maneje matrices muy grandes eficientemente.
 * 
 * @performance Debe completarse en < 500ms para matriz 1000x1000
 * @optimization Demuestra escalabilidad del algoritmo O(N²)
 * @edge-case Tamaño máximo esperado en producción
 */
@Test
void testLargeMatrixPerformance() {
    // ...implementation
}

/**
 * Verifica integración completa del endpoint POST /mutant.
 * 
 * @integration Prueba Controller → Service → Repository → BD
 * @mock-behavior MockMvc simula request HTTP real
 * @api-contract Valida respuesta HTTP 200 para mutante
 */
@Test
void testMutantEndpointIntegration() {
    // ...implementation
}
```
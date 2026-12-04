# Efficient Sort — Crystal

Implementación de la especificación [08_Efficient_Sort](https://yorche3.github.io/programming_languages/core/algorithms/08_Efficient_Sort/) en **Crystal**, compilada y probada con **crystal spec**.

**ES:** Biblioteca en `src/` con pruebas unitarias en `spec/`. Implementa manualmente `quick_sort`, `merge_sort`, `heap_sort` y `red_black_tree_sort` sobre `Array(Int32)?`, además de la superficie mínima de prueba (Vía B) para verificar las invariantes del max-heap plano y del árbol rojo-negro LLRB 2-3 con contadores de duplicados.

**EN:** Library under `src/` with unit tests under `spec/`. Manually implements `quick_sort`, `merge_sort`, `heap_sort`, and `red_black_tree_sort` over `Array(Int32)?`, together with the minimal test surface (Path B) to verify flat max-heap and counted LLRB 2-3 red-black tree invariants.

---

## 📂 Archivos y estructura / Files & Structure

| Archivo / File | Propósito / Purpose |
|---|---|
| [`shard.yml`](shard.yml) | Manifiesto del proyecto Crystal / Crystal project manifest |
| [`src/efficient_sort.cr`](src/efficient_sort.cr) | Implementación de los cuatro algoritmos, `RedBlackNode`, `RedBlackTree` y superficie de prueba / Implementation of the four algorithms, `RedBlackNode`, `RedBlackTree`, and test surface |
| [`spec/spec_helper.cr`](spec/spec_helper.cr) | Configuración del entorno de pruebas / Test environment setup |
| [`spec/efficient_sort_spec.cr`](spec/efficient_sort_spec.cr) | Suite de pruebas unitarias e invariantes (59 ejemplos) / Unit and invariant test suite (59 examples) |
| [`.gitignore`](.gitignore) | Archivos y directorios excluidos del control de versiones / Ignored files and directories |
| [`README.md`](README.md) | Este archivo de documentación / This documentation file |

**Estructura de directorios / Directory structure:**

```text
efficient_sort/
├── shard.yml                     # Manifiesto del proyecto
├── src/
│   └── efficient_sort.cr         # Cuatro algoritmos + LLRB + superficie de prueba
├── spec/
│   ├── spec_helper.cr            # Configuración de specs
│   └── efficient_sort_spec.cr    # Suite de pruebas (59 examples)
├── .gitignore                    # Archivos ignorados
└── README.md                     # Este archivo
```

> **Nota de desviación / Deviation note:** La especificación propone `src/efficient_sort.ext` + `test/efficient_sort_test.ext` + `test/run_tests.ext`. En el ecosistema idiomático de Crystal, las pruebas se alojan en `spec/` con sufijo `_spec.cr` y se ejecutan directamente con `crystal spec`, sin requerir un script `run_tests.ext` adicional.
>
> **Deviation note:** The specification proposes `src/efficient_sort.ext` + `test/efficient_sort_test.ext` + `test/run_tests.ext`. In Crystal's idiomatic ecosystem, tests live under `spec/` with a `_spec.cr` suffix and run directly with `crystal spec`, without needing a separate `run_tests.ext` script.

---

## 🛠️ Enfoque y construcción / Approach & Build

**ES:** Mismo patrón modular que [`data_structures_basics`](../data_structures_basics/README.md) y [`numbers`](../../foundations/numbers/README.md): proyecto inicializado con estructura estándar de Crystal (`shard.yml`, `src/`, `spec/`), sin dependencias externas y probado con `crystal spec`. Toda la lógica vive bajo `module EfficientSort`. Para permitir la verificación independiente de invariantes desde `spec/` (Vía B de la especificación), el módulo expone `heap_build`, `sift_down`, `RedBlackNode` (lectura), `RedBlackTree`, `rb_empty`, `rb_insert` y `rb_to_sequence`.

**EN:** Same modular pattern as [`data_structures_basics`](../data_structures_basics/README.md) and [`numbers`](../../foundations/numbers/README.md): standard Crystal layout (`shard.yml`, `src/`, `spec/`), zero external dependencies, tested with `crystal spec`. All logic lives under `module EfficientSort`. To allow independent invariant verification from `spec/` (specification Path B), the module exposes `heap_build`, `sift_down`, `RedBlackNode` (read-only), `RedBlackTree`, `rb_empty`, `rb_insert`, and `rb_to_sequence`.

---

## 📄 Configuración clave / Key Configuration

### `shard.yml` — Manifiesto del proyecto / Project manifest

```yaml
name: efficient_sort
version: 0.1.0

authors:
  - yorche3 <hyaoki123@gmail.com>

crystal: '>= 1.20.2'

license: MIT
```

**ES:** Sin dependencias externas; emplea el framework `spec` incluido en la biblioteca estándar de Crystal `1.20.2`.

**EN:** No external dependencies; uses the built-in `spec` framework from Crystal `1.20.2`'s standard library.

---

## 🚀 Compilación y ejecución / Build & Run

```bash
# Verificación estática / Static check
crystal build --no-codegen --warnings all --error-on-warnings src/efficient_sort.cr

# Ejecutar las pruebas / Run tests
crystal spec
```

**Salida real / Actual output:**

```text
Crystal 1.20.2 [2482c62c1] (2026-05-15)

LLVM: 20.1.8
Default target: x86_64-unknown-linux-gnu
...........................................................

Finished in 1.77 milliseconds
59 examples, 0 failures, 0 errors, 0 pending
```

---

## 🧠 Algoritmos y operaciones / Algorithms & Operations

| Operación / Operation | Entrada → salida / Input → output | Complejidad / Complexity | Notas / Notes |
|---|---|---|---|
| `EfficientSort.quick_sort(arr)` | `Array(Int32)? → Array(Int32)?` | Tiempo: $O(n \log n)$ promedio / average, $O(n^2)$ peor / worst · Espacio aux.: $O(\log n)$ pila / stack | In-place (conserva identidad); partición Hoare con pivote central y recursión sobre el lado menor / In-place (retains identity); Hoare middle-pivot partition, recurses on smaller side |
| `EfficientSort.merge_sort(arr)` | `Array(Int32)? → Array(Int32)?` | Tiempo: $O(n \log n)$ todos los casos / all cases · Espacio aux.: $O(n)$ buffer + $O(\log n)$ pila / stack | Estable (`<=`); copia `arr` una vez a `result` y reutiliza un buffer único `buf` de tamaño $n$ sin mutar `arr` / Stable (`<=`); duplicates `arr` once into `result` and reuses a single size-$n$ buffer `buf` without mutating `arr` |
| `EfficientSort.heap_sort(arr)` | `Array(Int32)? → Array(Int32)?` | Tiempo: $O(n \log n)$ peor / worst · Espacio aux.: $O(1)$ | In-place sobre max-heap plano implícito; `heap_build` en $O(n)$ y extracciones con `sift_down_impl` iterativo / In-place over implicit flat max-heap; $O(n)$ `heap_build` and iterative `sift_down_impl` extractions |
| `EfficientSort.red_black_tree_sort(arr)` | `Array(Int32)? → Array(Int32)?` | Tiempo: $O(n \log(d + 1))$ inserción + $\Theta(n)$ emisión = $O(n \log n)$ peor / worst · Espacio aux.: $O(d)$ nodos vivos + $O(n)$ salida / live nodes + output | No muta `arr`; devuelve nuevo `Array(Int32)`; LLRB 2-3 con contador `count` por clave distinta $d$ / Preserves `arr`; returns new `Array(Int32)`; LLRB 2-3 with per-key `count` for $d$ distinct keys |
| `EfficientSort.heap_build(arr)` | `Array(Int32) → Array(Int32)?` | Tiempo: $O(n)$ · Espacio aux.: $O(1)$ | Superficie de prueba (Vía B): construye max-heap in-place bottom-up / Test surface (Path B): builds max-heap in-place bottom-up |
| `EfficientSort.sift_down(arr, n, root)` | `(Array(Int32), Int32, Int32) → Array(Int32)?` | Tiempo: $O(\log n)$ · Espacio aux.: $O(1)$ | Superficie de prueba (Vía B): valida `0 <= root < n <= arr.size`; devuelve `nil` sin mutar si es inválido / Test surface (Path B): validates bounds; returns `nil` without mutating if invalid |
| `EfficientSort.rb_empty` / `rb_insert` / `rb_to_sequence` | `() → RedBlackTree` / `(RedBlackTree, Int32) → RedBlackNode` / `RedBlackTree → Array(Int32)` | `rb_empty`: $O(1)$ · `rb_insert`: $O(\log(d + 1))$ · `rb_to_sequence`: $\Theta(n)$ | Superficie de prueba (Vía B): `rb_insert` pinta la raíz de negro; `rb_to_sequence` emite in-order con repeticiones / Test surface (Path B): `rb_insert` blackens root; `rb_to_sequence` emits in-order with counts |

### Fundamento teórico y ejemplos razonados / Theoretical foundation & worked examples

#### 1. `quick_sort` (Hoare con pivote central / Hoare with middle pivot)

- **ES:** **Idea:** separar antes de ordenar eligiendo un pivote (`arr[low + (high - low) // 2]`) y particionando el rango `[low, high]` sin necesitar fusión posterior. **Pasos e invariante:** `partition` mantiene `arr[low..i-1] <= pivot` y `arr[j+1..high] >= pivot`; avanza `i` hacia la derecha mientras `arr[i] < pivot` (tope `i < high`) y `j` hacia la izquierda mientras `arr[j] > pivot` (tope `j > low`), intercambiando pares mal ubicados y avanzando ambos índices incluso ante igualdad para evitar bucles infinitos con duplicados. Al cruzarse (`i >= j`), devuelve `j` (`low <= j < high`), de modo que todo el prefijo `[low, j]` es `<=` todo el sufijo `[j + 1, high]`. **Terminación y coste:** cada subproblema es estrictamente menor y `quick_help` recurre solo sobre la partición más corta e itera sobre la más larga, garantizando pila $O(\log n)$ en el peor caso, tiempo $O(n \log n)$ promedio y $O(n^2)$ peor caso.
  - *Ejemplo (`[2, 3, 1]`):* `low = 0, high = 2`, `pivot = arr[1] = 3`. `i` se detiene en `1` (`3 >= 3`), `j` en `2` (`1 <= 3`); se intercambian → `[2, 1, 3]`, `i = 2, j = 1`. Como `i >= j`, `partition` devuelve `j = 1`. El lado derecho `[2, 2]` tiene longitud 1 (termina) y el izquierdo `[0, 1]` (`[2, 1]`) se particiona con `pivot = 2` → `[1, 2, 3]`.
- **EN:** **Idea:** separate before sorting by picking a middle pivot (`arr[low + (high - low) // 2]`) and partitioning `[low, high]` with no merge step needed. **Steps & invariant:** `partition` maintains `arr[low..i-1] <= pivot` and `arr[j+1..high] >= pivot`; it scans `i` right while `arr[i] < pivot` (bounded by `i < high`) and `j` left while `arr[j] > pivot` (bounded by `j > low`), swaps misplaced pairs, and advances both indices even on equal keys so duplicates cannot stall. When `i >= j`, it returns `j` (`low <= j < high`), ensuring every element in `[low, j]` is `<=` every element in `[j + 1, high]`. **Termination & cost:** subproblems shrink strictly and `quick_help` recurses only on the smaller partition while looping on the larger one, bounding stack depth to $O(\log n)$ worst case, with $O(n \log n)$ average and $O(n^2)$ worst-case time.
  - *Example (`[2, 3, 1]`):* `low = 0, high = 2`, `pivot = arr[1] = 3`. `i` stops at `1`, `j` at `2`; swap gives `[2, 1, 3]`, `i = 2, j = 1`. Since `i >= j`, `partition` returns `1`. Right side `[2, 2]` is size 1 (done), and left side `[0, 1]` (`[2, 1]`) partitions with `pivot = 2` → `[1, 2, 3]`.

#### 2. `merge_sort` (Top-down con buffer único / Top-down with single buffer)

- **ES:** **Idea:** dividir por tamaño hasta subarreglos unitarios (trivialmente ordenados) y combinar mitades ya ordenadas. **Pasos e invariante:** `merge_sort` duplica `arr` una sola vez en `result` y reserva `buf` de tamaño $n$. `merge_help` divide `[low, high]` en `mid = low + (high - low) // 2` y ordena ambas mitades. `merge_runs` mantiene que los elementos ya escritos en `buf[low..k-1]` están ordenados y conservan la multiplicidad de lo consumido de `arr[low..i-1]` y `arr[mid+1..j-1]`; al elegir `arr[i] <= arr[j]` en empate se preserva la estabilidad. **Terminación y coste:** los intervalos se reducen a la mitad hasta `low >= high` en $\lceil \log_2 n \rceil$ niveles; cada nivel recorre $O(n)$ elementos en `merge_runs`, dando tiempo $O(n \log n)$ en todos los casos y espacio auxiliar $O(n)$ (`buf`) + $O(\log n)$ de pila.
  - *Ejemplo (`[4, 1, 3, 2]`):* se divide en `[4, 1]` → `[1, 4]` y `[3, 2]` → `[2, 3]`; `merge_runs` compara cabezas (`1 < 2`, `4 > 2`, `4 > 3`, resta `4`), escribe `[1, 2, 3, 4]` en `buf` y lo copia a `result`, dejando intacto el arreglo de entrada.
- **EN:** **Idea:** split by size down to singleton subarrays (trivially sorted) and merge already-sorted halves. **Steps & invariant:** `merge_sort` duplicates `arr` once into `result` and allocates a single size-$n$ `buf`. `merge_help` splits `[low, high]` at `mid = low + (high - low) // 2` and sorts both halves. `merge_runs` preserves that `buf[low..k-1]` is sorted and matches the multiset consumed from `arr[low..i-1]` and `arr[mid+1..j-1]`; choosing `arr[i] <= arr[j]` on ties preserves stability. **Termination & cost:** intervals halve down to `low >= high` in $\lceil \log_2 n \rceil$ levels; each level processes $O(n)$ items in `merge_runs`, yielding $O(n \log n)$ time in all cases and $O(n)$ (`buf`) + $O(\log n)$ stack auxiliary space.
  - *Example (`[4, 1, 3, 2]`):* splits into `[4, 1]` → `[1, 4]` and `[3, 2]` → `[2, 3]`; `merge_runs` compares heads (`1 < 2`, `4 > 2`, `4 > 3`, remaining `4`), writes `[1, 2, 3, 4]` into `buf`, and copies back into `result`, leaving the input untouched.

#### 3. `heap_sort` (Max-heap plano implícito / Implicit flat max-heap)

- **ES:** **Idea:** mantener un árbol binario completo implícito en `arr` donde cada padre es `>=` que sus hijos (`2i + 1` y `2i + 2`), de modo que `arr[0]` siempre es el máximo activo. **Pasos e invariante:** primero `heap_build` aplica `sift_down_impl` desde el último padre (`n // 2 - 1`) hasta `0` para construir el max-heap en $O(n)$. Luego, en cada extracción `end_index` de `n - 1` a `1`, intercambia `arr[0]` con `arr[end_index]` y restaura el prefijo `[0, end_index)` con `sift_down_impl(arr, end_index, 0)`, manteniendo la invariante «prefijo heap, sufijo ordenado y todo valor del prefijo `<=` todo valor del sufijo». **Terminación y coste:** `sift_down_impl` desciende por el hijo mayor y se detiene al llegar a una hoja o cuando `arr[cur] >= arr[largest]` (máximo $\lfloor \log_2 n \rfloor$ pasos), dando tiempo $O(n \log n)$ peor caso y espacio auxiliar $O(1)$.
  - *Ejemplo (`[2, 1, 3]`):* `heap_build` parte de `i = 0` (`n // 2 - 1`), intercambia `2` con su hijo derecho `3` → `[3, 1, 2]`. Extracción 1: intercambia `3` y `2` → `[2, 1 | 3]`, `sift_down_impl(arr, 2, 0)` mantiene `2 >= 1`. Extracción 2: intercambia `2` y `1` → `[1 | 2, 3]`, terminado.
- **EN:** **Idea:** maintain an implicit complete binary tree in `arr` where each parent is `>=` its children (`2i + 1` and `2i + 2`), ensuring `arr[0]` is always the active maximum. **Steps & invariant:** `heap_build` first runs `sift_down_impl` from the last parent (`n // 2 - 1`) down to `0` in $O(n)$. Then each extraction for `end_index` from `n - 1` down to `1` swaps `arr[0]` with `arr[end_index]` and restores `[0, end_index)` via `sift_down_impl(arr, end_index, 0)`, preserving the invariant "heap prefix, sorted suffix, every prefix value `<=` every suffix value". **Termination & cost:** `sift_down_impl` descends through the larger child and stops at a leaf or when `arr[cur] >= arr[largest]` (at most $\lfloor \log_2 n \rfloor$ steps), giving $O(n \log n)$ worst-case time and $O(1)$ auxiliary space.
  - *Example (`[2, 1, 3]`):* `heap_build` starts at `i = 0`, swaps `2` with right child `3` → `[3, 1, 2]`. Extraction 1: swaps `3` and `2` → `[2, 1 | 3]`, `sift_down_impl(arr, 2, 0)` keeps `2 >= 1`. Extraction 2: swaps `2` and `1` → `[1 | 2, 3]`, done.

#### 4. `red_black_tree_sort` (LLRB 2-3 con contador / Counted LLRB 2-3)

- **ES:** **Idea:** insertar cada entero en un árbol binario de búsqueda balanceado (LLRB 2-3) que agrupa duplicados mediante `count` en un mismo `RedBlackNode` y luego recorrerlo in-order. **Pasos e invariante:** `llrb_insert` desciende por orden estricto (`<` izquierda, `>` derecha) o incrementa `count` si `key == n.key`. Al regresar, aplica en orden las tres reparaciones locales (`rotate_left` si el hijo derecho es rojo y el izquierdo negro, `rotate_right` si hay dos rojos izquierdos seguidos, `flip_colors` si ambos hijos son rojos) y `rb_insert` ennegrece la raíz. Esto conserva orden ABB estricto, ausencia de enlaces rojos derechos o rojo-rojo consecutivos e igual altura negra en todos los caminos. **Terminación y coste:** la altura está acotada por $2 \log_2(d + 1)$, por lo que insertar $n$ elementos cuesta $O(n \log(d + 1))$ y emitir in-order en `append_in_order` cuesta $\Theta(n)$, con $O(d)$ nodos vivos en memoria.
  - *Ejemplo (`[1, 2, 3, 2]`):* insertar `1` da raíz negra `1`; insertar `2` crea hijo derecho rojo `2`, `rotate_left` lo normaliza a raíz negra `2` con hijo izquierdo rojo `1`; insertar `3` añade hijo derecho rojo `3` y `flip_colors` divide el nodo 4, dejando raíz negra `2` con hijos negros `1` y `3`; insertar `2` incrementa `count` de la raíz a `2`. `rb_to_sequence` emite `[1, 2, 2, 3]`.
- **EN:** **Idea:** insert each integer into a balanced binary search tree (LLRB 2-3) that aggregates duplicates via `count` on each `RedBlackNode`, then emit in-order. **Steps & invariant:** `llrb_insert` descends by strict key order (`<` left, `>` right) or increments `count` on equality. On unwind, it applies the three local repairs in order (`rotate_left` on red right with black left, `rotate_right` on two consecutive left reds, `flip_colors` when both children are red), and `rb_insert` blackens the root. This preserves strict BST order, no right-leaning red links, no consecutive reds, and equal black height across all paths. **Termination & cost:** height is bounded by $2 \log_2(d + 1)$, so inserting $n$ values takes $O(n \log(d + 1))$ and `append_in_order` takes $\Theta(n)$, keeping $O(d)$ live nodes in memory.
  - *Example (`[1, 2, 3, 2]`):* inserting `1` yields black root `1`; inserting `2` adds red right child `2` and `rotate_left` normalizes to black root `2` with red left child `1`; inserting `3` adds red right child `3` and `flip_colors` splits, leaving black root `2` with black children `1` and `3`; inserting `2` increments root `count` to `2`. `rb_to_sequence` emits `[1, 2, 2, 3]`.

---

## 🧩 Decisiones de diseño / Design decisions

| Decisión / Decision | Alternativa considerada / Alternative | Razón / Reason |
|---|---|---|
| Buffer auxiliar único `buf` preasignado en `merge_sort` | Crear subarreglos con `slice` en cada llamada recursiva | Evita asignaciones repetidas en el heap ($O(n \log n)$ asignaciones acumuladas → $O(n)$ única) manteniendo la recursión top-down y la estabilidad |
| Reconstrucción persistente de `RedBlackNode` en rotaciones, `flip_colors` e inserción | Mutar campos `@left`, `@right`, `@color` y `@count` in-place | Simplifica el razonamiento sobre enlaces sin aliasing accidental y permite que `RedBlackNode` exponga únicamente `getter` de solo lectura hacia `spec/` |
| Exponer superficie mínima de prueba (Vía B: `heap_build`, `sift_down`, `RedBlackTree`, `RedBlackNode` getters, `rb_*`) | Ocultar todo tras un único método booleano `is_valid` en `src/` | Permite que `spec/efficient_sort_spec.cr` verifique independientemente las invariantes de heap y LLRB tras cada paso, cumpliendo la especificación |
| Tipo unión `Array(Int32)?` para modelar `absent` con `nil` | Envoltorio `Option` o centinela numérico | Crystal distingue nativamente `Nil` de `Array(Int32)` vacío (`[] of Int32`) en tiempo de compilación, evitando envoltorios innecesarios en Fase 1 |

---

## 🔀 Adaptaciones idiomáticas / Idiomatic adaptations

| Especificación / Specification | Adaptación / Adaptation | Justificación / Justification |
|---|---|---|
| `absent` como ausencia conceptual | Tipo unión anulable `Array(Int32)?` (`Array(Int32) | Nil`) devolviendo `nil` | Crystal tipa estáticamente la nulabilidad sin necesidad de `Option`/`Maybe`, manteniendo `nil` distinto de `[] of Int32`, `[0]` y `[-1]` |
| `merge_sort` con `slice` y `merge` | Copia inicial `arr.dup` + `merge_help` sobre un único buffer `buf` de tamaño $n$ | Conserva la semántica no mutante y estable del algoritmo evitando asignaciones por nivel recursivo |
| `sift_down(arr, n, root)` | Validación explícita `n <= 0 || n > arr.size || root < 0 || root >= n` devolviendo `nil` sin mutar | En Crystal los índices negativos en `Array` indexan desde el final; la guarda impide accesos válidos pero fuera del contrato |
| `Node` del rojo-negro | Clase `RedBlackNode` con `getter` inmutables y `RedBlackTree` con `property root : RedBlackNode?` | Crystal no tiene `friend` como C++; `RedBlackTree` expone `root` para que `rb_insert` a nivel de módulo actualice la raíz tras reconstruir el camino |
| Layout `test/` + `run_tests.ext` | Pruebas en `spec/efficient_sort_spec.cr` ejecutadas con `crystal spec` | Convención estándar del toolchain de Crystal |

---

## 🚨 Indicadores de fallo / Failure indicators

| Operación / Operation | Situación de fallo / Failure situation | Indicador / Indicator | Ejemplo / Example |
|---|---|---|---|
| `EfficientSort.quick_sort(arr)` | Entrada ausente (`nil`) | `nil` | `EfficientSort.quick_sort(nil)` → `nil` |
| `EfficientSort.merge_sort(arr)` | Entrada ausente (`nil`) | `nil` | `EfficientSort.merge_sort(nil)` → `nil` |
| `EfficientSort.heap_sort(arr)` | Entrada ausente (`nil`) | `nil` | `EfficientSort.heap_sort(nil)` → `nil` |
| `EfficientSort.red_black_tree_sort(arr)` | Entrada ausente (`nil`) | `nil` | `EfficientSort.red_black_tree_sort(nil)` → `nil` |
| `EfficientSort.sift_down(arr, n, root)` | Límites inválidos (`n <= 0`, `n > arr.size`, `root < 0` o `root >= n`) | `nil` (sin mutar `arr`) | `EfficientSort.sift_down([3, 1, 2], 4, 0)` → `nil` |
| Distinción `absent` vs presente vacío / cero / negativo | Entrada `[] of Int32`, `[0]`, `[-1]` frente a `nil` | Devuelve arreglo ordenado presente | `EfficientSort.quick_sort([] of Int32)` → `[] of Int32` |

---

## ✅ Cobertura de pruebas / Test coverage

**ES:** Organización verificada en `spec/efficient_sort_spec.cr` (`crystal spec`, 59 ejemplos en total):
- `SORTERS` (`quick_sort`, `merge_sort`, `heap_sort`, `red_black_tree_sort`) → 10 casos de ordenamiento + 1 caso de ausencia/vacío/cero/negativo × 4 algoritmos = **44 ejemplos** (cada ejemplo comprueba resultado, frecuencias e identidad o independencia de contenedor mediante `same?`).
- `"heap invariants"` (`heap_build` + extracciones con `sift_down` para 7 secuencias pares/impares/vacía/duplicados) → **7 ejemplos**.
- `"heap steps reject invalid arguments"` (`sift_down` con `n = 0`, `n > size`, `root >= n`, `root < 0`, `n < 0`) → **1 ejemplo**.
- `"red-black invariants after each insertion"` (`rb_empty`, `rb_insert`, `rb_to_sequence`, `check_tree` y `check_node` tras cada inserción para 6 secuencias LLRB + árbol vacío) → **7 ejemplos**.

**EN:** Verified organization in `spec/efficient_sort_spec.cr` (`crystal spec`, 59 examples total):
- `SORTERS` (`quick_sort`, `merge_sort`, `heap_sort`, `red_black_tree_sort`) → 10 sorting cases + 1 absent/empty/zero/negative case × 4 algorithms = **44 examples** (each checking output, frequencies, and container identity or independence via `same?`).
- `"heap invariants"` (`heap_build` + `sift_down` extractions across 7 even/odd/empty/duplicate inputs) → **7 examples**.
- `"heap steps reject invalid arguments"` (`sift_down` with `n = 0`, `n > size`, `root >= n`, `root < 0`, `n < 0`) → **1 example**.
- `"red-black invariants after each insertion"` (`rb_empty`, `rb_insert`, `rb_to_sequence`, `check_tree`, and `check_node` after every insertion for 6 LLRB cases + empty tree) → **7 examples**.

| Caso de la especificación / Specification case | Cubierto / Covered | Prueba / Test | Notas / Notes |
|---|---|:--:|---|
| Secuencia desordenada `[12, 11, 13, 5, 6, 7]` | Sí | `spec/efficient_sort_spec.cr:14` (`spec/efficient_sort_spec.cr:74-88`) | Ejecutado sobre los 4 algoritmos; verifica orden, frecuencias e identidad/copia |
| Secuencia con duplicados `[4, 10, 3, 5, 1, 4]` | Sí | `spec/efficient_sort_spec.cr:15` (`spec/efficient_sort_spec.cr:74-88`) | Conserva multiplicidad en los 4 algoritmos |
| Todos iguales `[5, 5, 5]` | Sí | `spec/efficient_sort_spec.cr:16` (`spec/efficient_sort_spec.cr:74-88`) | Verifica partición Hoare y contador LLRB |
| Ascendente `[1, 2, 3, 4, 5]` | Sí | `spec/efficient_sort_spec.cr:17` (`spec/efficient_sort_spec.cr:74-88`) | Verifica caso ya ordenado |
| Ordenada inversamente `[9, 8, 7, 6, 5, 4]` | Sí | `spec/efficient_sort_spec.cr:18` (`spec/efficient_sort_spec.cr:74-88`) | Verifica caso inverso |
| Tamaño impar y par `[3, 1, 2]` y `[4, 2, 1, 3]` | Sí | `spec/efficient_sort_spec.cr:19` (`spec/efficient_sort_spec.cr:74-88`) | Cubre nodos internos del heap con solo hijo izquierdo |
| Secuencia con negativos `[0, -5, 7, -2, 3]` | Sí | `spec/efficient_sort_spec.cr:20` (`spec/efficient_sort_spec.cr:74-88`) | Orden entero con negativos y cero |
| Dos elementos `[2, 1]`, `[1, 2]`, `[1, 1]` | Sí | `spec/efficient_sort_spec.cr:21` (`spec/efficient_sort_spec.cr:74-88`) | Tres subcasos de tamaño 2 |
| Negativos repetidos `[-1, 0, -1]` | Sí | `spec/efficient_sort_spec.cr:22` (`spec/efficient_sort_spec.cr:74-88`) | Duplicados negativos |
| Un solo elemento y vacía `[1]` y `[]` | Sí | `spec/efficient_sort_spec.cr:23` (`spec/efficient_sort_spec.cr:74-88`) | Incluye verificación de nuevo contenedor en `merge_sort` y `red_black_tree_sort` |
| Entrada ausente (`nil`) distinta de `[]`, `[0]`, `[-1]` | Sí | `spec/efficient_sort_spec.cr:90-95` | 4 ejemplos (uno por algoritmo) |
| Invariantes de heap tras `heap_build` y cada extracción | Sí | `spec/efficient_sort_spec.cr:99-121` | 7 ejemplos; verifica `padre >= hijos`, sufijo ordenado y `prefijo <= sufijo` |
| Rechazo de argumentos inválidos en `sift_down` | Sí | `spec/efficient_sort_spec.cr:123-135` | 1 ejemplo; verifica retorno `nil` y ausencia de mutación |
| Invariantes LLRB tras cada inserción + árbol vacío | Sí | `spec/efficient_sort_spec.cr:137-159` | 7 ejemplos; verifica orden ABB estricto, raíz negra, sin rojo-rojo, sin enlace rojo derecho, igual altura negra y suma de `count` |

---

## ⚠️ Limitaciones conocidas / Known limitations

| Limitación / Limitation | Impacto / Impact | Alternativa o plan / Workaround or plan |
|---|---|---|
| Dominio tipado a `Int32` | No ordena enteros fuera de 32 bits con signo ni tipos genéricos | Suficiente para el contrato de enteros de Fase 1; la generalización con genéricos o comparadores corresponde a fases posteriores |
| Pivote central determinista en `quick_sort` | Existen entradas adversarias que alcanzan $O(n^2)$ comparaciones | La pila sigue acotada en $O(\log n)$ al recurrir sobre la partición menor; pivotes aleatorios o introsort quedan fuera del alcance del módulo |

---

## 📝 Notas de implementación / Implementation Notes

- **Propiedad y copias / Ownership & copies:** `quick_sort` y `heap_sort` mutan el `Array(Int32)` recibido y devuelven la misma referencia (`actual.not_nil!.same?(input) == true`). `merge_sort` y `red_black_tree_sort` no mutan la entrada y devuelven una nueva instancia (`same?(input) == false`), incluso para `[] of Int32` y `[1]`.
- **Recursión y pila / Recursion & stack:** Crystal no garantiza TCO general; por ello `quick_help` recurre únicamente sobre el subrango menor e itera con `while` sobre el mayor ($O(\log n)$ de pila), `merge_help` tiene profundidad $\lceil \log_2 n \rceil$, `sift_down_impl` es puramente iterativo ($O(1)$ de pila) y `llrb_insert` tiene profundidad acotada por $2 \log_2(d + 1)$.
- **Memoria y GC / Memory & GC:** Los `RedBlackNode` reconstruidos durante las rotaciones y cambios de color dejan de estar referenciados y son recolectados automáticamente por el GC de Crystal (Boehm GC), manteniendo $O(d)$ nodos vivos en el árbol.
- **Índices negativos en Crystal / Negative indices in Crystal:** Dado que `arr[-1]` accede al último elemento en Crystal, `sift_down` y `sift_down_impl` validan `root < 0` explícitamente antes de indexar.

**ES:** Este proyecto también está implementado en otros lenguajes. Explora el [repositorio principal](https://github.com/yorche3/programming_languages) para consultar las demás versiones.

**EN:** This project is also implemented in other languages. Explore the [main repository](https://github.com/yorche3/programming_languages) to see the other versions.

---

## 🔍 Checklist de validación / Validation checklist

- [x] **ES:** La suite nativa se ejecutó y su salida real está copiada en este README. / **EN:** The native suite ran and its real output is copied in this README.
- [x] **ES:** _Algoritmos y operaciones_ incluye explicación teórica (idea, invariantes, terminación, coste) y ejemplo razonado cuando el módulo pertenece a Core. / **EN:** _Algorithms & Operations_ includes theoretical explanation (idea, invariants, termination, cost) and a worked example for Core modules.
- [x] **ES:** No hay rutas absolutas del autor, credenciales ni salidas inventadas. / **EN:** No author absolute paths, credentials, or invented outputs.
- [x] **ES:** Los enlaces relativos resuelven dentro del repositorio y el documento es bilingüe. / **EN:** Relative links resolve inside the repository and the document is bilingual.
- [x] **ES:** Ninguna sección repite en bloque lo que ya dice la especificación. / **EN:** No section copies the specification verbatim.

---

## 📚 Referencias / References

| Tipo / Kind | Referencia / Reference |
|---|---|
| Especificación / Specification | [`08_Efficient_Sort.md`](../../../../docs/core/algorithms/08_Efficient_Sort.md) |
| Guía por familias / Family guide | [`implementations/08_Efficient_Sort.md`](../../../../docs/implementations/08_Efficient_Sort.md) |
| Primera base del lenguaje / First language reference | `data_structures_basics` — [`crystal/core/algorithms/data_structures_basics/`](../data_structures_basics/README.md) |
| Segunda base del lenguaje / Second language reference | `numbers` — [`crystal/core/foundations/numbers/`](../../foundations/numbers/README.md) |
| Guía de inicialización / Initialisation guide | [`core/00_Project_Initialization_Guide.md`](../../../../docs/core/00_Project_Initialization_Guide.md) |
| Adaptaciones idiomáticas / Idiomatic adaptations | [`AGENT_Template.md`](../../../../docs/AGENT_Template.md) |
| Validación de la documentación / Documentation validation | [`WORKFLOW.md`](../../../../docs/WORKFLOW.md) |
| Documentación oficial del lenguaje / Language official docs | [crystal-lang.org/reference](https://crystal-lang.org/reference/) |

---

*[← Volver a Algorithms Pure](../README.md) | [↑ Volver a Core](../../README.md)*

*🌐 [github.com/yorche3/programming_languages](https://github.com/yorche3/programming_languages) · [GitHub Pages](https://yorche3.github.io/programming_languages/)*

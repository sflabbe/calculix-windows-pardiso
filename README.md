# CalculiX nativo para Windows con Intel oneMKL PARDISO

Tutorial reproducible para compilar **CalculiX/ccx como ejecutable nativo de Windows (UCRT64)**, con:

- Intel oneMKL PARDISO como solver directo sparse;
- Intel oneTBB para el paralelismo interno de PARDISO;
- OpenMP de GCC (`libgomp`) para ensamblaje, tensiones y otras rutinas de CalculiX;
- ARPACK + OpenBLAS;
- ejecutable sin dependencia de `msys-2.0.dll` ni Cygwin;
- launcher y empaquetado portable para usarlo desde PowerShell, Python o cualquier pre/postprocesador.

> Estado probado: **2 de agosto de 2026**. El build fue validado con CalculiX commit `d35c3174ec650be3a211d53faa7664d889b6e0f4`, GCC/GFortran 16.1.0 UCRT64 e Intel oneAPI 2026.1.

## Resultado comprobado

Caso no lineal real:

- 138 290 nodos;
- 44 404 ecuaciones;
- 2 581 188 términos no nulos en la triangular inferior;
- material elastoplástico;
- 15 incrementos y aproximadamente 45 factorizaciones.

| Solver | Hilos | Tiempo |
|---|---:|---:|
| SPOOLES, CalculiX 2.13 | 8 | 47.96–48.76 s |
| oneMKL PARDISO + TBB | 8 | 17.34 s |

Speedup observado: aproximadamente **2.8×**. Esto es un ejemplo, no una garantía universal.

---

## 0. Qué se instala

Necesitas Windows 10/11 x64 y permisos de administrador para instalar software.

1. **MSYS2 UCRT64**: GCC, GFortran, Make, Git y las bibliotecas MinGW.
2. **Intel oneAPI Toolkit**: al menos oneMKL y oneTBB.
3. **Este repositorio**: Makefile, parche, scripts, smoke test y launchers.
4. **CalculiX**: el script clona el source oficial y fija el commit probado.

Fuentes oficiales:

- MSYS2: https://www.msys2.org/
- Intel oneAPI para Windows: https://www.intel.com/content/www/us/en/docs/oneapi-toolkit/installation-guide-windows/latest/overview.html
- CalculiX: https://github.com/Dhondtguido/CalculiX
- Chocolatey: https://docs.chocolatey.org/en-us/choco/setup/

---

# Instalación paso a paso

## 1. Instalar MSYS2

También puedes ejecutar el asistente parcial desde PowerShell como Administrador:

```powershell
powershell -ExecutionPolicy Bypass -File scripts\bootstrap-windows.ps1
```

Este instala MSYS2 y GitHub CLI; Intel oneAPI se instala desde el instalador oficial.


### Opción A: Chocolatey

Abre **PowerShell como Administrador**.

Si no tienes Chocolatey, instálalo siguiendo la página oficial:

https://docs.chocolatey.org/en-us/choco/setup/

Después:

```powershell
choco install msys2 -y
```

En una instalación Chocolatey típica, MSYS2 queda en:

```text
C:\tools\msys64
```

### Opción B: instalador oficial

Descarga MSYS2 desde:

https://www.msys2.org/

La ruta predeterminada suele ser:

```text
C:\msys64
```

> En el resto del tutorial, usa tu ruta real. No mezcles `C:\tools\msys64` con `C:\msys64`.

## 2. Abrir la shell correcta

Abre **MSYS2 UCRT64**, no “MSYS”, no “MINGW32” y no “CLANG64”.

El prompt debe contener algo parecido a:

```text
UCRT64 ~
```

Comprueba:

```bash
echo "$MSYSTEM"
which gcc
which gfortran
```

Resultado esperado:

```text
UCRT64
/ucrt64/bin/gcc
/ucrt64/bin/gfortran
```

## 3. Actualizar MSYS2

En UCRT64:

```bash
pacman -Syu
```

Si te pide cerrar la terminal, ciérrala, abre otra vez **MSYS2 UCRT64** y repite:

```bash
pacman -Syu
```

## 4. Instalar paquetes UCRT64

Desde la raíz de este repositorio:

```bash
bash scripts/install-msys2-packages.sh
```

Equivale a instalar:

```bash
pacman -S --needed \
  base-devel \
  git \
  perl \
  mingw-w64-ucrt-x86_64-toolchain \
  mingw-w64-ucrt-x86_64-openblas \
  mingw-w64-ucrt-x86_64-arpack \
  mingw-w64-ucrt-x86_64-winpthreads \
  mingw-w64-ucrt-x86_64-ntldd
```

## 5. Instalar Intel oneAPI

Instala Intel oneAPI para Windows desde:

https://www.intel.com/content/www/us/en/docs/oneapi-toolkit/installation-guide-windows/latest/install-intel-oneapi-toolkit.html

Componentes mínimos:

- Intel oneAPI Math Kernel Library (**oneMKL**);
- Intel oneAPI Threading Building Blocks (**oneTBB**).

En oneAPI 2026.1, las rutas típicas son:

```text
C:\Program Files (x86)\Intel\oneAPI\mkl\latest
C:\Program Files (x86)\Intel\oneAPI\tbb\latest
```

Comprueba desde UCRT64:

```bash
export MKLROOT='/c/Program Files (x86)/Intel/oneAPI/mkl/latest'

test -f "$MKLROOT/include/mkl.h" && echo "mkl.h OK"
test -f "$MKLROOT/lib/mkl_rt.lib" && echo "mkl_rt.lib OK"
test -f "$MKLROOT/bin/mkl_rt.3.dll" && echo "mkl_rt.3.dll OK"
```

## 6. Clonar este repositorio

```bash
git clone https://github.com/sflabbe/calculix-windows-pardiso.git
cd calculix-windows-pardiso
```

Si todavía no fue publicado en GitHub, descomprime el ZIP y entra a la carpeta.

## 7. Verificar el entorno

```bash
export MKLROOT='/c/Program Files (x86)/Intel/oneAPI/mkl/latest'
bash scripts/check-environment.sh
```

No sigas si aparece un `MISSING`.

## 8. Compilar

```bash
export MKLROOT='/c/Program Files (x86)/Intel/oneAPI/mkl/latest'
bash scripts/build-calculix-pardiso.sh
```

El script:

1. clona `Dhondtguido/CalculiX`;
2. hace checkout del commit probado;
3. elimina un include OpenMP muerto en `src/inclusion.f`;
4. instala `Makefile.ucrt-pardiso`;
5. compila con GCC/GFortran;
6. valida DLL directas y símbolos PARDISO.

Salida esperada:

```text
build/CalculiX/src/ccx_pardiso.exe
```

> El checkout puede advertir sobre `sensitivity_I.dat.ref` y `sensitivity_i.dat.ref` en un filesystem case-insensitive. Afecta dos referencias de test, no el ejecutable.

## 9. Ejecutar el smoke test

```bash
bash scripts/smoke-test.sh
```

Debe aparecer:

```text
Factoring the system of equations using the symmetric pardiso solver
number of threads = 8
Job finished
```

## 10. Generar una carpeta portable

```bash
bash scripts/package-runtime.sh
```

Se crea:

```text
dist/ccx-pardiso-windows/
```

Incluye el ejecutable, launcher y DLL necesarias encontradas localmente. El directorio `dist/` está ignorado por Git para no redistribuir binarios de terceros accidentalmente.

## 11. Usarlo desde PowerShell

Copia `dist/ccx-pardiso-windows` donde quieras y ejecuta:

```powershell
.\ccx-pardiso-tbb.cmd -i .\modelo
```

CalculiX espera el **basename sin `.inp`**:

```powershell
# Correcto
.\ccx-pardiso-tbb.cmd -i .\Nachweis_pr8

# Incorrecto: intentará abrir Nachweis_pr8.inp.inp
.\ccx-pardiso-tbb.cmd -i .\Nachweis_pr8.inp
```

El input debe seleccionar PARDISO:

```text
*STEP
*STATIC, SOLVER=PARDISO
...
*END STEP
```

---

# Por qué se usa TBB

El ejecutable de CalculiX está compilado con GCC OpenMP y carga `libgomp-1.dll`.

La biblioteca dinámica `mkl_rt.3.dll` selecciona una capa de threading al ejecutar la primera operación real. La capa Intel OpenMP puede chocar con `libgomp` en este build. El síntoma observado fue:

```text
Static analysis was selected
exit=127
```

La solución estable fue:

```text
MKL_THREADING_LAYER=TBB
```

Arquitectura final:

```text
CalculiX assembly/results  -> GCC OpenMP / libgomp
PARDISO factorization      -> Intel oneMKL / oneTBB
```

También funciona en modo seguro secuencial:

```powershell
$env:MKL_THREADING_LAYER = 'SEQUENTIAL'
$env:OMP_NUM_THREADS = '1'
$env:MKL_NUM_THREADS = '1'
$env:CCX_NPROC_EQUATION_SOLVER = '1'
```

Más detalles en [docs/TROUBLESHOOTING.md](docs/TROUBLESHOOTING.md). La explicación de flags está en [docs/BUILD_FLAGS.md](docs/BUILD_FLAGS.md).

---

# Variables de entorno útiles

| Variable | Función |
|---|---|
| `OMP_NUM_THREADS` | Hilos OpenMP generales de CalculiX |
| `CCX_NPROC_EQUATION_SOLVER` | Hilos solicitados al solver |
| `CCX_NPROC_STIFFNESS` | Hilos para contribuciones de rigidez |
| `CCX_NPROC_RESULTS` | Hilos para cálculo de resultados/tensiones |
| `MKL_THREADING_LAYER` | `TBB` o `SEQUENTIAL` en este build |
| `MKL_VERBOSE` | Diagnóstico verbose de oneMKL |
| `CALCULIX_REF` | Commit/tag que compilará el script |
| `JOBS` | Procesos paralelos usados por Make |

Ejemplo:

```bash
export OMP_NUM_THREADS=8
export CCX_NPROC_EQUATION_SOLVER=8
export CCX_NPROC_STIFFNESS=8
export CCX_NPROC_RESULTS=8
```

---

# Verificaciones rápidas

## Versión

```bash
build/CalculiX/src/ccx_pardiso.exe -v
echo $?
```

`-v` imprime la versión y devuelve **201 intencionalmente** porque `stop.f` llama a `exit(201)`. No es un crash.

## DLL directas

```bash
objdump -p build/CalculiX/src/ccx_pardiso.exe | grep 'DLL Name'
```

No debe aparecer:

```text
msys-2.0.dll
cygwin1.dll
```

## Dependencias resueltas

```bash
ntldd build/CalculiX/src/ccx_pardiso.exe
```

## Strings PARDISO

```bash
strings build/CalculiX/src/ccx_pardiso.exe | grep -i 'pardiso solver'
```

---

# Publicar tu fork/repo

Con GitHub CLI instalado y autenticado:

```powershell
gh repo create calculix-windows-pardiso --public --source . --remote origin --push
```

O ejecuta:

```powershell
powershell -ExecutionPolicy Bypass -File scripts\publish-github.ps1
```

---

# Licencias y redistribución

Este repositorio contiene solo scripts, documentación, ejemplos y configuración de build.

- CalculiX mantiene su propia licencia GPL.
- Intel oneMKL/oneTBB mantienen sus propias licencias.
- MSYS2 y sus paquetes mantienen sus propias licencias.
- No se incluyen fuentes de CalculiX ni DLL de Intel en Git.
- Los scripts de este repositorio se publican bajo licencia MIT.

Antes de redistribuir una carpeta `dist/`, revisa las licencias de runtime aplicables a tu uso.
#   c a l c u l i x - w i n d o w s - p a r d i s o  
 
# Troubleshooting

## `cannot open file modelo.inp.inp`

CalculiX espera el basename sin extensión.

```powershell
# Bien
ccx-pardiso-tbb.cmd -i .\modelo

# Mal
ccx-pardiso-tbb.cmd -i .\modelo.inp
```

## `exit=201` al ejecutar `-v`

Es intencional. `CalculiX.c` llama a la subrutina Fortran `stop()`, y `stop.f` ejecuta `exit(201)`.

Si imprime la versión, la prueba cumplió su objetivo.

## Termina con `exit=127` justo después de `Static analysis was selected`

Síntoma típico de la capa de threading predeterminada de `mkl_rt` intentando cargar Intel OpenMP mientras el ejecutable ya utiliza GCC `libgomp`.

Prueba primero:

```bash
export MKL_THREADING_LAYER=SEQUENTIAL
export OMP_NUM_THREADS=1
export MKL_NUM_THREADS=1
export CCX_NPROC_EQUATION_SOLVER=1
```

Si funciona, prueba TBB:

```bash
export MKL_THREADING_LAYER=TBB
export OMP_NUM_THREADS=8
export CCX_NPROC_EQUATION_SOLVER=8
```

Asegúrate de que `tbb12.dll`, `mkl_tbb_thread.3.dll`, `mkl_core.3.dll` y `mkl_rt.3.dll` sean accesibles.

## `No module named ...`

No corresponde a este build de ccx. Eso suele provenir del pre/postprocesador Python, no del solver.

## `mkl_rt.3.dll was not found`

En desarrollo:

```bash
export PATH="$MKLROOT/bin:/ucrt64/bin:$PATH"
```

En modo portable, ejecuta el launcher dentro de `dist/ccx-pardiso-windows` y confirma que las DLL estén junto al EXE.

## `tbb12.dll was not found`

Busca la DLL:

```bash
find '/c/Program Files (x86)/Intel/oneAPI' -type f -iname 'tbb12.dll'
```

Después vuelve a ejecutar `scripts/package-runtime.sh`.

## Error masivo al compilar `inclusion.f` alrededor de `omp_lib.h`

El script elimina un include muerto:

```fortran
include 'omp_lib.h'
```

En el commit probado, `inclusion.f` no usa símbolos OpenMP. El header moderno de GCC 16 provoca una cascada de errores en ese source legacy.

Comprueba:

```bash
grep -n "omp_lib" build/CalculiX/src/inclusion.f
```

No debería devolver nada.

## `name of input deck exceeds 127 characters`

CalculiX tiene un límite interno para el basename. Acorta la ruta o ejecuta desde una carpeta más cercana a la raíz.

## El EXE depende de `msys-2.0.dll`

Eso significa que compilaste o enlazaste accidentalmente con herramientas del entorno MSYS en vez del toolchain UCRT64.

Comprueba:

```bash
echo "$MSYSTEM"
which gcc
which gfortran
```

Debe ser `UCRT64` y `/ucrt64/bin/...`.

## PARDISO no aparece en el log

El deck debe pedirlo:

```text
*STATIC, SOLVER=PARDISO
```

Además, el binario debe contener los mensajes:

```bash
strings build/CalculiX/src/ccx_pardiso.exe | grep -i 'pardiso solver'
```

## El viejo `ccx213.exe` dice `PARDISO library is not linked`

El input pide PARDISO, pero ese ejecutable no fue enlazado con la biblioteca. Usa el binario generado por este repositorio o elimina `SOLVER=PARDISO` para usar el solver disponible en ese ejecutable.

## SPOOLES usa un solo core

En builds con SPOOLES multihilo:

```powershell
$env:NUMBER_OF_CPUS = '8'
$env:OMP_NUM_THREADS = '8'
$env:CCX_NPROC_EQUATION_SOLVER = '8'
$env:CCX_NPROC_STIFFNESS = '8'
$env:CCX_NPROC_RESULTS = '8'
```

El log debe imprimir `Using up to 8 cpu(s) for spooles.`

# Qué hace cada flag del build

## Preprocesador C

```make
-DARCH=Linux
```

En el source probado, `CalculiX.h` usa `ARCH` para escoger la convención de nombres Fortran. El valor `Linux` produce símbolos con underscore final, por ejemplo `pardiso_`, que es el símbolo que el import library de oneMKL resolvió correctamente con GNU ld.

```make
-DPARDISO
```

Activa las ramas de integración PARDISO en CalculiX.

```make
-DARPACK
```

Activa ARPACK para análisis propios/modal/buckling donde corresponda.

```make
-DMATRIXSTORAGE
-DNETWORKOUT
```

Mantiene las opciones utilizadas en el build validado.

## C y Fortran

```make
-O2 -pipe
```

Optimización razonable para el build de producción probado, sin forzar opciones agresivas específicas de una CPU.

```make
-fopenmp
```

Habilita OpenMP en GCC/GFortran y enlaza `libgomp`.

```make
-std=legacy
-fallow-argument-mismatch
-fno-range-check
-ffixed-line-length-none
```

Compatibilidad con el source Fortran legacy de CalculiX y sus archivos fixed-form.

## Link

```make
"$(MKLROOT)/lib/mkl_rt.lib"
```

Single Dynamic Library de oneMKL. La capa concreta de threading se selecciona en runtime mediante `MKL_THREADING_LAYER`.

```make
-larpack -lopenblas -lwinpthread -lm
```

ARPACK, backend BLAS, pthreads MinGW y biblioteca matemática.

## Por qué se usa un response file

CalculiX genera una lista muy grande de objetos. Windows tiene límites de longitud de command line. El Makefile escribe los objetos en:

```text
objects.rsp
```

y ejecuta:

```make
ar rcs CalculiX.a @objects.rsp
```

Esto evita que el archivado falle por una línea de comando demasiado larga.

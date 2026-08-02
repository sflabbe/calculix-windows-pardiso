# Configuración probada

Fecha: 2026-08-02

| Componente | Configuración |
|---|---|
| OS | Windows x64 |
| MSYS2 | UCRT64 |
| GCC / GFortran | 16.1.0 |
| GNU Make | 4.4.1 |
| Binutils / ar | 2.47 |
| Intel oneAPI | 2026.1 |
| oneMKL | 2026.1 |
| oneTBB runtime encontrado | 2023.1 |
| CalculiX commit | `d35c3174ec650be3a211d53faa7664d889b6e0f4` |
| PARDISO ABI | símbolo Fortran `pardiso_` |
| Threading CalculiX | GCC OpenMP / `libgomp-1.dll` |
| Threading PARDISO | oneTBB |

Dependencias directas observadas en el ejecutable:

```text
mkl_rt.3.dll
libarpack.dll
libgcc_s_seh-1.dll
libgfortran-5.dll
libgomp-1.dll
KERNEL32.dll
libwinpthread-1.dll
```

`libarpack.dll` carga además `libopenblas.dll`.

oneMKL carga dinámicamente, al ejecutar PARDISO:

```text
mkl_core.3.dll
mkl_tbb_thread.3.dll
tbb12.dll
```

El build no debe depender de:

```text
msys-2.0.dll
cygwin1.dll
```

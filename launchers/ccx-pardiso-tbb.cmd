@echo off
setlocal

set "ROOT=%~dp0"
set "PATH=%ROOT%;%PATH%"

if not defined CCX_THREADS set "CCX_THREADS=8"
if not defined OMP_NUM_THREADS set "OMP_NUM_THREADS=%CCX_THREADS%"
if not defined CCX_NPROC_EQUATION_SOLVER set "CCX_NPROC_EQUATION_SOLVER=%CCX_THREADS%"
if not defined CCX_NPROC_STIFFNESS set "CCX_NPROC_STIFFNESS=%CCX_THREADS%"
if not defined CCX_NPROC_RESULTS set "CCX_NPROC_RESULTS=%CCX_THREADS%"

set "MKL_THREADING_LAYER=TBB"

"%ROOT%ccx_pardiso.exe" %*
set "RC=%ERRORLEVEL%"

endlocal & exit /b %RC%

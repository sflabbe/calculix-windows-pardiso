@echo off
setlocal

set "ROOT=%~dp0"
set "PATH=%ROOT%;%PATH%"
set "MKL_THREADING_LAYER=SEQUENTIAL"
set "OMP_NUM_THREADS=1"
set "MKL_NUM_THREADS=1"
set "CCX_NPROC_EQUATION_SOLVER=1"
set "CCX_NPROC_STIFFNESS=1"
set "CCX_NPROC_RESULTS=1"

"%ROOT%ccx_pardiso.exe" %*
set "RC=%ERRORLEVEL%"

endlocal & exit /b %RC%

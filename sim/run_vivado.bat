@echo off
setlocal
set VIVADO_BIN=C:\AMDDesignTools\2025.2\Vivado\bin
set PATH=%VIVADO_BIN%;%PATH%
cd /d "%~dp0"
if not exist build mkdir build
cd build
copy /y ..\..\data\mysignal.txt . >nul || goto errore

call xvhdl ..\..\src\fifo.vhd ..\..\src\multiadder.vhd ..\..\src\accumulator.vhd ..\..\src\divide_by.vhd ..\..\src\filter_ma.vhd || goto errore
call xvhdl ..\tb_fifo.vhd ..\tb_multiadder.vhd ..\tb_accumulator.vhd ..\tb_divide_by.vhd ..\tb_filter_ma.vhd || goto errore

for %%T in (tb_fifo tb_multiadder tb_accumulator tb_divide_by) do (
    call xelab %%T -s %%T || goto errore
    call xsim %%T -R -log %%T.log || goto errore
)

call :filtro 5 32  || goto errore
call :filtro 6 64  || goto errore
call :filtro 7 128 || goto errore

echo.
echo Righe di errore dei testbench (se non compare niente, va tutto bene):
findstr /b /c:"Error" tb_*.log
echo FINITO.
pause
exit /b 0

:filtro
call xelab tb_filter_ma -generic_top "log2NFIFO=%1" -s filtro_%2 || exit /b 1
call xsim filtro_%2 -R -log tb_filtro_%2.log || exit /b 1
copy /y output_results_filtered.txt ..\..\data\output_%2.txt >nul || exit /b 1
exit /b 0

:errore
echo QUALCOSA NON HA FUNZIONATO: leggi il messaggio qui sopra.
pause
exit /b 1

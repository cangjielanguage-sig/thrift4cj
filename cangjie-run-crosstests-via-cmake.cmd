@echo off

pushd "%cd%"

cmake --build cmake-build --config Release --target crosstests
if %ERRORLEVEL% neq 0 goto ERROR

goto OK

:ERROR
popd
exit /b 1 

:OK
popd

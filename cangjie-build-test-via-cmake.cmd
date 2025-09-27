@echo off

pushd "%cd%"

cd /d "%~dp0"
if %ERRORLEVEL% neq 0 goto ERROR

rem Remove build directory
if exist cmake-build rmdir /s /q cmake-build
if %ERRORLEVEL% neq 0 goto ERROR

rem Configure
cmake -S . -B cmake-build       ^
    -DWITH_CANGJIE=ON           ^
    -DWITH_JAVA=ON              ^
    -DWITH_CPP=OFF              ^
    -DWITH_NODEJS=OFF           ^
    -DWITH_JAVASCRIPT=OFF       ^
    -DWITH_PYTHON=OFF           ^
    -DBUILD_TUTORIALS=OFF       ^
    -DCMAKE_CXX_STANDARD=17     ^
    -DCMAKE_BUILD_TYPE=Release
if %ERRORLEVEL% neq 0 goto ERROR

rem Build
cmake --build cmake-build --config Release
if %ERRORLEVEL% neq 0 goto ERROR

goto OK

:ERROR
popd
exit /b 1 

:OK
popd

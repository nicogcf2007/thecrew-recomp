# Compila el proyecto de PC. Uso: powershell -File compila.ps1 [-Config Release] [-Tareas 6] [-Objetivo thecrew] [-Configura]
# ReXGlue SDK 0.15.0 (win-amd64) en rexglue\sdk\win-amd64, o su carpeta en la variable REXGLUE_SDK
# Con la carpeta compilador\ (herramientas portatiles) usa esas; sin ella, lo que haya en el PATH: abrir antes la
# "x64 Native Tools Command Prompt" de Visual Studio, con LLVM, CMake y Ninja instalados.
param([string]$Config='Release',[int]$Tareas=6,[string]$Objetivo='thecrew',[switch]$Configura)
$r=(Resolve-Path "$PSScriptRoot\..").Path;$c="$r\compilador"
if(Test-Path "$c\llvm"){
 $m=(Get-ChildItem 'C:\Program Files\Microsoft Visual Studio\*\*\VC\Tools\MSVC\*' -Directory|Sort-Object Name)[-1].FullName
 $k="$c\winsdk\cpp\c";$l="$c\winsdk\x64\c";$v=(Get-ChildItem "$k\Include" -Directory)[-1].Name
 $env:PATH="$c\llvm\bin;$((Get-ChildItem "$c\cmake" -Directory)[0].FullName)\bin;$c\ninja;$k\bin\$v\x64;$env:SystemRoot\System32;$env:SystemRoot"
 $env:INCLUDE="$m\include;$k\Include\$v\ucrt;$k\Include\$v\shared;$k\Include\$v\um;$k\Include\$v\winrt"
 $env:LIB="$m\lib\x64;$l\ucrt\x64;$l\um\x64";$env:VCToolsInstallDir="$m\"
}
$env:CMAKE_PREFIX_PATH=if($env:REXGLUE_SDK){$env:REXGLUE_SDK}else{"$r\rexglue\sdk\win-amd64"};Set-Location $PSScriptRoot
if($Configura -or -not (Test-Path out\build\win-amd64\build.ninja)){cmake --preset win-amd64 -DCMAKE_CONFIGURATION_TYPES="Debug;Release;RelWithDebInfo";if($LASTEXITCODE){exit 1}}
cmake --build out\build\win-amd64 --config $Config --target $Objetivo -j $Tareas
exit $LASTEXITCODE

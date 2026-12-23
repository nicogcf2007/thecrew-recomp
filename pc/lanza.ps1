# Lanza la version de PC. Uso: lanza.ps1 [-Config Release] [-Datos usuario|jugador] [ajustes extra...]
#   usuario = datos de pruebas; jugador = datos de quien juega con Jugar-PC.cmd
[CmdletBinding(PositionalBinding=$false)]
param([string]$Config='Release',[string]$Datos='usuario',[Parameter(ValueFromRemainingArguments=$true)]$Extra)
$r=(Resolve-Path "$PSScriptRoot\..").Path;$b="$r\pc\out\build\win-amd64\$Config";$l=if($Datos -eq 'usuario'){'logs'}else{"$Datos\logs"}
$a=@("--title.game_root=`"$r\juego\The Crew (Disc 2).iso`"","--title.game_vfs_overlay=`"$r\pc\assets`"","--app.user_root=`"$r\pc\$Datos`"","--app.log_root=`"$r\pc\$l`"",
 '--gpu.xenos.readback_resolve=fast','--hid.mnk_mode=true','--ui.fullscreen=false','--ui.window_width=1280','--ui.window_height=720')+@($Extra|?{$_})
Start-Process "$b\thecrew.exe" -WorkingDirectory "$r\pc" -ArgumentList $a -PassThru | Select-Object -ExpandProperty Id

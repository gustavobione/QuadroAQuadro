# Joga o Quadro a Quadro (Godot) inteiro sozinho, tira as capturas e diz se passou.
# Uso (na raiz do projeto):  powershell -ExecutionPolicy Bypass -File ferramentas\testar_godot.ps1
# Se o Godot estiver em outro lugar, passe o caminho:  -Godot "C:\caminho\Godot_v4.7.2-stable_win64_console.exe"
param(
  [string]$Godot = "$env:USERPROFILE\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe",
  [string]$Capturas = "capturas"
)
$raiz = Split-Path -Parent $PSScriptRoot
$cap = Join-Path $raiz $Capturas
& $Godot --headless --path (Join-Path $raiz "jogo_godot") --import | Out-Null
$saida = & $Godot --path (Join-Path $raiz "jogo_godot") --resolution 1280x720 -- --teste "--capturas=$cap" 2>&1 | Out-String
$saida -split "`n" | Where-Object { $_ -match "ERROR|SCRIPT|MIDIAS|FALHA|OK" }
if ($saida -match "OK: jogo Godot" -and $saida -notmatch "SCRIPT ERROR") { Write-Host "PASSOU. Capturas em $cap" } else { Write-Host "FALHOU: veja as linhas acima."; exit 1 }

# Joga o Quadro a Quadro (Godot) inteiro sozinho, tira as capturas e diz se passou.
# São dois testes:
#   1. --teste        : joga os 2 dias de ponta a ponta (finais, quiz, tecla P...)
#   2. --teste-erros  : erra de propósito em cada tarefa e nível, clica antes da hora, sai e volta,
#                       salva e carrega, clica ao acaso; imprime o que o jogo respondeu (linhas FEEDBACK)
# Uso (na raiz do projeto):  powershell -ExecutionPolicy Bypass -File ferramentas\testar_godot.ps1
# Só o teste de erros:       ... testar_godot.ps1 -SoErros
# Se o Godot estiver em outro lugar, passe o caminho:  -Godot "C:\caminho\Godot_v4.7.2-stable_win64_console.exe"
param(
  [string]$Godot = "$env:USERPROFILE\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe",
  [string]$Capturas = "capturas",
  [switch]$SoErros
)
$raiz = Split-Path -Parent $PSScriptRoot
$cap = Join-Path $raiz $Capturas
$jogo = Join-Path $raiz "jogo_godot"
& $Godot --headless --path $jogo --import | Out-Null

# Erro de script em qualquer parte (mesmo dentro de um clique) reprova: "SCRIPT ERROR" ou rastro do GDScript.
function Test-Saida([string]$saida, [string]$ok) {
  return ($saida -match $ok) -and ($saida -notmatch "SCRIPT ERROR|Parse Error|GDScript backtrace")
}

$passou = $true
if (-not $SoErros) {
  $saida = & $Godot --path $jogo --resolution 1280x720 -- --teste "--capturas=$cap" 2>&1 | Out-String
  $saida -split "`n" | Where-Object { $_ -match "ERROR|SCRIPT|backtrace|MIDIAS|FALHA|OK" }
  if (Test-Saida $saida "OK: jogo Godot") { Write-Host "Teste 1 (ponta a ponta): passou." } else { Write-Host "Teste 1 (ponta a ponta): FALHOU."; $passou = $false }
}

$capErros = Join-Path $cap "erros"
$saida2 = & $Godot --path $jogo --resolution 1280x720 -- --teste-erros "--capturas=$capErros" 2>&1 | Out-String
$saida2 -split "`n" | Where-Object { $_ -match "ERROR|SCRIPT|backtrace|FALHA|OK|CENARIOS" }
$saida2 -split "`n" | Where-Object { $_ -match "^FEEDBACK" } | ForEach-Object { $_.TrimEnd("`r") } | Set-Content -Encoding utf8 (Join-Path $capErros "feedback_erros.txt")
if (Test-Saida $saida2 "OK: teste de erros") { Write-Host "Teste 2 (erros, ir e voltar): passou. O que o jogo responde a cada erro: $capErros\feedback_erros.txt" } else { Write-Host "Teste 2 (erros, ir e voltar): FALHOU."; $passou = $false }

if ($passou) { Write-Host "PASSOU. Capturas em $cap (as dos erros em $capErros)" } else { Write-Host "FALHOU: veja as linhas acima."; exit 1 }

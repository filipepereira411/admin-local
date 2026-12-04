# ============================================================================
#  alternar-admin.ps1 - tira ou devolve privilegios de administrador a uma conta local
#
#  Ver estado:  powershell -ExecutionPolicy Bypass -File .\alternar-admin.ps1 -Estado
#  Remover:     powershell -ExecutionPolicy Bypass -File .\alternar-admin.ps1 -Remover -Forcar
#  Restaurar:   powershell -ExecutionPolicy Bypass -File .\alternar-admin.ps1 -Restaurar
#
#  Tem de correr elevado (como Administrador). Grava tudo em alteracoes.log.
#  A opcao -Forcar e obrigatoria quando se remove a ultima conta admin ativa.
# ============================================================================

[CmdletBinding()]
param(
    [string] $Conta = 'Filipe',
    [switch] $Remover,
    [switch] $Restaurar,
    [switch] $Estado,
    [switch] $Forcar
)

$ErrorActionPreference = 'Stop'
$log = Join-Path $PSScriptRoot 'alteracoes.log'

function Escrever {
    param([string] $texto, [string] $cor = 'Gray')
    Write-Host $texto -ForegroundColor $cor
    try {
        Add-Content -LiteralPath $log -Value ('[{0}] {1}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $texto)
    } catch { }
}

function Falhar {
    param([string] $texto, [int] $codigo)
    Escrever $texto 'Red'
    exit $codigo
}

# --- 1. tem de estar elevado -------------------------------------------------
$identidade = [Security.Principal.WindowsIdentity]::GetCurrent()
$principal = New-Object Security.Principal.WindowsPrincipal($identidade)
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Falhar 'ERRO: este script tem de correr como Administrador (botao direito > Executar como administrador).' 2
}

# --- 2. localizar grupo e conta ---------------------------------------------
$grupo = Get-LocalGroup | Where-Object { $_.SID.Value -eq 'S-1-5-32-544' }
if (-not $grupo) { Falhar 'ERRO: grupo Administradores nao encontrado.' 1 }

$utilizador = Get-LocalUser -Name $Conta -ErrorAction SilentlyContinue
if (-not $utilizador) { Falhar "ERRO: a conta local '$Conta' nao existe." 1 }

function Mostrar-Estado {
    $membros = @(Get-LocalGroupMember -Group $grupo.Name | ForEach-Object { ($_.Name -split '\\')[-1] })
    Escrever ''
    Escrever ('Grupo {0} ({1}):' -f $grupo.Name, $grupo.SID.Value) 'Cyan'
    foreach ($m in $membros) { Escrever ('  - {0}' -f $m) }

    $activos = @(Get-LocalUser | Where-Object { $_.Enabled -and ($membros -contains $_.Name) } | ForEach-Object { $_.Name })
    if ($activos.Count -gt 0) {
        Escrever ('Administradores ativos: {0}' -f ($activos -join ', ')) 'Gray'
    } else {
        Escrever 'Administradores ativos: NENHUM' 'Yellow'
    }
    return $membros
}

$membros = @(Mostrar-Estado)

if ($Estado -or (-not $Remover -and -not $Restaurar)) {
    if (-not $Estado) { Escrever 'Nada a fazer: indica -Remover ou -Restaurar.' 'Yellow' }
    exit 0
}

$eMembro = $membros -contains $utilizador.Name

# --- 3. restaurar ------------------------------------------------------------
if ($Restaurar) {
    if ($eMembro) {
        Escrever ("A conta '{0}' ja e administradora. Nada a fazer." -f $Conta) 'Yellow'
        exit 0
    }
    Add-LocalGroupMember -Group $grupo.Name -Member $utilizador
    Escrever ("OK: '{0}' adicionada a {1}." -f $Conta, $grupo.Name) 'Green'
}
# --- 4. remover --------------------------------------------------------------
else {
    if (-not $eMembro) {
        Escrever ("A conta '{0}' nao e administradora. Nada a fazer." -f $Conta) 'Yellow'
        exit 0
    }

    $outros = @(Get-LocalUser | Where-Object {
        $_.Enabled -and $_.Name -ne $utilizador.Name -and ($membros -contains $_.Name)
    })

    if ($outros.Count -eq 0 -and -not $Forcar) {
        Escrever ''
        Escrever 'ABORTADO: esta e a ultima conta de administrador ativa.' 'Red'
        Escrever 'Sem nenhuma conta admin ativa deixa de ser possivel elevar privilegios.' 'Yellow'
        Escrever 'Repete com -Forcar se aceitas repor por Modo de Seguranca (ver LEIA-ME.md).' 'Yellow'
        exit 3
    }

    Remove-LocalGroupMember -Group $grupo.Name -Member $utilizador
    Escrever ("OK: '{0}' removida de {1}." -f $Conta, $grupo.Name) 'Green'
}

# --- 5. confirmar ------------------------------------------------------------
Mostrar-Estado | Out-Null
Escrever ''
Escrever 'Concluido. A mudanca aplica-se ao iniciar sessao; sessoes abertas mantem o token antigo.' 'Cyan'
exit 0

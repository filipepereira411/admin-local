# Admin local — remover / repor

Estado atual (03-12-2026): o `Filipe` era a **única** conta de administrador ativa.
A conta incorporada `Administrador` está desativada. O `JCPereira` é utilizador padrão.

## Ver o estado

```powershell
powershell -ExecutionPolicy Bypass -File .\alternar-admin.ps1 -Estado
```

## Tirar o admin

```powershell
powershell -ExecutionPolicy Bypass -File .\alternar-admin.ps1 -Remover -Forcar
```

Precisa de correr elevado: num PowerShell normal, o `Start-Process -Verb RunAs` pede as
credenciais de `Filipe` (password `admin`). Sem `-Forcar` o script recusa-se, porque é a
última conta admin.

## Repor mais tarde

Ainda com sessão iniciada como `Filipe` (já não é admin, mas a conta existe):

```powershell
powershell -ExecutionPolicy Bypass -File .\alternar-admin.ps1 -Restaurar
```

Vai pedir credenciais de administrador — e não há nenhuma ativa. Pelo que:

1. **Modo de Segurança** (o único caminho fácil, porque nele a conta incorporada
   `Administrador` fica ativa sem password):
   `Definições → Sistema → Recuperação → Reiniciar agora` (ou `Shift` + Reiniciar) →
   `Resolução de problemas → Opções avançadas → Definições de arranque → Reiniciar` →
   `4` (Modo de Segurança).
2. Iniciar sessão como `Administrador`.
3. Correr o script com `-Restaurar` (ou, sem script):
   ```powershell
   net localgroup Administradores Filipe /add
   ```
4. `msconfig` → separador `Arranque` → **desmarcar** `Arranque seguro` → OK → reiniciar.

Alternativa sem Modo de Segurança: disco/USB de instalação do Windows →
`Reparar o computador` → consola de comandos.

## Notas

- O log de todas as alterações fica em `alteracoes.log`, nesta pasta.
- Sessões já abertas mantêm os privilégios antigos; a mudança vale no próximo início de sessão.
- Password `admin` no `Filipe` é fraca. Se a conta continuar a existir, vale a pena mudá-la
  (`net user Filipe *`) — mas depois não podes recuperá-la por Modo de Segurança sem password.

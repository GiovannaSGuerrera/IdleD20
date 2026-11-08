# Progresso

## Entregue

- Fundação Godot 4.7.2, Git, auditoria, cena e exportação Windows x64.
- Motor determinístico de d20 com armadura, crítico, cura, escudo e IA por papel.
- Cinco heróis originais, escolha de até três, fases, chefes, regiões rotativas e XP individual.
- Interface temporária de texto para testar expedições no executável.

## Verificado

- 2.000 confrontos reproduzíveis sem falhas.
- Smoke test inicia e resolve expedição pela cena, confere controle de formação e XP.
- Executável exportado abriu no Windows com OpenGL 3.3 na RTX 2080 e encerrou com código zero.

## Retomada

Execute `git log -1 --oneline` para o commit atual e `pwsh -File scripts/check.ps1 -Export` para validar e reconstruir. Próxima tarefa: recompensas e inventário, com 25 famílias, slots, raridades e restrições por classe. Em seguida, completar a campanha e validar o primeiro herói animado.

Consulte [limitações](known-issues.md) para pendências e [auditoria](environment-audit.md) para ferramentas.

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

Execute `git log -1 --oneline` para o commit atual e `pwsh -File scripts/check.ps1 -Export` para validar e reconstruir. Próxima tarefa: cálculo offline limitado, seguido de modos de janela e validação do primeiro herói animado.

Consulte [limitações](known-issues.md) para pendências e [auditoria](environment-audit.md) para ferramentas.

## Checkpoint integrado de 8 de novembro

Inventário com 25 famílias, seis espaços, cinco raridades e restrições de armas por classe. Equipar e remover fora do combate. Save local versionado com checksum e fallback. Testes de recompensa única, equipamento, save corrompido, backup e reabertura passaram. Build Windows abriu com OpenGL sem erros no log.

A recuperação de dez segundos após derrota preserva fase e XP e sobrevive à reabertura. A repetição opcional avança após vitória e tenta a mesma fase após recuperação. Desativá-la deixa a batalha atual terminar. Os testes cobrem o limite da recuperação, o save antigo e o controle de repetição. Commit de código 41d39d6.

# Relatório de validação do checkpoint

A auditoria encontrou um jogo jogável em b4ed956 com interface textual, save, combate, loot e recuperação. A formação descartava espaços vazios. Offline, prestígio, arte, áudio e modos de janela estavam ausentes. Consulte technical-audit.md para a classificação de cada sistema e skills-validation.md para a matriz de uso das dez skills locais.

## Alterações verificadas

- campaign/offline.gd simula no máximo a última hora e 100 expedições. Somente resultados completos são aplicados. A cena confirma o resultado em disco antes de apresentá-lo.
- campaign/expedition.gd, combat/battle.gd e scenes/main.gd preservam espaços de formação em combate e save. Saves antigos carregam com a disposição contígua anterior.
- tests/campaign.gd cobre determinismo offline, relógio regressivo, teto de batalhas, recompensa parcial, timestamp repetido e posição de retaguarda.
- scripts/check.ps1 -Export passou. Foram 2.000 confrontos, 1.102 vitórias, 898 derrotas e zero falhas. Os testes de campanha e da cena passaram.
- A build Windows x64 em builds/windows/D20IdleGame.exe, com PCK embutido, iniciou fora do editor com OpenGL 3.3 na RTX 2080 e encerrou com código zero. SHA-256 7CFFA671A46BF7F2163B706A6F8FBCB86545A12CE366378103361D6F8D7D036D. O smoke do executável verificou inicialização. O fluxo de save e reabertura foi exercitado no runner de cena, não por cliques na build.

## Jogar

Abra o executável, escolha até três heróis e inicie uma expedição. Equipe loot entre batalhas. Marque Expedição automática para repetir enquanto aberto ou Progresso offline para calcular recompensas na próxima abertura.

## Prontidão comercial

Checkpoint de desenvolvimento. A interface textual e a ausência de pixel art e áudio impedem o aceite audiovisual. Faltam kits completos, prestígio, modos de janela, teste interativo completo em Windows, medições minimizadas, simulação de campanha longa por composição e revisão de avisos para distribuição. Não houve teste de DPI ou aprovação artística. Próxima etapa: campanha comparativa e prestígio, em paralelo lógico com a preparação do primeiro herói animado.

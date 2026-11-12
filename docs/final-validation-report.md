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

## Checkpoint visual 31e25b5

- Baseline 64c25f5 abriu, iniciou expedição por clique e avançou à fase 2. A lista de PV e o inventário ocupavam a maior parte da janela.
- A arena consome cópias das unidades e os eventos do motor. A regressão verificou correspondência de PV, eventos, resultado e alternância de layout. Os 2.000 confrontos, os testes de campanha e os testes da cena passaram.
- No Windows, cliques iniciaram expedição, trocaram Néria por Sira no meio, ativaram modo compacto e equiparam Espada votiva. A reabertura mostrou fase 28 e espada equipada. Na rodada de teste do modo compacto, minimização e restauração mostraram avanço da fase 1 para a 6 e atualização do save. Logs da build visual não apresentaram erros. As capturas estão em builds/validation.
- A build Windows x64 está em builds/windows/D20IdleGame.exe. SHA-256 64F62B526852CF6BB63DF851C2B44A3D44F53C718B5C8F0C0456167A41FBA8E0.
- Arte original provisória. Caminhada usa alternância de pose; falta animação final da feiticeira e dos demais. Permanecem abertos os kits completos, prestígio, áudio, medições de CPU/GPU e DPI, teste de sempre visível e validação de distribuição.

## Vertical slice 62d6036

Auditoria em 94b6ee5 confirmou arena e persistência já validadas, com arte provisória e kits incompletos. O motor recebeu 20 habilidades ativas, registradas no log real de simulação. O prestígio exige fase 21 e confirmação. Testes headless cobrem reset, retenção de itens, bloqueio de repetição e restauração do bônus. A regressão de 2.000 batalhas e os testes de campanha e cena passaram. A build Windows atual abriu fora do editor e encerrou sem erros. A abertura independente não valida o roteiro por cliques desta revisão. Métricas curtas em performance-report.md.

Para jogar, abra builds/windows/D20IdleGame.exe, escolha três heróis, inicie a expedição e equipe recompensas no painel expandido. Use Expedição automática para repetir. Após vencer a fase 20, abra Prestígio e leia a confirmação antes de reiniciar. Build de playtest. O aceite integral segue aberto conforme known-issues.md.

## Consolidação 3f15c96

Build exportada e executada fora do editor. Testes headless de campanha, interface e 2.000 confrontos passaram, incluindo as dez passivas, que não acumulam entre expedições. Mais 6.000 batalhas comparativas e três ciclos de prestígio executados. Repetição, minimização, restauração e progresso persistido verificados em Windows. Clique no diálogo de prestígio, cancelamento e reabertura após confirmar continuam pendentes. Skills de combate e Godot sustentaram os modificadores e o isolamento do motor; progressão orientou a amostra por faixa; testes e desktop orientaram regressão e medição ativa. Revisão de pixel art manteve as folhas provisórias; o espaçamento da arena foi ajustado para os inimigos adicionais. As animações de Néria não foram refeitas.

## Revisão 1631c1f

Auditoria retomou d189823. Exportação passou nos testes de cena e campanha e em 2.000 confrontos. Executável independente iniciou expedição por clique, exibiu Néria em combate e fechou sem erros no log desse teste. Capturas reais em builds/validation/neria-expanded.png e neria-combat.png. Teste separado verificou Sempre visível pela flag nativa e largura 960 → 510 → 960. O clique no botão de prestígio foi tentado, mas o resultado do diálogo e a persistência do reset não foram verificados. Sessão prolongada e áudio pendentes. Os três ciclos anteriores de 21, 20 e 20 tentativas são compatíveis com um requisito de vinte vitórias e poucas derrotas no trio padrão. Mantida a fórmula enquanto faltam amostras com loot equipado e outros trios.

## Expansão do elenco 32e7a76

Exportação Windows validada com regressão de 2.000 confrontos e testes de campanha, formação, persistência de equipamento e estado da animação de morte. Duas formações de teste na fase 20 foram carregadas de saves descartáveis. A expedição e a troca para compacto foram acionadas por clique no executável. Capturas mostram os cinco heróis entre os dois grupos e o encontro com chefe, emboscador e suporte. Ambas as execuções encerraram sem erros no log. Equipar, salvar e reabrir foram testados no runner de cena. As capturas não comprovam todas as transições ou todos os arquétipos inimigos. As folhas permanecem arte de playtest.

## Playtest audiovisual

A build abriu fora da Godot e executou duas formações na fase 20. Capturas do combate expandido e compacto em builds/validation. Passaram 2.000 confrontos, campanha, equipamento/save e teste da cena. Prestígio: com save descartável na fase 21, abri o diálogo, cancelei e confirmei na tentativa seguinte. Reabri na fase 1, prestígio 1, XP zero, formação e espada equipadas preservadas. Capturas prestigio-cancelado.png, prestigio-confirmado.png e prestigio-reaberto.png. Medição de combate ativo em performance-report.md. O volume e os sons executaram sem erro de script; escuta e mix ainda precisam de revisão humana. A build não constitui aceite comercial.

## Alpha interno 81a1455

Exportação Windows aprovada. Testes de campanha e cena e regressão de 2.000 batalhas passaram. Dez passivas condicionais cobertas por testes direcionados. A simulação de 6.000 batalhas e três ciclos de prestígio está registrada em balance.md. A build iniciou fora do editor, rodou após prestígio e persistiu fase, equipamento e XP. A primeira sessão de estabilidade encerrou durante a amostra compacta. Consulte performance-report.md. Escuta humana, revisão integral da interface e de cada transição na arena permanecem abertas. SHA-256 2751D13C2189FF7344B27BE4225D067B1C30C0944CC90FAA048CD086D843422B.

No segundo ensaio Windows, passaram os três estados de janela durante 75 s de combate automático. A campanha persistiu até a fase 25. O primeiro encerramento permanece sem causa identificada. As amostras não validam sessões de horas.

## Desktop companion

Exportação Windows e testes de campanha, interface e 2.000 confrontos passaram. O smoke alterna os modos em combate e confirma identidade da instância Battle. Executável independente abriu faixa e flutuante; transparência visual, arraste, redimensionamento, restauração da geometria, flag de topo, gestão e save em minimização foram exercitados. Capturas em builds/validation/desktop-faixa.png, desktop-flutuante.png e desktop-gestao.png. Testes físicos de equipamento e formação na nova gestão, DPI e comparação de desempenho ainda estão pendentes. Veja desktop-compatibility.md.

## Redesign da Vigília

Build Windows exportada e rodada fora do editor. scripts/check.ps1 -Export passou em 2.000 confrontos e nos runners de campanha e cena. O teste de cena escolhe o segundo item da grade e confere o item equipado. No executável, cliques abriram a gestão, percorreram as cinco abas, selecionaram uma espada lendária e acionaram Equipar e Remover. O save descartável confirmou raridade 4 equipada e espaço vazio após remoção. Flutuante e faixa capturados. A tentativa do diálogo de prestígio na nova gestão não produziu evidência de confirmação ou cancelamento. Troca de formação e alteração de volume por clique não concluídas. Preferências ainda usam o formato anterior; não houve repetição completa da validação de todas as preferências.

A confirmação de prestígio agora ocorre na própria aba. O smoke da cena cobre mudança de formação, volume, cancelamento, confirmação e recarga do save. O executável foi iniciado no Windows, mas o roteiro por clique para essas três operações continua pendente.

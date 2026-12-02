# Progresso

## Estado atual — base de código validada em 64a309c

- Arena 2D e modo compacto, janela de gestão com cinco abas, seleção de equipe, habilidades, inventário, prestígio e configurações.
- Sistemas integrados de combate, progressão, equipamento, persistência, recuperação e progresso offline.
- Capturas da arena e das telas de gestão estão em `docs/images/` e também são exibidas no README.
- Arte dos personagens e áudio continuam recursos de playtest; a validação humana e a revisão por clique de alguns fluxos ainda estão pendentes.

## Verificação documentada

- A regressão de `scripts/check.ps1 -Export` no checkpoint 64a309c passou com 2.000 confrontos, testes de campanha e smoke test da cena; veja [relatório de validação](final-validation-report.md).
- A build Windows foi exportada e iniciada. A tentativa de automação de cliques não validou completamente o fluxo final de gestão.

## Retomada

Execute `git log -1 --oneline` para identificar o checkpoint e `pwsh -File scripts/check.ps1 -Export` para rodar a regressão e reconstruir. Consulte [pendências conhecidas](known-issues.md), [limitações de desktop](desktop-compatibility.md) e [relatório de validação](final-validation-report.md) antes de ampliar os testes.

## Checkpoint integrado de 8 de novembro

Inventário com 25 famílias, seis espaços, cinco raridades e restrições de armas por classe. Equipar e remover fora do combate. Save local versionado com checksum e fallback. Testes de recompensa única, equipamento, save corrompido, backup e reabertura passaram. Build Windows abriu com OpenGL sem erros no log.

A recuperação de dez segundos após derrota preserva fase e XP e sobrevive à reabertura. A repetição opcional avança após vitória e tenta a mesma fase após recuperação. Desativá-la deixa a batalha atual terminar. Os testes cobrem o limite da recuperação, o save antigo e o controle de repetição. Commit de código 41d39d6.

O offline opt-in e os slots explícitos foram integrados em 5e9ece5 e 5019bac. Consulte final-validation-report.md para os resultados e os critérios ainda abertos.

## Arena visual

Commit 31e25b5. A arena 2D mostra formação, inimigos, barras, poses, efeitos e resultado a partir do motor. Compacto mantém controles de início, repetição, expansão e topo. A arte é provisória. Próximas tarefas: polir a animação completa de Néria, ampliar kits reais de classe e implementar prestígio após simulações de campanha por formação.

## Vertical slice

Commit de código 62d6036. Vinte habilidades ativas com prioridades situacionais e feedback. Prestígio após vencer a fase 20, com retorno à fase 1 e XP zerado. Mantém itens e formação, e concede +4 PV e +1 dano por nível de prestígio. Simulações e evidências em balance.md e final-validation-report.md. Próximo passo: curva de dificuldade, passivas e validação gráfica prolongada.

## Consolidação de gameplay

3f15c96 adicionou passivas determinísticas, emboscadores, suporte para chefes e feedback de derrota. As dez passivas são pares de bônus aplicados só à cópia de batalha. Paladino +10 PV/+3 defesa, feiticeira +3 dano/+1 velocidade, ladina +2 dano/+2 velocidade, clériga +8 PV/+2 poder de cura e ataque, patrulheiro +2 dano/+2 defesa. Próxima etapa: arte de Néria e roteiro gráfico do prestígio.

## Polimento de Néria

1631c1f integrou a folha original de sete estados e paletas por região. Build exportada e validada com captura em combate. Compacto e retorno confirmados por dimensões Win32. Sempre visível confirmado pela flag WS_EX_TOPMOST após clique. Próximos passos: padronizar os demais heróis e finalizar o fluxo gráfico de prestígio.

## Expansão do elenco

32e7a76 integrou as folhas de Aurel, Téo, Ione e Sira ao mesmo controlador de Néria, além de cinco silhuetas inimigas. Capturas em builds/validation mostram duas formações no compacto e no expandido. Próximo passo: revisão quadro a quadro e animação própria dos inimigos.

## Playtest audiovisual

Cinco inimigos com quatro poses específicas, feedback de escudo/crítico, efeitos e ambiência sintetizados, volume persistido e confirmação de prestígio localizada. Cancelar, confirmar e reabrir após prestígio foram verificados no Windows com save descartável. Próximos passos: refinamento das passivas especializadas, revisão de áudio por escuta e estabilidade prolongada.

## Alpha interno

Baseline d5951e0 auditado. Dez passivas condicionais substituem os bônus de ficha, sem mudar o formato do save. Controles separados de volume, efeitos e ambiência, com pausa de ambiência ao minimizar. Ajustado tempo de ataque, habilidade e recuperação visual. Roteiro humano em COMO_TESTAR_ALPHA.md.

## Desktop companion

Dois modos integrados ao mesmo estado. Use Faixa ou Flutuar. Gestão abre em janela própria sem parar a arena. Preferências de posição, tamanho, alinhamento, altura, FPS e topo persistem. Veja desktop-compatibility.md para evidências e critérios ainda abertos.

## Redesign cirúrgico

Gestão com cinco abas, miniaturas, grade de inventário e comparação, guia de habilidades, informação de prestígio e configurações. HUD unificado. Capturas vigilia-*.png e validação por clique registradas. Próximo passo: roteiro completo do diálogo de prestígio e troca de formação na janela de gestão.

A confirmação de prestígio está integrada à aba. Cancelar conserva a fase, e a confirmação conserva formação e preferências de áudio após reabrir, conforme o teste da cena.

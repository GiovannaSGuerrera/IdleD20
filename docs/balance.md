# Balanceamento

O teste do motor executou 2.000 confrontos em sementes de 0 a 1999, repetindo cada sequência para conferir determinismo. Foram 1.102 vitórias, 898 derrotas e 12.965 rodadas ao todo, sem falhas. A amostra alterna um inimigo fraco e um forte para exercitar os dois resultados. Medições por faixa de fase, dano, cura, duração e recompensas ainda precisam ser feitas na campanha.

A regressão após os ajustes manteve 1.102 vitórias em 2.000 encontros sintéticos. Esses dados verificam estabilidade do motor, sem medir equilíbrio entre as dez combinações de trio.

## Vertical slice

Execute o Godot console com --headless --path . --script res://tests/lineups.gd. Foram 6.000 batalhas, 600 por trio, 10 campanhas por trio, sem equipar loot. Vitórias 5.999, derrota 1. Todas as 20 habilidades ativas produziram eventos. Bênção da Aurora ocorreu uma vez e precisa de revisão de prioridade. Trio Néria/Sira/Téo foi o mais rápido, 1.586 rodadas e 1.774 sobreviventes em 1.800 vagas. Aurel/Sira/Ione levou 2.330 rodadas e teve 1.795 sobreviventes. Aurel/Néria/Téo teve 1.799 sobreviventes em 1.648 rodadas. Aurel/Ione/Téo teve 30.551 PV de cura. Dano agregado de cada trio invicto foi 374.300, limitado pelo total de PV inimigo. XP de vitória limitado a 28 para conter crescimento quadrático. O índice de vitórias ainda indica dificuldade insuficiente para diferenciar a progressão nesta faixa.

## Consolidação 3f15c96

O motor anterior dava o primeiro ataque a todos os aliados. A vantagem numérica e o crescimento de XP mantinham a maioria dos inimigos abaixo da pressão necessária. A campanha agora inclui emboscada na retaguarda a partir da fase 8 em múltiplos de quatro. Chefes a partir da fase 10 têm blindagem adicional e um curador que age antes dos heróis. O bônus de prestígio foi mantido. Três ciclos consecutivos com o trio padrão e sem equipar loot exigiram 21, 20 e 20 tentativas para chegar à fase 21 e preservaram 20, 40 e 60 itens.

| Fases | Tentativas | Vitórias | Derrotas/recuperações | Rodadas médias |
|---|---:|---:|---:|---:|
| 1–10 | 1004 | 1000 | 4 | 3,45 |
| 11–20 | 1087 | 1000 | 87 | 4,67 |
| 21–30 | 1049 | 1000 | 49 | 4,63 |
| 31–40 | 1135 | 1000 | 135 | 4,67 |
| 41–50 | 1056 | 997 | 59 | 4,45 |
| 51–60 | 669 | 638 | 31 | 3,91 |

Aurel/Néria/Téo teve 591 vitórias em 600. Néria/Sira/Ione teve 523, apesar dos 113.943 PV restaurados, o maior total observado. Dano agregado por papel: paladino 680.529, feiticeira 1.052.334, ladina 1.122.528, clériga 473.909, patrulheiro 1.091.724. Distribuição de itens do comum ao lendário: 3.372, 1.502, 498, 201 e 62. Todas as 20 ativas apareceram. Bênção da Aurora apareceu cinco vezes. A amostra tardia tem viés de sobrevivência: menos campanhas chegam às últimas faixas no mesmo orçamento de tentativas.

## Alpha com passivas condicionais

O runner de 6.000 batalhas registrou 5.827 vitórias e 173 derrotas, contra 365 na revisão anterior. Por faixa, derrotas: 1–10: 2/1002; 11–20: 47/1047; 21–30: 16/1016; 31–40: 46/1046; 41–50: 19/1019; 51–60: 43/870. Os três ciclos de prestígio chegaram à fase 21 em 21, 20 e 20 tentativas. A nova curva merece confirmação no playtest humano; nenhuma alteração adicional de dificuldade nesta rodada.

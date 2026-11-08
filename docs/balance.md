# Balanceamento

O teste do motor executou 2.000 confrontos em sementes de 0 a 1999, repetindo cada sequência para conferir determinismo. Foram 1.102 vitórias, 898 derrotas e 12.965 rodadas ao todo, sem falhas. A amostra alterna um inimigo fraco e um forte para exercitar os dois resultados. Medições por faixa de fase, dano, cura, duração e recompensas ainda precisam ser feitas na campanha.

A regressão após os ajustes manteve 1.102 vitórias em 2.000 encontros sintéticos. Esses dados verificam estabilidade do motor, sem medir equilíbrio entre as dez combinações de trio.

## Vertical slice

Execute o Godot console com --headless --path . --script res://tests/lineups.gd. Foram 6.000 batalhas, 600 por trio, 10 campanhas por trio, sem equipar loot. Vitórias 5.999, derrota 1. Todas as 20 habilidades ativas produziram eventos. Bênção da Aurora ocorreu uma vez e precisa de revisão de prioridade. Trio Néria/Sira/Téo foi o mais rápido, 1.586 rodadas e 1.774 sobreviventes em 1.800 vagas. Aurel/Sira/Ione levou 2.330 rodadas e teve 1.795 sobreviventes. Aurel/Néria/Téo teve 1.799 sobreviventes em 1.648 rodadas. Aurel/Ione/Téo teve 30.551 PV de cura. Dano agregado de cada trio invicto foi 374.300, limitado pelo total de PV inimigo. XP de vitória limitado a 28 para conter crescimento quadrático. O índice de vitórias ainda indica dificuldade insuficiente para diferenciar a progressão nesta faixa.

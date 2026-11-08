# Desempenho Windows

Godot 4.7.2 Compatibility, OpenGL 3.3, RTX 2080. Processo independente, save descartável, sem batalha nesta amostra. Medição com CPU acumulada e WorkingSet64.

| Estado | Janela da amostra | CPU do processo | Memória residente |
|---|---:|---:|---:|
| Expandido | 8,02 s | 1,031 s | 152,4 MiB |
| Minimizado | 8,01 s | 0,891 s | 152,4 MiB |

Minimização, restauração e fechamento foram acionados via Win32. A amostra precedeu o último ajuste de prioridade da Feiticeira. O avanço durante minimização já foi observado no checkpoint anterior. Faltam medições prolongadas com combate ativo nos três modos, GPU e validação específica de Sempre visível nesta build.

## Consolidação com combate ativo

Na build 3f15c96, em Windows 11, Ryzen 5 5500 e RTX 2080, um clique iniciou a repetição com save descartável. No expandido, 10,01 s de amostra consumiram 1,359 s de CPU e 155,7 MiB residentes. Minimizado, 10,01 s consumiram 0,266 s de CPU e 155,8 MiB residentes. O save avançou durante ambas as amostras. Após restaurar e fechar, o save foi lido na fase 8 com 161 XP por participante. O log não apresentou erros. Compacto, Sempre visível, GPU e sessão longa não foram medidos neste ciclo.

## Playtest audiovisual

Amostra com repetição ativa no Ryzen 5 5500/RTX 2080, Windows 11, Godot Compatibility. Expandido: 30,01 s, 2,844 s de CPU, 155,0 → 156,5 MiB. Minimizado: 30,01 s, 2,297 s de CPU, 156,49 → 156,49 MiB. Save atualizado nos dois períodos. Restaurado e fechado normalmente. A campanha passou da fase 21 para a 25. Esta amostra de um minuto não caracteriza vazamentos de longa duração. Compacto foi exercitado separadamente por clique; não houve coleta de CPU/GPU nesse modo.

## Alpha interno

A primeira sessão pós-prestígio começou na fase 1, com espada equipada e repetição ativa. Expandido: 60,01 s, 6,344 s de CPU, 155,75 → 158,20 MiB. No intervalo compacto, o processo encerrou antes da coleta final. O último save válido chegou à fase 31, prestígio 1, 805 XP por participante e 30 itens na bolsa. Não houve atualização na tentativa de amostra minimizada após o encerramento. O log não registrou erro. Causa não determinada. Esta execução não comprova estabilidade prolongada.

Repetição separada de 75,03 s, partindo do mesmo save pós-prestígio. Expandido: 25,01 s, 2,047 s CPU, 155,39 → 157,70 MiB. Compacto: 25,01 s, 1,016 s CPU, 157,80 → 157,81 MiB. Minimizado: 25,01 s, 0,656 s CPU, 157,82 → 157,88 MiB. Save atualizado em todos os intervalos; restauração e fechamento normais, código 0 e log sem erros. Save final fase 25, prestígio 1, 637 XP por participante, espada equipada e 24 itens. O encerramento anterior não se reproduziu nesta amostra menor.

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

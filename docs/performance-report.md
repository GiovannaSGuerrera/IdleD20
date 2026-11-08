# Desempenho Windows

Godot 4.7.2 Compatibility, OpenGL 3.3, RTX 2080. Processo independente, save descartável, sem batalha nesta amostra. Medição com CPU acumulada e WorkingSet64.

| Estado | Janela da amostra | CPU do processo | Memória residente |
|---|---:|---:|---:|
| Expandido | 8,02 s | 1,031 s | 152,4 MiB |
| Minimizado | 8,01 s | 0,891 s | 152,4 MiB |

Minimização, restauração e fechamento foram acionados via Win32. A amostra precedeu o último ajuste de prioridade da Feiticeira. O avanço durante minimização já foi observado no checkpoint anterior. Faltam medições prolongadas com combate ativo nos três modos, GPU e validação específica de Sempre visível nesta build.

## Consolidação com combate ativo

Na build 3f15c96, em Windows 11, Ryzen 5 5500 e RTX 2080, um clique iniciou a repetição com save descartável. No expandido, 10,01 s de amostra consumiram 1,359 s de CPU e 155,7 MiB residentes. Minimizado, 10,01 s consumiram 0,266 s de CPU e 155,8 MiB residentes. O save avançou durante ambas as amostras. Após restaurar e fechar, o save foi lido na fase 8 com 161 XP por participante. O log não apresentou erros. Compacto, Sempre visível, GPU e sessão longa não foram medidos neste ciclo.

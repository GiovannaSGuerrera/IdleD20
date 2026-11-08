# Desempenho Windows

Godot 4.7.2 Compatibility, OpenGL 3.3, RTX 2080. Processo independente, save descartável, sem batalha nesta amostra. Medição com CPU acumulada e WorkingSet64.

| Estado | Janela da amostra | CPU do processo | Memória residente |
|---|---:|---:|---:|
| Expandido | 8,02 s | 1,031 s | 152,4 MiB |
| Minimizado | 8,01 s | 0,891 s | 152,4 MiB |

Minimização, restauração e fechamento foram acionados via Win32. A amostra precedeu o último ajuste de prioridade da Feiticeira. O avanço durante minimização já foi observado no checkpoint anterior. Faltam medições prolongadas com combate ativo nos três modos, GPU e validação específica de Sempre visível nesta build.

# Auditoria técnica do checkpoint b4ed956

Raiz limpa antes da auditoria. Godot 4.7.2 Compatibility, cena única scenes/main.tscn e script scenes/main.gd. Os módulos RefCounted de campanha, combate, itens e persistência ficam em campaign e combat. O elenco declarativo fica em data. Scripts PowerShell e runners em scripts e tests. .godot é cache, .tools contém editor, templates e validadores, build continha D20Idle.exe. Sem arquivos gráficos ou de áudio de produção. O save usa user://expedition.json e backup. Testes usam caminhos descartáveis.

| Sistema | Classificação inicial | Evidência e ação |
|---|---|---|
| Combate d20, dano, escudo e cura | Funcional e validado | tests/combat.gd verifica 2.000 sementes. Falta cobertura de habilidades completas. |
| Formação | Parcial | Cena aceita até três sem duplicação. Slots vazios são compactados. Corrigir posições. |
| Elenco e habilidades | Parcial | Cinco fichas originais com papel e habilidade inicial. Faltam kits e efeitos completos. |
| Fases e recuperação | Funcional e validado | tests/campaign.gd verifica recompensa única, derrota e prazo. Falta curva validada para campanha longa. |
| Inventário | Parcial | Equipar, trocar e salvar validados. Falta descartar quando cheio e efeitos especiais. |
| Persistência | Funcional e validada | Round-trip, save inválido e fallback testados. Guarda resultados confirmados. |
| Offline e prestígio | Ausentes | Prioridade alta para o ciclo idle. |
| UI de batalha | Parcial | Mostra eventos e PV reais em texto. Não há combate lateral animado, compacto ou configurações. |
| Arte e áudio | Ausentes | Prioridade alta para aceite visual. Produzir e validar primeiro herói. |
| Exportação | Funcional e validada | Preset local x64 com PCK embutido. Ajustar caminho solicitado e testar processo independente. |

A arquitetura atual separa a simulação da cena e pode ser preservada. Nenhum código morto confirmado. A cena acumula coordenação de UI e ciclo. Extrair a simulação offline como módulo independente. Cobertura de renderização, desempenho e DPI ausente. Baseline headless executado antes das alterações.

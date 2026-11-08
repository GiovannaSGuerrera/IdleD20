# Validação das skills

O catálogo ativo do Codex contém as dez skills de .agents/skills. Todas foram relidas e passaram no quick_validate.py do skill-creator com PyYAML local. São instruções sem scripts próprios. Skills globais incluem skill-creator, skill-installer, imagegen e ferramentas de planejamento e verificação. O inventário detalhado está em skills-audit.md. A descoberta via app-server foi confirmada anteriormente e o catálogo da sessão atual confirma a disponibilidade.

| Skill | Aplicação e evidência |
|---|---|
| godot-development | Revisão das dependências de cena e simulação RefCounted. |
| idle-progression-design | Contrato de progresso offline com orçamento limitado e relógio regressivo. |
| rpg-combat-systems | Auditoria dos eventos e regras de alvo. Reutilização do motor determinístico. |
| game-testing | Validação de baseline, regressões e save descartável. |
| game-ui-ux | Feedback do progresso na cena. |
| release-engineering | Preset e validação do executável independente. |
| desktop-game-optimization | Disponível. Medições de janela pendentes. |
| pixel-art-pipeline | Disponível. Produção e revisão visual pendentes. |
| asset-license-audit | Inventário sem mídia de terceiros. Aplicar antes de importar novos recursos. |
| audio-production | Disponível. Integração de áudio pendente. |

## Ciclo visual

As dez skills passaram novamente no quick_validate.py. Godot e combate orientaram Arena como consumidor de eventos. Pixel art orientou quadros de 40 × 56 com nearest-neighbor e Néria como referência provisória. UX orientou separação dos controles compacto e expandido. Desktop orientou limitação de FPS em segundo plano e teste de minimização. Licenças orientaram o registro de origem. Testes e release produziram regressão headless, execução Win32 e capturas. Progressão e áudio continuam relevantes para etapas posteriores.

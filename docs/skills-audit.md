# Auditoria de skills

## Fontes e seleção

A documentação oficial confirma o formato com name e description e a raiz de projeto .agents/skills. O catálogo openai/skills é legado e aponta para openai/plugins. Foram pesquisadas opções Godot especializadas, incluindo godot-indie-game-skill e GodotPrompter. Os escopos incluíam multiplayer, geração de placeholders ou automação adicional. Preferi dez instruções locais estreitas com o motor e o runner já verificados. Nenhuma skill de terceiros foi instalada ou executada. [Build skills](https://learn.chatgpt.com/docs/build-skills) · [Plugins](https://github.com/openai/plugins) · [Catálogo legado](https://github.com/openai/skills) · [Godot indie game skill](https://github.com/ProfesseurHaipeng/godot-indie-game-skill)

## Ambiente

- Skills de sistema encontradas em C:/Users/giuse/.codex/skills/.system, incluindo skill-creator e skill-installer. O creator foi usado como especificação e seu quick_validate.py verificou as dez skills. O installer foi avaliado para instalação com destino local. Nenhuma importação se justificou.
- Skills locais em .codex/skills incluem writing-plans, systematic-debugging, verification-before-completion e skill-scanner. .agents/skills do perfil contém agent-browser e design-taste-frontend, entre outras. Reutilizar para planejamento, diagnóstico, verificação e auditoria conforme o gatilho.
- Plugins de imagem e automação Windows são candidatos para arte e testes de janela. Git local e runner headless cobrem os checks atuais, sem depender de GitHub, Figma ou conectores remotos.
- Workspace limpo no início em 5a09d24, sem skills versionadas. Godot portátil 4.7.2, Windows x64, Git e Python existentes. PyYAML 6.0.3 em .tools/skill-validator, wheel Windows x64 com licença MIT, instalado localmente para o validador. O jogo não depende dele.

## Catálogo local

Todas são originais, revisão inicial versionada com este documento, sob os direitos do projeto sem licença pública concedida. Local .agents/skills/<nome>/SKILL.md. Todas passaram em quick_validate.py. Descoberta confirmada com a chamada skills/list do app-server local do Codex 0.167.0-alpha.3.2, com forceReload e cwd J:/D20idlegame. A resposta listou as dez skills no caminho do projeto.

| Skill | Finalidade | Dependência operacional | Risco ou verificação pendente |
|---|---|---|---|
| godot-development | Cenas, sinais e Resources | Godot 4.7.2 | Compatibilidade ao trocar versão |
| pixel-art-pipeline | Sprites e animação | Godot e editor de imagem | Conferir quadros e legibilidade |
| rpg-combat-systems | IA e d20 | Runner headless | Divergência entre seeds ou posições |
| idle-progression-design | Campanha, loot e offline | Runner headless | Farm sem avanço e relógio regressivo |
| game-testing | Checks e regressões | PowerShell e Godot | Código de saída pode ocultar logs de erro |
| desktop-game-optimization | Janela e desempenho | Windows e PowerShell | Métricas GPU dependem do host |
| game-ui-ux | Formação, inventário e leitura | Windows e Godot | DPI e foco exigem teste visual |
| asset-license-audit | Origem e licença | Acesso à fonte primária | Origem incerta exclui o recurso |
| audio-production | SFX, loops e mixagem | Godot e editor de áudio quando necessário | Licença e clipping |
| release-engineering | Exportação e smoke test | Godot e templates oficiais | Testar instalação limpa e avisos |

As instruções locais não contêm executáveis, acessos a credenciais ou permissões adicionais. Os comandos reutilizam ferramentas do projeto.

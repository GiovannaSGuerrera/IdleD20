# Registro de trabalho

## 8 de novembro de 2026

Primeira coleta registrada às 17:51:05 e último checkpoint de código às 17:55:37, horário de São Paulo. São horários observados, sem conversão em horas efetivas. O histórico anterior não tem medição confiável.

- Auditoria em 5a09d24. Godot 4.7.2 portátil disponível, Git limpo e PyYAML ausente. Instalação do wheel PyYAML 6.0.3 na pasta .tools para o validador do creator.
- Criadas dez skills em .agents/skills, plano de produção e auditoria. quick_validate.py passou nas dez. skills/list do app-server encontrou as dez no workspace. Checkpoint 92a6c71.
- Integração em campaign/expedition.gd, gear.gd, save_store.gd e scenes/main.gd. tests/campaign.gd cobre loot, equipamento, round-trip e fallback. tests/smoke.gd cobre controles e reabertura. scripts/check.ps1 usa saves descartáveis.
- pwsh -NoProfile -File scripts/check.ps1 -Export passou. 2.000 confrontos determinísticos, 1.102 vitórias, 898 derrotas, zero falhas. Checks de campanha e cena passaram. build/D20Idle.exe abriu em Compatibility com OpenGL 3.3 na RTX 2080 e saiu com código 0. SHA-256 4E68235547D675A329FFAA0F726E6394E0186F2AB7BBA47164185595303B47F3.
- Checkpoint de código 10b0ff9. Próxima tarefa é integrar recuperação temporizada e repetição opcional, testando retomada sem duplicar recompensas.

## Continuação de 8 de novembro

Primeira coleta às 17:56:24 e registro final às 17:57:51 em São Paulo. Intervalo observado, sem estimativa de esforço efetivo.

- Retomada em 3eb5bcc e reaproveitamento da auditoria de skills.
- Alterados campaign/expedition.gd, scenes/main.gd e os testes de campanha e cena. Derrota inicia recuperação persistida e repetição opcional continua quando a equipe está pronta.
- pwsh -File scripts/check.ps1 -Export passou com 2.000 batalhas e zero falhas. O executável abriu em OpenGL e encerrou com código zero. Validado carregamento de save anterior e desligamento da repetição pelo controle.
- Commit de código 41d39d6. Próxima tarefa: calcular progresso offline com limites de tempo e simulação, sem duplicar recompensas ao reabrir.

## Auditoria e recuperação

Baseline b4ed956. Validamos as dez skills e o runner existente, auditamos os módulos, implementamos offline e corrigimos slots vazios. Exportação e smoke Windows validados em 5019bac. Próximo passo registrado em progress.md. Horas efetivas não medidas.

## Ciclo visual

Retomada em 64c25f5. Clique na build anterior avançou à fase 2 e gerou loot. Integração em scenes/arena.gd, scenes/main.gd, assets/provisional, project.godot e tests/smoke.gd. Verificação com scripts/check.ps1 -Export e automação Win32 usando save descartável. Capturas em builds/validation. Commit 31e25b5. Próximo passo em progress.md.

## 9 de novembro — redesign

Baseline 14fa022 limpo. Tema e abas adicionados em scenes/vigilia_theme.gd e scenes/main.gd, guia em data/skill_guide.gd e HUD em scenes/arena.gd. scripts/check.ps1 -Export passou. Ensaios Win32 com fixture fase 21 e cinco raridades confirmaram grade, equipar/remover e abas. O log de teste não apresentou erros. Não medimos desempenho neste ciclo. O clique no diálogo de prestígio ficou pendente.

## 11 de novembro

Continuação do redesign a partir de 1f8e796. A confirmação foi movida da janela de diálogo para a aba Prestígio, com foco inicial em Cancelar. O smoke selecionou outra formação, alterou o volume, cancelou, confirmou e reinstanciou a cena com o save descartável. Exportação e regressão de 2.000 confrontos passaram. A tentativa de clique no executável abriu a aba, mas não confirmou o fluxo completo. Sem medição de desempenho.

## 2 de dezembro — documentação visual

Reescrito `README.md` em português com resumo do jogo, passos para jogar, requisitos de Godot/exportação, salvamento, estrutura do projeto, estado alpha e links para documentação de suporte. Copiadas sete capturas de validação de `builds/validation/` para `docs/images/` para que apareçam no GitHub. Atualizado o resumo corrente em `docs/progress.md`. Verificação documental: conferidos caminhos das imagens e links locais; testes de código não executados porque esta alteração é de documentação e capturas.

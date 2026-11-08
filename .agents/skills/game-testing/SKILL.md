---
name: game-testing
description: Use para verificar regressões, integração e simulações headless no D20.
---

# game-testing

Rode pwsh -File scripts/check.ps1 e confira erros do Godot além do código de saída. O runner SceneTree atual é a referência; GUT só agrega se cobrir uma lacuna concreta. Teste saves em caminhos descartáveis e inclua corrupção e fallback. Relatórios de simulação registram sementes, tamanho da amostra, resultados, rodadas, dano, cura e loot quando disponíveis.

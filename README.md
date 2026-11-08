# D20 Idle Game

RPG idle 2D para Windows em desenvolvimento. Abra `builds/windows/D20IdleGame.exe`, escolha até três heróis distintos e clique em **Iniciar expedição**. A batalha corre automaticamente. O resultado rende XP aos participantes e a vitória libera a próxima fase.

Execute `pwsh -File scripts/check.ps1 -Export` na raiz para rodar os testes e exportar a build local. Consulte [progresso](docs/progress.md) e [limitações](docs/known-issues.md).

Uma vitória pode render equipamento. Use os seletores de herói e espaço para comparar e equipar fora do combate. A campanha é salva automaticamente.

Marque **Expedição automática** para continuar entre batalhas. Após uma derrota, a equipe se recupera por dez segundos. Desmarque para parar após a batalha atual.

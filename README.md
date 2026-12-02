# D20 Idle Game

RPG idle de fantasia medieval em 2D, feito com Godot 4.7.2. Monte uma companhia de até três heróis, prepare a formação e acompanhe expedições com combate automático.

<p align="center">
  <img src="docs/images/arena.png" alt="A companhia enfrenta um inimigo na arena 2D" width="960">
</p>

> **Estado:** alpha de desenvolvimento para Windows. As capturas mostram o estado atual do vertical slice; arte e áudio ainda são recursos de playtest, não conteúdo final.

## O que já dá para fazer

- Escolher até três dos cinco heróis e posicioná-los na frente, no meio e na retaguarda.
- Acompanhar combates automáticos com inimigos, chefes, habilidades de classe, cura, dano, efeitos e resultado ligados à simulação real.
- Avançar por fases e regiões, ganhar experiência e receber equipamentos.
- Comparar, equipar e remover itens na gestão da companhia.
- Usar repetição automática entre batalhas e recuperação após uma derrota.
- Ativar progresso offline, limitado a uma hora e a até 100 batalhas simuladas por cálculo.
- Fazer prestígio após vencer a fase 20: a campanha retorna à fase 1, concede bônus permanentes e preserva formação e equipamentos.
- Alternar entre a arena expandida, a faixa compacta e a janela flutuante; configurar posição, altura, FPS e opção sempre visível.
- Salvar a campanha localmente, incluindo formação, experiência, equipamento e preferências.

## Capturas de tela

As imagens abaixo são capturas do jogo e da janela de gestão. Os sprites dos heróis são originais, mas permanecem identificados como arte de playtest.

<table>
  <tr>
    <td align="center"><strong>Arena</strong><br><img src="docs/images/arena.png" alt="Combate automático na arena" width="440"></td>
    <td align="center"><strong>Modo compacto</strong><br><img src="docs/images/compacto.png" alt="Arena em janela compacta" width="440"></td>
  </tr>
  <tr>
    <td align="center"><strong>Formação</strong><br><img src="docs/images/equipe.png" alt="Seleção dos três heróis e posições da equipe" width="440"></td>
    <td align="center"><strong>Inventário</strong><br><img src="docs/images/inventario.png" alt="Grade de itens e painel do equipamento" width="440"></td>
  </tr>
  <tr>
    <td align="center"><strong>Habilidades</strong><br><img src="docs/images/habilidades.png" alt="Guia de habilidades da classe selecionada" width="440"></td>
    <td align="center"><strong>Prestígio</strong><br><img src="docs/images/prestigio.png" alt="Requisitos e bônus de prestígio" width="440"></td>
  </tr>
</table>

<p align="center">
  <strong>Configurações</strong><br>
  <img src="docs/images/configuracoes.png" alt="Ajustes de áudio e apresentação da janela" width="700">
</p>

## Como jogar

1. Abra **Gestão → Equipe** e escolha de um a três heróis diferentes para as posições da companhia. Salve a formação.
2. Volte à arena e clique em **Iniciar expedição**. Os heróis e inimigos lutam automaticamente; acompanhe vida, ações e resultado na cena.
3. Use **Inventário** para comparar e equipar recompensas. **Habilidades** mostra o kit da classe; **Prestígio** explica o requisito e os bônus; **Configurações** reúne áudio e apresentação da janela.
4. Ative **Expedição automática** para continuar entre batalhas. Uma derrota inicia a recuperação da equipe. O progresso offline é opcional.

Os rótulos e controles do jogo estão em português. Use o mouse para selecionar heróis, abas e itens.

## Rodar no Windows

### Requisitos

- Windows x64.
- Godot **4.7.2**. Para gerar o executável, instale também os templates de exportação Windows correspondentes.
- PowerShell 7 (`pwsh`) para o comando de validação e exportação.

### Abrir no editor

Clone o repositório e importe `project.godot` no Godot:

```powershell
git clone https://github.com/GiovannaSGuerrera/IdleD20.git
cd IdleD20
```

No Godot, abra `project.godot` e execute o projeto com **F5**. A tecla **F6** executa a cena que estiver aberta no editor.

### Validar e exportar

Na raiz do projeto, execute:

```powershell
pwsh -File scripts/check.ps1 -Export
```

O comando roda as verificações automatizadas e exporta `builds/windows/D20IdleGame.exe`. A pasta `builds/` é ignorada pelo Git: o executável não acompanha o clone e precisa ser gerado localmente.

## Salvamento e progresso offline

A campanha é salva no diretório de dados do usuário do Godot, no arquivo `user://expedition.json`. O formato é versionado e possui verificação de integridade e cópia de segurança. O progresso offline precisa ser ativado pelo jogador; o cálculo considera no máximo uma hora e 100 batalhas.

## Tecnologias e organização

- **Engine:** Godot 4.7.2, GDScript, renderer Compatibility/OpenGL.
- **Combate:** simulação determinística com sementes explícitas, separada da renderização.
- **Testes e exportação:** PowerShell e Godot headless, com runner em `scripts/check.ps1`.

| Pasta | Conteúdo |
| --- | --- |
| `campaign/` | Expedição, salvamento, recuperação e progresso offline |
| `combat/` | Regras e simulação de batalha |
| `data/` | Heróis, habilidades, regiões e equipamentos |
| `scenes/` | Arena, janelas, interface e áudio sintetizado |
| `assets/` | Sprites e recursos do jogo; arte de personagem atual é de playtest |
| `tests/` | Testes de combate, campanha e cena |
| `docs/` | Game design, validação, limitações, arte e compatibilidade |

## Estado e próximos passos

No checkpoint `64a309c`, a regressão documentada inclui simulação de 2.000 confrontos, testes de campanha e smoke test da cena. A exportação Windows foi gerada; a revisão completa por cliques no executável ainda tem etapas pendentes.

O jogo **não está declarado pronto para comercialização**. Permanecem pendentes playtest humano, revisão auditiva, refinamento de animações, validação prolongada de estabilidade e testes de DPI/monitores. Consulte:

- [Progresso do projeto](docs/progress.md)
- [Pendências conhecidas](docs/known-issues.md)
- [Relatório de validação](docs/final-validation-report.md)
- [Design do jogo](docs/game-design.md) · [Balanceamento](docs/balance.md)
- [Compatibilidade desktop](docs/desktop-compatibility.md)
- [Proveniência e licenças de assets](docs/asset-licenses.md)
- [Roteiro de teste alpha](COMO_TESTAR_ALPHA.md)

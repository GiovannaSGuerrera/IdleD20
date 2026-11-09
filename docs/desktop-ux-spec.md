# Desktop companion

A cena Vigilia mantém um único Expedition, Timer, Arena e GameAudio. Battle continua independente. SaveStore permanece responsável pelo progresso. DesktopWindow muda somente geometria, transparência e preferências.

- Faixa inferior em 65% da área útil, com altura de 160 e alinhamento configurável. Limitar geometria à área útil.
- Flutuante sem bordas, arraste e alça explícitos, fundo por pixel quando suportado. Sem recorte por polígono.
- Gerenciamento reaproveita os controles da cena e abre uma janela nativa com a arena ativa. A visualização expandida anterior permanece acessível.
- Validar troca em batalha e reabertura no Windows antes de declarar aceite.

Referências públicas de UX: [TBH](https://store.steampowered.com/app/3678970/TBH_Task_Bar_Hero/) para uma presença horizontal discreta; [War of Genesis](https://store.steampowered.com/app/4891320/WoG_War_of_Genesis_Idle_Loot/) para sobreposição leve. Aplicação desses princípios é uma decisão de projeto. [API de overlay da Godot](https://docs.godotengine.org/en/4.6/tutorials/ui/creating_applications.html).

## Redesign de 9 de novembro

Gestão agora usa cinco abas com um conjunto único de controles. Equipe permite guardar formação fora da batalha. A grade de inventário filtra por herói e espaço, sinaliza raridade por cor e mantém candidato e equipado lado a lado. Habilidades é um guia das quatro ativas e duas passivas existentes. Prestígio mostra requisito, bônus atual e próximo. Configurações reúne modo, alinhamento, altura, FPS e áudio. Flutuante continua interativo dentro do retângulo; não foi ativada passagem seletiva, para manter a interação previsível.

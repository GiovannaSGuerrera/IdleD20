# Desktop companion

A cena Vigilia mantém um único Expedition, Timer, Arena e GameAudio. Battle continua independente. SaveStore permanece responsável pelo progresso. DesktopWindow muda somente geometria, transparência e preferências.

- Faixa inferior em 65% da área útil, com altura de 160 e alinhamento configurável. Limitar geometria à área útil.
- Flutuante sem bordas, arraste e alça explícitos, fundo por pixel quando suportado. Sem recorte por polígono.
- Gerenciamento reaproveita os controles da cena e abre uma janela nativa com a arena ativa. A visualização expandida anterior permanece acessível.
- Validar troca em batalha e reabertura no Windows antes de declarar aceite.

Referências públicas de UX: [TBH](https://store.steampowered.com/app/3678970/TBH_Task_Bar_Hero/) para uma presença horizontal discreta; [War of Genesis](https://store.steampowered.com/app/4891320/WoG_War_of_Genesis_Idle_Loot/) para sobreposição leve. Aplicação desses princípios é uma decisão de projeto. [API de overlay da Godot](https://docs.godotengine.org/en/4.6/tutorials/ui/creating_applications.html).

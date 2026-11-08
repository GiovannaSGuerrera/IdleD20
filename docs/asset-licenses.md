# Licenças

A fundação usa controles e fonte padrão do Godot. Nenhuma imagem externa incorporada. [Licenciamento do Godot](https://godotengine.org/license/)

As seis folhas SVG em assets/provisional foram desenhadas para o projeto e rasterizadas pelo importador Godot. O cenário é desenhado em scenes/arena.gd. Nenhum material externo foi usado. Esses recursos são provisórios.

A folha assets/heroes/neria-playtest.png foi criada para o projeto com ImageGen, sem imagens de referência externas. O script scripts/prepare-neria.py recorta e normaliza a folha com Pillow. Nenhuma imagem do Pinterest foi usada. A folha é uma versão de playtest.

As quatro novas folhas em assets/heroes e os cinco sprites em assets/enemies foram produzidos com ImageGen a partir de descrições originais, sem referências visuais externas. As folhas de heróis foram normalizadas com scripts/prepare-hero-atlas.py e Pillow. Arte de playtest.

A folha enemies/animated-playtest.png foi gerada com ImageGen a partir de descrições originais e normalizada com a opção --enemies. Sons são sintetizados por scenes/game_audio.gd com osciladores e envelopes, sem amostras externas.

O ajuste alpha usa os mesmos sinais de áudio sintetizados no código. Não incorpora novas amostras, músicas ou arte externa.

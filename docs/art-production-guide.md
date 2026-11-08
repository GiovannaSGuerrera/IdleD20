# Padrão visual de produção

Néria é a referência técnica de playtest. A inspeção dos 28 limites alfa confirmou o piso y=124 em todas as células. Alturas de idle são 90 px. A caminhada varia 1 px em altura. Ataque, dano, morte e vitória mudam a silhueta deliberadamente. Há variação de contorno do cajado e da capa; ainda requer revisão quadro a quadro antes da arte comercial.

- Atlas RGBA, quatro colunas e sete linhas, 128 × 128 px por célula. Pivô (64, 124). Ordem idle, caminhada, ataque, habilidade, dano, morte, vitória.
- Corpo adulto de seis a sete cabeças. Altura de idle alvo de 90 px, tolerância de ±6 px antes de revisar no jogo. Sem suavização na escala de exibição.
- Luz superior quente, sombra fria e contorno escuro. Reservar o maior contraste para rosto e equipamento de função. Preferir 12–24 cores dominantes por herói, sem quantizar a folha automaticamente.
- Detalhes estruturais de 1–3 px, com blocos maiores para separar arma, manto e membros no compacto. Revisar no tamanho nativo.
- Não usar efeitos para esconder a silhueta. Dano e morte devem preservar o contato com o piso. Manter o último quadro da morte até a próxima batalha e o da vitória até a próxima expedição.

A validação geométrica confirmou 140 células ocupadas, todas com piso y=124. Alturas de idle de Aurel 88–90, Ione 87–91, Néria 90, Sira 87–91 e Téo 88–91 px. Essa checagem mede limites alfa; ajustes finos de mãos, armas, volumes e posição lateral ainda exigem revisão manual.

Revisão visual dos 140 quadros em folhas de contato com linha do piso: equipamento e silhuetas se mantêm reconhecíveis; há variações menores de cabelo, arma e contorno que ainda pedem retoque. A folha inimiga usa cinco linhas por quatro poses. Espera, ataque, recuo e queda são poses próprias, com a mesma origem do piso. As capturas Windows confirmam escala em combate, mas não cobrem todas as transições.

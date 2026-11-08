# Arquitetura

O motor headless resolve ações e emite eventos de domínio. A cena cuida de visualização e controles. Campanha e persistência serão módulos independentes.

Expedition coordena o estado confirmado, Gear define famílias e bônus, e SaveStore codifica snapshots versionados com checksum e backup. A cena inicia expedições e traduz eventos para o jogador.

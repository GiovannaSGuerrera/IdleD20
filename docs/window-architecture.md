# Arquitetura de janelas

DesktopWindow controla a janela raiz e a área útil do monitor. A arena e o temporizador ficam nessa janela ao alternar. A gestão move os mesmos controles para uma única janela nativa rolável. Fechar a gestão devolve os controles ao expandido. A confirmação de prestígio acompanha o painel.

As preferências são um dicionário opcional dentro do save existente. Saves anteriores continuam abrindo no expandido. A posição e tamanho flutuantes são coletados na gravação e limitados à área útil na restauração. O teste de mudança de área útil é periódico. A janela principal nunca é recriada pela alternância.

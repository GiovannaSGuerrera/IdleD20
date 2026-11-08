---
name: release-engineering
description: Use para exportar, empacotar e validar builds Windows do D20.
---

# release-engineering

Use o editor e templates com a mesma versão em .tools e rode pwsh -File scripts/check.ps1 -Export. Inicie o executável com log explícito, confira códigos de saída e erros e teste fora da pasta de fontes. Inclua licença Godot e avisos exigidos. Registre commit, SHA-256, arquitetura e resultados do smoke test antes de distribuir.

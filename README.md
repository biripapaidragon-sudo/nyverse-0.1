# NYVERSE

Projeto de RPG de fantasia desenvolvido no Roblox, ambientado em Nythera.

## Objetivo

Construir um mundo de fantasia explorável, com regiões distintas, essências, personagens originais, combate, missões, coleta, criação de itens e progressão.

## Estrutura

- `Game/World/Generators/`: geradores de terreno e regiões para Roblox Studio.
- `Game/Systems/`: sistemas de jogo (combate, missões, inventário, essências).
- `Game/Characters/`: dados e recursos dos personagens.
- `Game/UI/`: interfaces.
- `docs/`: arquitetura, decisões e fluxo de trabalho.

## Estado atual

Este repositório está começando a receber os arquivos do projeto. O gerador medieval existente foi preservado em `Game/World/Generators/NYVERSE_Medieval_Region_V1.lua` como baseline, não como mapa final aprovado.

O instalador V1.3 do jogo principal ainda não foi importado nem modificado. Não substitua os scripts existentes do projeto Roblox sem revisão e backup.

## Como testar o gerador medieval

1. Faça uma cópia de segurança do projeto no Roblox Studio.
2. Abra a cópia em modo Edit, não em Play.
3. Abra View → Command Bar.
4. Copie o conteúdo do gerador Lua e execute uma vez.
5. Verifique o Output e teste terreno, colisões, rio, ponte, vila e castelo.

O gerador recria somente `Workspace.NYVERSE_MedievalRegion` e limpa o terreno dentro da área reservada descrita no próprio script. Revise o código e teste numa cópia antes de usar no projeto principal.

## Regra de desenvolvimento

Mudanças devem ser pequenas, versionadas e documentadas. Nunca apagar ou substituir sistemas existentes sem inspecionar dependências e preservar backup.

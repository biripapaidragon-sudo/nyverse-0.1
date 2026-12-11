# Fluxo Roblox Studio ↔ GitHub

## Fonte de verdade

O GitHub guarda os scripts versionados e a documentação. O Roblox Studio executa e testa a experiência. O conector GitHub não abre nem controla a interface do Roblox Studio.

## Regras de segurança

- Trabalhar primeiro em uma branch de desenvolvimento.
- Nunca usar comandos genéricos que limpem Workspace inteiro.
- Geradores devem criar uma pasta raiz própria e remover somente essa pasta.
- Limpeza de Terrain deve ficar limitada a uma região explicitamente reservada.
- Antes de editar scripts centrais, inspecionar o conteúdo atual e registrar backup.
- Não sobrescrever instaladores, dados, menu ou criador de personagem por conveniência.

## Ciclo de cada mudança

1. Inspecionar arquivos e dependências.
2. Criar uma branch ou commit isolado.
3. Alterar um escopo pequeno.
4. Revisar sintaxe e riscos.
5. Testar no Roblox Studio em uma cópia.
6. Registrar resultado, erros e limitações.
7. Integrar a mudança somente após validação.

## Testes manuais mínimos para o mapa

- Spawn em posição segura.
- Caminhar por todas as estradas.
- Cruzar a ponte e entrar/sair do rio.
- Verificar colisões das muralhas e do portão.
- Subir e descer escadas e torres.
- Verificar se telhados e passarelas estão conectados.
- Conferir Output e desempenho com vegetação e construções carregadas.

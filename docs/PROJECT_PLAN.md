# Plano de desenvolvimento da NYVERSE

## Visão do jogo

RPG de fantasia em mundo aberto no planeta Nythera. A experiência deve priorizar exploração, identidade visual forte, combate legível e progressão com propósito.

## Direção de arte

A região medieval deve ter uma paleta variada e natural:
- pedra calcária e granito em tons quentes;
- telhados terracota e madeira escura;
- vegetação verde em diferentes valores;
- detalhes em dourado envelhecido, azul-petróleo e marfim;
- roxo reservado a elementos mágicos e identidade de personagens, sem dominar o cenário.

Arquitetura deve respeitar escala, gravidade, continuidade estrutural e silhuetas claras. Torres precisam se conectar às muralhas; telhados, ameias, passarelas e escadas devem formar construções completas.

## Primeira região: reino medieval

1. Terreno: colinas, vale, rio, margens navegáveis e clareiras.
2. Castelo: muralhas contínuas, torres conectadas, portão fortificado, pátio e interiores planejados.
3. Vila: praça, casas, estalagem, mercado e caminhos.
4. Pontos de interesse: ruínas, santuário e locais de coleta.
5. Gameplay: quadro de pistas como protótipo; depois sistema de missões persistente, NPCs e criaturas.

## Sistemas de gameplay (ordem sugerida)

1. Movimento básico, câmera, saúde e stamina.
2. Interação e prompts.
3. Inventário e coleta.
4. Missões com objetivos e persistência.
5. Combate básico e IA de criaturas.
6. Essências e habilidades.
7. Progressão, recompensas e salvamento.

## Critérios de qualidade

- Nenhum objeto estrutural flutuando ou atravessando outro sem intenção artística.
- Colisões testadas em escadas, portas, pontes e interiores.
- Materiais e cores coerentes com a região.
- Vegetação não invade edifícios nem bloqueia caminhos.
- Otimização: evitar milhares de Parts desnecessárias; agrupar, reutilizar módulos e testar streaming.
- Todo sistema novo deve declarar dependências, local de instalação e forma de teste.

## Estado e limitações

O gerador medieval V1 é um ponto de partida procedural. Ainda precisa de revisão visual e teste dentro do Roblox Studio. Não contém um sistema completo de missões, NPCs com IA, combate ou salvamento de progresso.

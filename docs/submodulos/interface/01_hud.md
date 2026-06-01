# Submódulo 22.1 — HUD

Módulo pai: 22 — Interface, Gráficos e Manual do Jogador
Referência: Documento mestre seção 26 e módulo oficial 22.

## Objetivo

Informações principais de tempo, caixa, renda e patrimônio.

## Estado atual

- Parcial funcional.
- O HUD ativo do 22A é composto por `TopBar` e `BottomStatusBar`, coordenados pelo `UIManager`.
- O `DashboardPanel` abre como primeira tela do dock esquerdo para dar leitura operacional ampla sem depender de `MainHUD`.
- `TopBar` exibe indicadores compactos com ícones: caixa, patrimônio, renda, ativos, data completa e o comando `Avançar Dia`.
- `BottomStatusBar` exibe estado legal, alertas, NPCs e resumo do dia com rótulos visuais legíveis.
- `TopBar` e `BottomStatusBar` são barras estreitas; não criam overlay de tela inteira.
- A aparência de película lateral foi corrigida nos docks recolhidos, ocultando o fundo dos docks quando fechados.
- `MainHUD.tscn` e `main_hud.gd` foram removidos do projeto ativo; menções restantes são apenas históricas.
- Assets, áudio, gráficos, relatórios e manual ainda não estão implementados.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Continuar refinando contraste e densidade das barras sem ocupar o mapa como película.
- Manter o Dashboard como índice operacional do backend até os painéis dedicados existirem.
- Integrar filtros de visão de cidade/região quando o Navigator do IP for criado.
- Criar gráficos e relatórios.
- Criar manual progressivo e sistema de créditos/licenças de assets.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.

# Submódulo 7.2 — Vocação residencial

Módulo pai: 7 — Vocação Regional e Localização
Referência: Documento mestre seção 10 e módulo oficial 7.

## Objetivo

Adequação para casas, condomínios e prédios residenciais.

## Estado atual

- Parcial funcional.
- Empreendimentos residenciais usam `ideal_vocation` e `recommended_class` no `LocationVocationFitProcessor`.
- A vocação dinâmica do bairro (`dynamic_regional_vocation`) pode tornar a escolha residencial adequada, neutra ou ruim.
- O fator de localização residencial entra na valorização anual do imóvel e no risco, mas não multiplica a renda mensal operacional para preservar a regra de reajuste anual de aluguel.
- O painel do lote mostra a adequação do empreendimento residencial selecionado.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Explicar no painel os motivos específicos de adequação residencial.
- Integrar ocupação e perfil de renda regional em recomendações mais profundas.
- Conectar consultores/dados de mercado para leitura residencial avançada.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.

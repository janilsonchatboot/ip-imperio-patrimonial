# Submódulo 15.1 — Órgãos físicos no mapa

Módulo pai: 15 — Sistema de Governança Patrimonial
Referência: Documento mestre seção 18.

## Objetivo

Prefeitura, tribunal, agência reguladora e instituições.

## Estado atual

- Parcial visual.
- O módulo de governança já tem regras mensais em código.
- O mapa já cria órgãos institucionais na camada `StrategicLandmarks`.
- `nova_esperanca` recebe `Landmark_Governo_Imperial_Local`, representando um posto local do Governo Imperial no primeiro bairro desbloqueado.
- Bairros estratégicos recebem órgãos principais, como Agência Tributária, Tribunal Patrimonial, Agência de Concessões, Cartório, Junta de Regularização, Fiscalização, Mediação, Câmara de Títulos e Unidade de Execução.
- Bairros sem órgão principal recebem uma `Unidade Distrital do Império`.
- Esses prédios são visuais e institucionais nesta fase: não consomem UPT e não são lotes econômicos.
- Os órgãos de governança já são clicáveis por raycast no mapa e abrem o popup `GovernanceDetailDialog`, com leitura institucional do órgão, bairro, estado legal, reputação, contas pendentes e funções relacionadas ao Império.
- O painel genérico de Governança no `RightDock` possui atalho `Detalhes do Império` para a mesma janela institucional.
- Esses órgãos ainda não executam casos de fiscalização, acordos, processos e concessões sozinhos; por enquanto são pontos de leitura e navegação institucional.

## Direção territorial

- Bairro inicial/desbloqueado: posto local do Governo Imperial, usado para comunicar presença institucional básica.
- Bairros comuns: unidade distrital menor, para presença básica do Império.
- Bairros nobres, centrais e estratégicos: órgãos principais distribuídos por função territorial.
- A criação de interações completas deve acompanhar desbloqueio territorial e maturidade do mapa, sem antecipar todo o poder institucional logo no início.
- Guia histórico: `../../../01_documentacao/historico/guias/20260603_guia_orgaos_governo_mapa_HISTORICO.md`.

## Integrações esperadas

- Núcleo do jogo para ciclo mensal/anual, eventos e persistência.
- Participantes para caixa, patrimônio, renda, reputação, limites e estado legal.
- Mapa, regiões e UPT quando houver impacto territorial.
- NPCs quando a regra puder afetar competição, rivalidade, parceria ou falência.
- Notificações e Gazeta quando o evento precisar ficar visível ao jogador.

## Pendências

- Conectar órgãos a casos de governança, acordos, processos e concessões.
- Integrar esses pontos com Gazeta, notificações e histórico institucional.
- Evoluir cada órgão para funções próprias quando os processadores correspondentes estiverem prontos.

## Critério de conclusão

Este submódulo estará pronto quando tiver dados persistidos, regra executável, efeito econômico ou visual claro, integração mínima com UI/notificações quando aplicável e documentação atualizada com o comportamento real implementado.

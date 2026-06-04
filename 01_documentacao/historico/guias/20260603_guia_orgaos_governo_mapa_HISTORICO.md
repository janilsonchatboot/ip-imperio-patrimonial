# Histórico — Guia de implementação dos órgãos do Governo Imperial no mapa

Origem: `docs/submodulos/governanca/guia_implementacao_orgaos_mapa.md`
Data de arquivamento: 2026-06-03

## Motivo do arquivamento

O guia saiu do estado de plano e virou implementação funcional:

- órgãos do Governo Imperial distribuídos em `StrategicLandmarks`;
- posto local no bairro inicial;
- órgãos principais em bairros estratégicos;
- unidades distritais em bairros sem órgão principal;
- órgãos `governance_*` clicáveis;
- `GovernanceDetailDialog` aberto pelo clique no mapa;
- atalho `Detalhes do Império` no painel Gov.

O estado ativo passa a ser documentado nos submódulos de governança e no status dos módulos.

## Decisão implementada

Os órgãos do Governo Imperial não ficam todos agrupados em um único bairro.

A regra visual oficial é uma rede institucional distribuída:

- cada bairro tem presença institucional visível;
- bairros comuns recebem uma `Unidade Distrital do Império`;
- bairros centrais, nobres ou estratégicos recebem órgãos principais;
- o bairro inicial recebe apenas um posto local simples.

## Distribuição inicial preservada

| Prédio / órgão | Bairro | Função visual |
|---|---|---|
| Posto local do Governo Imperial | Nova Esperança | presença institucional inicial |
| Cartório / Registro de Imóveis | Jardim das Palmeiras | propriedade, escritura e registro |
| Junta de Regularização Patrimonial | Vale Verde | regularização e expansão urbana |
| Departamento de Fiscalização Empresarial | Centro Imperial | fiscalização de empresas |
| Agência Tributária Imperial | Lagoa Clara | impostos, obrigações e auditoria |
| Agência de Concessões e Serviços Essenciais | Porto Azul | concessões, utilidades e infraestrutura |
| Tribunal Patrimonial | Alto do Farol | processos, penalidades e estado legal |
| Centro de Mediação e Acordos | Rio Claro | acordos, renegociação e solução institucional |
| Câmara de Títulos e Mérito Social | Ponta Dourada | títulos, prestígio e mérito institucional |
| Unidade de Execução e Leilões Forçados | Recanto das Pontes | execução, leilão forçado e recuperação |

## Regra de arquitetura preservada

O mapa só desenha e expõe pontos territoriais.

Regras de auditoria, multa, concessão, acordo, processo, execução e reputação continuam em processadores próprios dos módulos 15, 16, 19 e 13. `GameState` permanece orquestrador fino.

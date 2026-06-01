# Comparativo de Referência — Monopoly Tycoon x IP

Fonte de referência: `Monopoly Tycoon.pdf` na raiz do projeto.
Uso no IP: inspiração de organização, clareza visual e fluxo de decisão. As regras do IP continuam prevalecendo quando já forem mais completas ou mais alinhadas à proposta patrimonial brasileira/fictícia.

## Princípio de adaptação

O IP não deve copiar sistemas do Monopoly Tycoon de forma literal. O manual serve como régua mínima de legibilidade e organização: se um jogo antigo já entregava visão de cidade, comparação de jogadores, painéis claros, leilões compreensíveis e dados de negócios, o IP não pode entregar essas mesmas áreas de forma mais confusa.

Ao adaptar uma ideia, aplicar a seguinte ordem:

1. Reaproveitar a regra já documentada no IP.
2. Adaptar o conceito à economia patrimonial, UPT, reputação, NPCs, leilões e Gazeta.
3. Evitar microgerenciamento que não seja central ao IP.
4. Transformar bons fluxos de interface em painéis, docks, filtros, comparadores e tooltips.

## Mapa de correspondência

| Manual Monopoly Tycoon | IP existente | Decisão para o IP |
|---|---|---|
| City View, Block View e Business View | Módulos 3, 6, 7, 22A; mapa clicável; painel regional; painel de lote | Adaptar como modos/visões do IP: visão de cidade/regiões, visão de lote/ativo e visão de negócio/carteira. Não precisa copiar a câmera, mas precisa organizar a informação melhor que um painel único. |
| Navigator / minimapa | Mapa, regiões, UPT, docks do 22A | Planejar navegador do mapa com filtros por dono, vocação, demanda, leilão, obra e bloqueio. |
| Player Comparison Panel | Participantes, NPCs, reputação, patrimônio, renda, ranking futuro | Adaptar como painel de comparação entre jogador e 12 NPCs: caixa, patrimônio, renda, lotes, obras, reputação, dívidas, concessões e títulos. |
| Multi-Purpose Panel | `UIManager`, `PanelRegistry`, `LeftDock`, `RightDock`, `LotInfoPanel` | O IP deve usar painéis contextuais por dock, não um painel solto opaco. O painel de lote deve ser a entrada para compra, leilão, construção, reforma e dados de vocação. |
| Citizens / movimento de consumidores | População, demanda, ocupação, empregos, crescimento urbano | Já existe com mais profundidade no IP. Usar o manual apenas como lembrete de que demanda precisa ficar visível ao jogador. |
| Leasing / Auctions | Módulo 13 e regras de leilões | O IP já é mais completo: leilão público imperial, privado, forçado, concessão, prazos e vendedor. Manter regras do IP. |
| Prestige por bloco | Reputação, vocação, classe, UPT, demanda, estados visuais | Adaptar como valorização/reputação regional, qualidade do ativo, manutenção, degradação e impacto urbano. |
| Shopping centers / negócios complementares | Negócios, catálogo, vocação, demanda comercial | Adaptar como sinergia entre ativos e vocação regional. Não copiar shopping como regra obrigatória. |
| Apartments | Terrenos, imóveis residenciais, capacidade residencial, ocupação | Já existe no IP via capacidade residencial/ocupação. Melhorar interface e efeitos de renda quando o módulo avançar. |
| Utility companies | Utilidades, concessões, governança, leilões | Já documentado no IP, mas implementação ainda parcial. Adaptar via concessões raras, tarifas, fiscalização e benefícios regionais. |
| Railroads / transportes | Mapa, infraestrutura, turismo, logística, apoio transportes | Adaptar como infraestrutura regional: ferrovias, porto, aeroporto, logística e turismo, conforme documentos do IP. |
| Event Messages | EventBus, NotificationManager, Gazeta | Já existe a base. Evoluir para mensagens mais claras, filtradas por gravidade e com histórico consultável. |
| Chance Cards | Gazeta, eventos econômicos/sociais, oportunidades, riscos | Adaptar como eventos do mundo e oportunidades, não como cartas copiadas. Pode inspirar UI de eventos temporários. |
| Game Objectives / scenarios | Módulo 23, finais, vitória e derrota | Documentado, ainda não implementado. Usar como referência de clareza de objetivos, não de regras. |
| Tutorials / hotkeys / progressive help | Manual progressivo, tooltips, menus | Implementar como ajuda contextual integrada ao 22A, não como manual externo pesado. |
| Retail stock, spoilage e business hours | Negócios, maturação, demanda, utilidades, ciclos econômicos | Adaptar parcialmente: usar operação por ciclo, demanda, consumo, horário/regime operacional e risco. Evitar estoque diário detalhado para todo negócio no MVP. |

## Adaptações recomendadas para UI 22A

### Visões principais

- **Visão Cidade**: mapa com filtros de dono, leilão, obra, bloqueio, vocação, demanda, UPT e degradação.
- **Visão Região**: painel regional com população, ocupação, empregos, demanda, crescimento, risco e oportunidades.
- **Visão Lote/Ativo**: painel contextual com dono, valor, vocação, classe, UPT, renda, estado visual, ações disponíveis e histórico curto.
- **Visão Negócio/Carteira**: lista comparável de ativos por renda, maturidade, risco, localização e exigências profissionais.
- **Visão Concorrência**: comparação do jogador com os 12 NPCs por patrimônio, caixa, renda, ativos, reputação e áreas de atuação.

### Padrão mínimo de organização

- Todo painel novo deve passar por `UIManager` e `PanelRegistry`.
- Docks devem ter função clara: ações/contexto no lado esquerdo, informações estratégicas no lado direito.
- Painéis não devem cobrir o mapa como película permanente.
- Textos devem manter contraste alto sobre fundo escuro.
- Seleção de lote deve continuar legível e consistente com a cor azul definida para seleção do jogador.
- Cor do dono deve ser visível em lotes e negócios dos NPCs sem esconder o estado do ativo.
- A comparação de NPCs precisa usar as cores oficiais dos 12 NPCs.

## Adaptação de lojas, estoque e horário

O manual trata lojas como operação de varejo detalhada: estoque, reposição, deterioração e horários de funcionamento. No IP, esse modelo deve virar um sistema patrimonial mais amplo:

- **Regime operacional**: diurno, noturno, turístico, essencial, corporativo ou sazonal.
- **Capacidade operacional**: derivada de UPT, porte do negócio, profissionais e infraestrutura regional.
- **Demanda atendida**: calculada por população, vocação, ocupação e concorrência.
- **Custo variável**: utilidades, manutenção, equipe, impostos e eventuais suprimentos.
- **Risco operacional**: baixa demanda, falta de profissional, degradação, multa, escândalo ou evento econômico.
- **Maturidade**: já existente em `property_types.csv`, deve continuar sendo a base de crescimento do ativo.

Isso preserva a inspiração do manual sem transformar o IP em um simulador de estoque por produto.

## Pendências derivadas

- Criar painel de comparação de participantes/NPCs no 22A.
- Criar filtros visuais de mapa inspirados no Navigator.
- Evoluir `LotInfoPanel` para painel contextual completo de lote/ativo.
- Criar painel de carteira com comparação por renda, risco, maturidade e localização.
- Documentar e implementar regime operacional simplificado no Módulo 8.
- Ligar utilidades/concessões a custos e benefícios reais do negócio.
- Criar ajuda progressiva por tooltip/manual contextual.
- Atualizar documentos antigos que ainda tratam `MainHUD`/`PanelManager` como arquitetura principal.

# Ordem de Implementação — IP

Status: oficial
Função: guia executivo de implementação
Última atualização: 2026-12-24

Este é o guia oficial de sequência prática. Ele deve ser usado junto com `PAINEL_IP.md` e `docs/status_modulos_implementacao.md`.

## Regra de uso

- Este arquivo define o próximo bloco de implementação.
- `PAINEL_IP.md` ajuda a localizar módulos, docs, dados e validação.
- `docs/status_modulos_implementacao.md` registra o estado detalhado por módulo.
- Checklists antigos, como `MVP.md` e `issues_todo.md`, são históricos e não devem guiar implementação ativa.

## Estado consolidado do MVP

O MVP já possui:

- núcleo de calendário, ciclo mensal, eventos, persistência e processadores especializados;
- `GameState` como orquestrador fino, sem concentrar regra de domínio nova;
- jogador e 12 NPCs como participantes reais;
- mapa 50x40 com UPT v0.3, 22 bairros, lotes clicáveis e modos visuais;
- malha viária básica no mapa com ruas locais, avenidas e acessos especiais;
- bairro inicial em leitura visual parcial: setores de 25%, quadras por função, rótulo contextual e marcos urbanos clicáveis;
- expansão territorial bairro por bairro, começando pelo bairro mais barato;
- terrenos, compra, leilão público, construção, obra em andamento e renda mensal;
- dashboard, docks, painéis contextuais e seletor de modo do mapa na UI 22A;
- notificações toast sem ruído de "Novo dia" durante aceleração;
- banco/crédito MVP, governança básica, penalidades iniciais, profissionais MVP e reputação básica;
- Gazeta básica e painéis para contas, extrato, carteira, região, NPCs, leilões, banco, equipe e governo;
- suíte GUT registrada em `README_TESTS.md` (303 testes e 2371 asserts em 2026-06-05), além de pytest 22/22; CI no GitHub roda contratos CSV/JSON, pytest e GUT em push/PR.

## Prioridade atual

### 1. Módulo 3 — Mapa visual e expansão territorial

Objetivo: fazer a interface do mapa refletir melhor as regras já existentes de bairro, UPT e expansão.

Tarefas:

1. ✅ Implementar estado visual de liberação por bairro:
   - bloqueado;
   - em prévia;
   - projeto disponível;
   - projeto ativo;
   - liberação parcial;
   - liberado;
   - maduro.
2. ✅ Exibir esse estado no modo `Expansão` do mapa.
3. ✅ Melhorar rótulos de bairro para não cortar nomes em duas linhas.
4. ✅ Ligar o painel regional ao estado territorial real do bairro (estado de expansão e percentual liberado nas linhas e no detalhe).
5. ✅ Criar histórico persistente de desbloqueios concluídos (`map.region_unlock_history`, derivado de saves antigos).
6. ✅ Adicionar testes de regressão para os estados visuais territoriais (`tests/test_map_expansion_block.gd`).
7. ✅ Evoluir a malha viária de bandas simples para ruas/quadras mais legíveis, mantendo ruas não clicáveis e ligadas a projetos de desbloqueio.
8. Usar as referências visuais oficiais da raiz:
   - `333.png` como referência principal do mapa jogável;
   - `111.png` como referência de macrovisão e expansão territorial.
9. Converter essas referências em implementação progressiva: bairros reconhecíveis, ruas/avenidas, zonas por vocação, marcos estratégicos, labels seletivos e expansão bairro por bairro.
10. ✅ Aplicar guia do bairro inicial:
   - setores de liberado/próxima abertura/bloqueado;
   - quadras por vocação/uso dominante;
   - bloqueados dentro do bairro sem película;
   - rótulo contextual do bairro;
   - marcos urbanos não econômicos clicáveis.
11. Aplicar guia ativo de refinamento visual do bairro inicial:
   - ruas e calçadas com hierarquia visual;
   - miolos de quadra menos repetitivos;
   - marcos locais integrados à malha;
   - rótulos mais discretos;
   - bloqueados e próxima abertura mais claros.
12. ✅ Fechamento do bloco do mapa em 2026-12-24: histórico de desbloqueios, painel regional ligado ao estado real, dica de controles e testes de regressão.
13. Próximo refinamento do Módulo 3:
   - expansão do padrão do bairro inicial para o próximo bairro liberado;
   - foco territorial a partir de outros painéis;
   - refinamento estético das ruas.

Fonte de detalhe:

- `docs/modulos/mapa.md`
- `docs/submodulos/mapa/10_mapa_visual.md`
- `docs/submodulos/mapa/13_organizacao_bairros_quadras.md`
- `docs/submodulos/mapa/11_desbloqueio_bairros_projetos.md`
- `docs/submodulos/mapa/plano_implementacao_mapa_visual.md`
- `docs/submodulos/mapa/guia_refinamento_visual_bairro_inicial.md`

### 2. Módulo 7/8 — Vocação, localização e catálogo

Objetivo: fazer classe, vocação e tipo de negócio afetarem melhor renda, ocupação e recomendação.

Tarefas:

1. Aplicar vocação regional na performance dos ativos.
2. Aplicar classe S/A/B/C/D na ocupação e no risco.
3. Separar recomendação por tipo de empreendimento.
4. Mostrar no painel de lote se o ativo escolhido combina com a região.
5. Validar impactos em testes de receita/balanceamento.

### 3. Módulo 13/14 — Leilões e decisões de NPC

Objetivo: evoluir a competição sem inflar o `GameState`.

Tarefas:

1. ✅ Extrair cobertura de lances de NPC para processador/helper de NPC.
2. Avançar leilão privado.
3. Preparar leilão forçado para penalidades futuras.
4. Registrar eventos relevantes na Gazeta e notificações.

### 4. Módulo 17 — Profissionais

Objetivo: fechar o MVP operacional de profissionais.

Tarefas:

1. ✅ UI de contratação/demissão na página Equipe da Central de Gestão, com detalhe do profissional.
2. ✅ Exibir custo mensal e bônus por profissional.
3. ✅ Integrar custo automático ao ciclo mensal (boleto operacional recorrente).
4. Adicionar notificações úteis sem excesso de ruído.
5. ✅ Manter contratação/demissão no `ProfessionalProcessor`, com `GameState` apenas aplicando resultado e emitindo eventos.

### 5. Módulos 15/16/19 — Governança, penalidades e reputação

Objetivo: transformar as regras básicas já existentes em fluxo jogável.

Tarefas:

1. Criar histórico institucional por participante.
2. Exibir motivo de restrições operacionais.
3. Preparar processos/acordos antes de prisão ou gestão assistida.
4. Conectar reputação regional e relação com NPCs.

## Critério antes de avançar fase

Antes de encerrar qualquer etapa:

1. Atualizar `docs/status_modulos_implementacao.md`.
2. Atualizar `PAINEL_IP.md` se o foco, validação ou links mudarem.
3. Atualizar docs do módulo/submódulo diretamente afetado.
4. Rodar suíte focada.
5. Rodar suíte completa quando houver mudança transversal.

## Guias históricos

Arquivos movidos para histórico:

- `01_documentacao/historico/checklists/MVP_HISTORICO.md`
- `01_documentacao/historico/checklists/issues_todo_HISTORICO.md`
- `01_documentacao/historico/guias/20260603_guia_orgaos_governo_mapa_HISTORICO.md`

Eles podem ser consultados para rastrear decisões antigas, mas não devem ser usados como fila ativa.

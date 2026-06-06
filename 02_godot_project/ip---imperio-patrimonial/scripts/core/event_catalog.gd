## EventCatalog — Catálogo Oficial de Eventos do IP
##
## Fonte única e centralizada de nomes e payloads de eventos.
## Todo evento emitido no jogo DEVE ter sua constante aqui.
##
## Uso:
##   EventBus.emit(EventCatalog.DAY_STARTED, { ... })
##   EventBus.subscribe(EventCatalog.MONTH_PROCESSED, _on_month)
##
## Cada constante documenta:
##   - Nome do evento (string)
##   - Payload esperado (dicionário com campos e tipos)
##   - Módulo de origem
##   - Quem emite
##
## Módulo: 1 — Núcleo do Jogo
## Submódulo: 1.4 — Eventos Globais

extends RefCounted

# ═══════════════════════════════════════════════════════════
# MÓDULO 1 — NÚCLEO DO JOGO
# ═══════════════════════════════════════════════════════════

## Inicialização do jogo.
## Emitido por: GameState._ready()
const GAME_STARTED := "game_started"
# Payload: {}

## Jogo carregado de arquivo.
## Emitido por: GameState.load_game()
const GAME_LOADED := "game_loaded"
# Payload: {
#   "player": Dictionary,     # Dados do jogador
#   "npcs": Array,            # Lista de NPCs
#   "date": Dictionary,       # {day, month, year}
#   "map": Dictionary,        # Estado do mapa/lotes
#   "auctions": Array,        # Leilões ativos
#   "gazeta": Array,          # Notícias da Gazeta
# }

## Um novo dia começou.
## Emitido por: GameState.advance_day() (início)
const DAY_STARTED := "day_started"
# Payload: {
#   "day": int,
#   "month": int,
#   "year": int,
#   "is_first_day": bool,
#   "is_last_day": bool,
# }

## O relógio interno do jogo avançou dentro do dia.
## Emitido por: GameState.advance_time().
const TIME_ADVANCED := "time_advanced"
# Payload: {
#   "date": String,
#   "time": String,
#   "day": int,
#   "month": int,
#   "year": int,
#   "hour": int,
#   "minute": int,
#   "second": int,
#   "seconds_advanced": int,
#   "hours_advanced": int,
#   "days_completed": int,
# }

## Um dia terminou (após todo processamento).
## Emitido por: GameState.advance_day() (final)
const DAY_ENDED := "day_ended"
# Payload: {
#   "day": int,
#   "month": int,
#   "year": int,
#   "month_changed": bool,
#   "year_changed": bool,
#   "day_of_year": int,
# }

## Mês processado (virada de mês).
## Emitido por: GameState.advance_day()
const MONTH_PROCESSED := "month_processed"
# Payload: {
#   "month": int,
#   "year": int,
#   "monthly_result": float,
#   "cash": float,
#   "income_received": float,
#   "expense_paid": float,
#   "income_detail": Dictionary,     # income_sources usadas
#   "expense_detail": Dictionary,    # expense_sources usadas
#   "pending_bills_generated": int,
#   "pending_bills_total": float,
#   "npc_actions": Array,
# }

## Ano novo iniciado.
## Emitido por: GameState.advance_day()
const YEAR_STARTED := "year_started"
# Payload: {
#   "year": int,
#   "previous_year": int,
#   "player": Dictionary,
#   "npcs": Dictionary,
#   "map": Dictionary,
#   "pending_bills": Dictionary,
#   "audit": Dictionary,
#   "seasonality": Dictionary,
#   "annual_obligations": Dictionary,
#   "concessions": Dictionary,
#   "annual_events": Array[Dictionary],
# }

# ═══════════════════════════════════════════════════════════
# MÓDULO 22A — UIMANAGER / INTERFACE
# ═══════════════════════════════════════════════════════════

## Lote selecionado no mapa.
## Emitido por: Main (via MapGenerator.lot_selected signal)
const LOT_SELECTED := "lot_selected"
# Payload: {
#   "lot_id": String,
#   "lot_node": Node,         # referência ao nó lote
# }

## Dia avançou (pós-processamento).
## Emitido por: GameState.advance_day()
const DAY_ADVANCED := "day_advanced"
# Payload: {
#   "day": int,
#   "month": int,
#   "year": int,
# }

## Nova conta gerada (pending_bill).
## Emitido por: EconomyProcessor.generate_monthly_bills()
const BILL_GENERATED := "bill_generated"
# Payload: {
#   "participant_id": String,
#   "bill": Dictionary,       # {type, amount, due_day}
#   "total_pending": float,
# }

## Notificação/toast enviada ao jogador.
## Emitido por: NotificationManager
const NOTIFICATION_PUSHED := "notification_pushed"
# Payload: {
#   "message": String,
#   "type": String,             # "info", "warning", "success", "error"
#   "duration": float,
# }

# ═══════════════════════════════════════════════════════════
# MÓDULO 2 — PARTICIPANTES / MÓDULO 4 — TERRENOS E CONSTRUÇÕES
# ═══════════════════════════════════════════════════════════

## Contas pendentes foram pagas.
## Emitido por: Participant.pay_pending_bills()
const BILLS_PAID := "bills_paid"
# Payload: {
#   "participant_id": String,
#   "total_paid": float,
#   "paid_bills": Array[Dictionary],
#   "unpaid_bills": Array[Dictionary],
#   "remaining_cash": float,
# }

## Novas contas pendentes foram geradas.
## Emitido por: EconomyProcessor.generate_monthly_bills()
const PENDING_BILLS_GENERATED := "pending_bills_generated"
# Payload: {
#   "participant_id": String,
#   "bills": Array[Dictionary],
#   "total_amount": float,
#   "month": int,
#   "year": int,
# }

# ═══════════════════════════════════════════════════════════
# MÓDULO 4 — TERRENOS, IMÓVEIS E CONSTRUÇÕES
# ═══════════════════════════════════════════════════════════

## Um lote foi comprado.
## Emitido por: GameState (após compra em leilão)
const LOT_PURCHASED := "lot_purchased"
# Payload: {
#   "lot_id": String,
#   "buyer_id": String,
#   "price": float,
#   "region": String,
#   "auction_id": String,       # opcional
# }

## Construção iniciada em um lote.
## Emitido por: sistema de construção
const CONSTRUCTION_STARTED := "construction_started"
# Payload: {
#   "lot_id": String,
#   "owner_id": String,
#   "building_type": String,
#   "estimated_completion": int,  # dias restantes
# }

## Progresso de obra atualizado.
## Emitido por: GameState.advance_day() ou timer
const CONSTRUCTION_PROGRESS_UPDATED := "construction_progress_updated"
# Payload: {
#   "lot_id": String,
#   "days_remaining": int,
#   "progress_pct": float,
# }

## Construção concluída.
## Emitido por: GameState (quando dias_remaining <= 0)
const BUILDING_CONSTRUCTED := "building_constructed"
# Payload: {
#   "lot_id": String,
#   "owner_id": String,
#   "building_type": String,
#   "value": float,
# }

## Estado visual de um lote/construção mudou.
## Emitido por: GameState, sistema de construção ou processador visual mensal
const LOT_VISUAL_STATE_CHANGED := "lot_visual_state_changed"
# Payload: {
#   "lot_id": String,
#   "previous_state": String,
#   "new_state": String,
#   "reason": String,
#   "owner_id": String,
# }

# ═══════════════════════════════════════════════════════════
# MÓDULO 8 — NEGÓCIOS E CATÁLOGO DE ATIVOS
# ═══════════════════════════════════════════════════════════

## Status operacional de um empreendimento foi recalculado ou mudou de faixa.
## Emitido por: GameState._process_monthly_business_operations()
const BUSINESS_OPERATION_STATUS_CHANGED := "business_operation_status_changed"
# Payload: {
#   "participant_id": String,
#   "participant_name": String,
#   "asset_id": String,
#   "building_type": String,
#   "landplot_id": String,
#   "status": String,            # stable, warning, critical, failed
#   "status_label": String,
#   "risk_score": float,
#   "reason_label": String,
#   "date": String,
#   "month": int,
#   "year": int,
# }

## Empreendimento entrou em falha operacional.
## Emitido por: GameState._process_monthly_business_operations()
const BUSINESS_OPERATION_FAILED := "business_operation_failed"
# Payload: mesmo contrato de BUSINESS_OPERATION_STATUS_CHANGED.

# ═══════════════════════════════════════════════════════════
# MÓDULO 13 — LEILÕES
# ═══════════════════════════════════════════════════════════

## Leilão público iniciado.
## Emitido por: sistema de leilões
const PUBLIC_LAND_AUCTION_STARTED := "public_land_auction_started"
# Payload: {
#   "auction_id": String,
#   "lot_id": String,
#   "starting_bid": float,
#   "duration_days": int,
# }

## Leilão institucional de concessão iniciado.
## Emitido por: sistema de leilões
const CONCESSION_AUCTION_STARTED := "concession_auction_started"
# Payload: {
#   "auction_id": String,
#   "concession_id": String,
#   "starting_bid": float,
#   "duration_days": int,
# }

## Venda privada de ativo iniciada no mercado secundário.
## Emitido por: sistema de leilões
const PRIVATE_SALE_AUCTION_STARTED := "private_sale_auction_started"
# Payload: {
#   "auction_id": String,
#   "lot_id": String,
#   "seller_id": String,
#   "asking_price": float,
#   "duration_days": int,
# }

## Um lance foi dado em leilão.
## Emitido por: sistema de leilões
const AUCTION_BID_PLACED := "auction_bid_placed"
# Payload: {
#   "auction_id": String,
#   "bidder_id": String,
#   "amount": float,
#   "is_highest": bool,
# }

## Lances de NPC processados em lote.
## Emitido por: sistema de leilões (fim do dia)
const NPC_AUCTION_BIDS_PROCESSED := "npc_auction_bids_processed"
# Payload: {
#   "auction_id": String,
#   "bids": Array[Dictionary],
# }

## Prazos de leilões processados/atualizados.
## Emitido por: GameState.advance_day() — redução de prazo
const AUCTION_DEADLINES_PROCESSED := "auction_deadlines_processed"
# Payload: {
#   "processed": int,           # qtd de leilões com prazo atualizado
#   "expired": int,             # qtd de leilões que expiraram
#   "finalized": Array,         # leilões finalizados
# }

## Leilão finalizado (com vencedor ou expirado).
## Emitido por: sistema de leilões
const AUCTION_FINALIZED := "auction_finalized"
# Payload: {
#   "auction_id": String,
#   "lot_id": String,
#   "winner_id": String,
#   "final_bid": float,
#   "type": String,             # "public", "private", "forced"
# }

## Papel/ação comprado para a carteira.
## Emitido por: sistema de carteira de papéis (Módulo 12, pendente transacional)
const STOCK_PURCHASED := "stock_purchased"
# Payload: {
#   "participant_id": String,
#   "ticker": String,
#   "quantity": int,
#   "amount": float,
# }

## Papel/ação vendido da carteira.
## Emitido por: sistema de carteira de papéis (Módulo 12, pendente transacional)
const STOCK_SOLD := "stock_sold"
# Payload: {
#   "participant_id": String,
#   "ticker": String,
#   "quantity": int,
#   "amount": float,
# }

# ═══════════════════════════════════════════════════════════
# MÓDULO 14 — NPCS, PERSONALIDADES E ESTRATÉGIAS
# ═══════════════════════════════════════════════════════════

## Relação dinâmica entre jogador e NPC mudou.
## Emitido por: GameState.apply_npc_relationship_event() e fechamento de leilões.
const NPC_RELATIONSHIP_UPDATED := "npc_relationship_updated"
# Payload: {
#   "npc_id": String,
#   "event": String,
#   "delta": int,
#   "old_score": int,
#   "new_score": int,
#   "state": String,
#   "relationship": Dictionary,
# }

# ═══════════════════════════════════════════════════════════
# MÓDULO 6 — POPULAÇÃO, DEMANDA E CRESCIMENTO URBANO
# ═══════════════════════════════════════════════════════════

## População e demanda regional recalculadas.
## Emitido por: PopulationSystem (ciclo mensal)
const REGIONAL_POPULATION_UPDATED := "regional_population_updated"
# Payload: {
#   "region_id": String,
#   "population": int,
#   "occupancy_pct": float,
#   "demand_index": float,
#   "delta_population": int,
# }

## Vocação regional mudou pelo retrato urbano dinâmico.
## Emitido por: GameState.recalculate_regional_population_demand()
const REGIONAL_VOCATION_CHANGED := "regional_vocation_changed"
# Payload: {
#   "region_id": String,
#   "region_name": String,
#   "previous_vocation": String,
#   "new_vocation": String,
#   "reason": String,
#   "trigger": String,
# }

## Marco civico criado automaticamente pelo Imperio em bairro populoso.
## Emitido por: GameState via CivicLandmarkProcessor
const CIVIC_LANDMARK_BUILT := "civic_landmark_built"
# Payload: {
#   "id": String,
#   "landmark_id": String,
#   "region_id": String,
#   "region_name": String,
#   "kind": String,
#   "name": String,
#   "population_at_creation": int,
# }

## Obra institucional de marco/órgão iniciada pelo Império.
## Emitido por: GameState via StrategicLandmarkProgressProcessor
const STRATEGIC_LANDMARK_PROJECT_STARTED := "strategic_landmark_project_started"
# Payload: {
#   "id": String,
#   "node_name": String,
#   "region_id": String,
#   "kind": String,
#   "duration_days": int,
#   "crew_id": String,
# }

## Obra institucional de marco/órgão avançou no ciclo diário.
## Emitido por: GameState via StrategicLandmarkProgressProcessor
const STRATEGIC_LANDMARK_PROGRESS_UPDATED := "strategic_landmark_progress_updated"
# Payload: {
#   "date": String,
#   "updated": Array,
# }

## Marco/órgão institucional concluído e ativado no mapa.
## Emitido por: GameState via StrategicLandmarkProgressProcessor
const STRATEGIC_LANDMARK_COMPLETED := "strategic_landmark_completed"
# Payload: {
#   "id": String,
#   "node_name": String,
#   "region_id": String,
#   "kind": String,
#   "completed_date": String,
# }

## Receitas de ativos recalculadas com base na demanda.
## Emitido por: GameState (ciclo mensal)
const ASSET_REVENUES_RECALCULATED := "asset_revenues_recalculated"
# Payload: {
#   "participant_id": String,
#   "total_revenue": float,
#   "adjustments": Dictionary,  # ativo_id -> delta
# }

## Projeto de desbloqueio territorial iniciado.
## Emitido por: GameState.start_region_unlock_project()
const REGION_UNLOCK_PROJECT_STARTED := "region_unlock_project_started"
# Payload: {
#   "id": String,
#   "region_id": String,
#   "unlock_target": String,
#   "cost": float,
#   "duration_days": int,
# }

## Bairro/região desbloqueado por projeto territorial.
## Emitido por: GameState._complete_region_unlock_projects()
const REGION_UNLOCKED := "region_unlocked"
# Payload: {
#   "region_id": String,
#   "unlocked_lots": Array,
#   "area_release_percent": float,
# }

## Infraestrutura regional alterada.
## Emitido por: GameState._complete_region_unlock_projects()
const REGIONAL_INFRASTRUCTURE_UPDATED := "regional_infrastructure_updated"
# Payload: {
#   "project": Dictionary,
#   "region_id": String,
# }

## Manifestacao de interesse em lote bloqueado registrada.
## Emitido por: GameState.manifest_interest_in_lot()
const LOCKED_LOT_INTEREST_REGISTERED := "locked_lot_interest_registered"
# Payload: {
#   "date": String,
#   "participant_id": String,
#   "lot_id": String,
#   "neighborhood_id": String,
#   "unlocked": bool,
#   "reason": String,
#   "required_reputation": float,
#   "current_reputation": float,
# }

## Navegação solicitada para um bairro/região do mapa.
## Emitido por: RegionalInfoPanel
const REGION_NAVIGATION_REQUESTED := "region_navigation_requested"
# Payload: {
#   "region_id": String,
#   "source": String,
# }

## Ações simples de NPC processadas.
## Emitido por: GameState (ciclo mensal)
const NPC_SIMPLE_ACTIONS_PROCESSED := "npc_simple_actions_processed"
# Payload: {
#   "actions": Array[Dictionary],
#   "month": int,
#   "year": int,
# }

# ═══════════════════════════════════════════════════════════
# MÓDULO 20 — GAZETA PATRIMONIAL
# ═══════════════════════════════════════════════════════════

## Notícia publicada na Gazeta.
## Emitido por: Gazeta
const GAZETA_NEWS_PUBLISHED := "gazeta_news_published"
# Payload: {
#   "news_id": String,
#   "title": String,
#   "type": String,             # "news", "report", "interview"
#   "importance": String,       # "low", "medium", "high", "critical"
#   "module": String,
# }

# ═══════════════════════════════════════════════════════════
# MÓDULO 15 — GOVERNANÇA
# ═══════════════════════════════════════════════════════════

## Multa de governança aplicada.
## Emitido por: GovernanceProcessor
const GOVERNANCE_FINE_APPLIED := "governance_fine_applied"
# Payload: {
#   "participant_id": String,
#   "amount": float,
#   "reason": String,
#   "infraction_type": String,
#   "month": int,
#   "year": int,
# }

## Estado legal de participante alterado.
## Emitido por: GovernanceProcessor
const GOVERNANCE_LEGAL_STATE_CHANGED := "governance_legal_state_changed"
# Payload: {
#   "participant_id": String,
#   "previous_state": String,
#   "new_state": String,
#   "reason": String,
# }

## Violação de governança detectada.
## Emitido por: GovernanceProcessor
const GOVERNANCE_VIOLATION_DETECTED := "governance_violation_detected"
# Payload: {
#   "participant_id": String,
#   "violation_type": String,
#   "description": String,
#   "severity": String,         # "low", "medium", "high"
# }

# ═══════════════════════════════════════════════════════════
# MÓDULO 17 — PROFISSIONAIS
# ═══════════════════════════════════════════════════════════

## Profissional contratado.
const PROFESSIONAL_HIRED := "professional_hired"

## Profissional demitido.
const PROFESSIONAL_FIRED := "professional_fired"

# ═══════════════════════════════════════════════════════════
# MÓDULO 11 — BANCOS, CRÉDITO E FINANCIAMENTOS
# ═══════════════════════════════════════════════════════════

## Empréstimo concedido.
## Emitido por: BankProcessor.request_loan()
const LOAN_GRANTED := "loan_granted"
# Payload: {
#   "participant_id": String,
#   "contract_id": String,
#   "amount": float,
#   "interest_rate": float,
#   "term_months": int,
#   "monthly_installment": float,
# }

## Financiamento concedido.
## Emitido por: BankProcessor.request_financing()
const FINANCING_GRANTED := "financing_granted"
# Payload: {
#   "participant_id": String,
#   "contract_id": String,
#   "amount": float,
#   "down_payment": float,
#   "annual_interest_rate": float,
#   "term_months": int,
#   "monthly_installment": float,
# }

## Parcela de contrato paga.
## Emitido por: BankProcessor.pay_installment()
const LOAN_INSTALLMENT_PAID := "loan_installment_paid"
# Payload: {
#   "participant_id": String,
#   "contract_id": String,
#   "amount": float,
#   "amortization": float,
#   "interest": float,
#   "remaining_balance": float,
#   "paid_months": int,
#   "total_months": int,
# }

## Parcela de contrato não paga (inadimplência).
## Emitido por: BankProcessor.pay_installment()
const LOAN_INSTALLMENT_MISSED := "loan_installment_missed"
# Payload: {
#   "participant_id": String,
#   "contract_id": String,
#   "amount": float,
#   "missed_months": int,
# }

## Contrato quitado integralmente.
## Emitido por: BankProcessor.pay_installment()
const LOAN_PAID_OFF := "loan_paid_off"
# Payload: {
#   "participant_id": String,
#   "contract_id": String,
#   "contract_type": String,
#   "original_amount": float,
#   "total_paid": float,
#   "months_early": int,
# }

## Contrato entrou em inadimplência (default).
## Emitido por: BankProcessor.process_monthly_collection()
const LOAN_DEFAULTED := "loan_defaulted"
# Payload: {
#   "participant_id": String,
#   "contract_id": String,
#   "contract_type": String,
#   "original_amount": float,
#   "missed_months": int,
#   "remaining_balance": float,
# }

## Multa por atraso aplicada.
## Emitido por: BankProcessor.process_monthly_collection()
const LOAN_LATE_FEE_APPLIED := "loan_late_fee_applied"
# Payload: {
#   "participant_id": String,
#   "contract_id": String,
#   "amount": float,
#   "reason": String,
# }

## Análise de crédito realizada.
## Emitido por: BankProcessor.analyze_credit() (a pedido do jogador/NPC)
const CREDIT_ANALYSIS_COMPLETED := "credit_analysis_completed"
# Payload: {
#   "participant_id": String,
#   "score": float,
#   "risk_band": String,
#   "approved": bool,
#   "interest_rate": float,
#   "credit_limit": float,
# }

## Cobrança mensal processada.
## Emitido por: BankProcessor.process_monthly_collection()
const MONTHLY_COLLECTION_PROCESSED := "monthly_collection_processed"
# Payload: {
#   "participant_id": String,
#   "installments_paid": int,
#   "installments_missed": int,
#   "late_fees": int,
#   "defaulted": int,
#   "total_paid": float,
#   "total_missed": float,
# }

# ═══════════════════════════════════════════════════════════
# UTILITÁRIOS
# ═══════════════════════════════════════════════════════════

## Lista de todos os eventos registrados (para documentação/validação).
static var ALL_EVENTS: Dictionary = {
	GAME_STARTED: "Módulo 1 — Núcleo",
	GAME_LOADED: "Módulo 1 — Núcleo",
	DAY_STARTED: "Módulo 1 — Núcleo",
	TIME_ADVANCED: "Módulo 1 — Núcleo",
	DAY_ENDED: "Módulo 1 — Núcleo",
	MONTH_PROCESSED: "Módulo 1 — Núcleo",
	YEAR_STARTED: "Módulo 1 — Núcleo",
	LOT_SELECTED: "Módulo 22A — UIManager",
	DAY_ADVANCED: "Módulo 22A — UIManager",
	BILL_GENERATED: "Módulo 22A — UIManager",
	NOTIFICATION_PUSHED: "Módulo 22A — UIManager",
	BILLS_PAID: "Módulo 2 — Participantes",
	PENDING_BILLS_GENERATED: "Módulo 1 — Núcleo",
	LOT_PURCHASED: "Módulo 4 — Terrenos",
	CONSTRUCTION_STARTED: "Módulo 4 — Construções",
	CONSTRUCTION_PROGRESS_UPDATED: "Módulo 4 — Construções",
	BUILDING_CONSTRUCTED: "Módulo 4 — Construções",
	LOT_VISUAL_STATE_CHANGED: "Módulo 5 — Estados Visuais",
	BUSINESS_OPERATION_STATUS_CHANGED: "Módulo 8 — Negócios",
	BUSINESS_OPERATION_FAILED: "Módulo 8 — Negócios",
	PUBLIC_LAND_AUCTION_STARTED: "Módulo 13 — Leilões",
	CONCESSION_AUCTION_STARTED: "Módulo 13 — Leilões",
	PRIVATE_SALE_AUCTION_STARTED: "Módulo 13 — Leilões",
	AUCTION_BID_PLACED: "Módulo 13 — Leilões",
	NPC_AUCTION_BIDS_PROCESSED: "Módulo 13 — Leilões",
	AUCTION_DEADLINES_PROCESSED: "Módulo 13 — Leilões",
	AUCTION_FINALIZED: "Módulo 13 — Leilões",
	STOCK_PURCHASED: "Módulo 12 — Papéis",
	STOCK_SOLD: "Módulo 12 — Papéis",
	NPC_RELATIONSHIP_UPDATED: "Módulo 14 — NPCs",
	REGIONAL_POPULATION_UPDATED: "Módulo 6 — População",
	REGIONAL_VOCATION_CHANGED: "Módulo 6 — População",
	CIVIC_LANDMARK_BUILT: "Módulo 6 — População",
	STRATEGIC_LANDMARK_PROJECT_STARTED: "Módulo 3 — Mapa",
	STRATEGIC_LANDMARK_PROGRESS_UPDATED: "Módulo 3 — Mapa",
	STRATEGIC_LANDMARK_COMPLETED: "Módulo 3 — Mapa",
	ASSET_REVENUES_RECALCULATED: "Módulo 6 — População",
	REGION_UNLOCK_PROJECT_STARTED: "Módulo 3 — Mapa",
	REGION_UNLOCKED: "Módulo 3 — Mapa",
	REGIONAL_INFRASTRUCTURE_UPDATED: "Módulo 3 — Mapa",
	LOCKED_LOT_INTEREST_REGISTERED: "Módulo 3 — Mapa",
	REGION_NAVIGATION_REQUESTED: "Módulo 3 — Mapa",
	NPC_SIMPLE_ACTIONS_PROCESSED: "Módulo 1 — Núcleo",
	GAZETA_NEWS_PUBLISHED: "Módulo 20 — Gazeta",
	GOVERNANCE_FINE_APPLIED: "Módulo 15 — Governança",
	GOVERNANCE_LEGAL_STATE_CHANGED: "Módulo 15 — Governança",
	GOVERNANCE_VIOLATION_DETECTED: "Módulo 15 — Governança",
	PROFESSIONAL_HIRED: "Módulo 17 — Profissionais",
	PROFESSIONAL_FIRED: "Módulo 17 — Profissionais",
	LOAN_GRANTED: "Módulo 11 — Bancos e Crédito",
	FINANCING_GRANTED: "Módulo 11 — Bancos e Crédito",
	LOAN_INSTALLMENT_PAID: "Módulo 11 — Bancos e Crédito",
	LOAN_INSTALLMENT_MISSED: "Módulo 11 — Bancos e Crédito",
	LOAN_PAID_OFF: "Módulo 11 — Bancos e Crédito",
	LOAN_DEFAULTED: "Módulo 11 — Bancos e Crédito",
	LOAN_LATE_FEE_APPLIED: "Módulo 11 — Bancos e Crédito",
	CREDIT_ANALYSIS_COMPLETED: "Módulo 11 — Bancos e Crédito",
	MONTHLY_COLLECTION_PROCESSED: "Módulo 11 — Bancos e Crédito",
}

## Valida se um nome de evento é conhecido.
## Retorna true se o evento está registrado no catálogo.
static func is_known(event_name: String) -> bool:
	return ALL_EVENTS.has(event_name)

## Retorna o módulo responsável por um evento.
static func get_module(event_name: String) -> String:
	return ALL_EVENTS.get(event_name, "desconhecido")

## Loga um aviso se o evento não estiver no catálogo (para depuração).
static func validate(event_name: String) -> void:
	if not is_known(event_name):
		push_warning("EventCatalog: Evento desconhecido \"%s\" — registre-o em event_catalog.gd" % event_name)

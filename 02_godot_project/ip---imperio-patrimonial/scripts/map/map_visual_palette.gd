## MapVisualPalette — paleta oficial do Módulo 3 para cidade, lotes e mapa 3D.
##
## A UI usa Ink + Gold + Parchment em UIStyle.
## O mapa usa verde urbano, areia, azul litoral e cinza asfalto para respirar
## como cidade, reservando ouro para seleção, oportunidade e estados nobres.

extends RefCounted
class_name MapVisualPalette

const GROUND: Color = Color(0.15, 0.25, 0.17, 1.0) # #263F2B
const GROUND_PREMIUM: Color = Color(0.22, 0.37, 0.23, 1.0) # #385F3B
const EMPTY_LOT: Color = Color(0.44, 0.34, 0.22, 1.0) # #705738
const BEACH: Color = Color(0.74, 0.66, 0.41, 1.0) # #BDA868
const WATER: Color = Color(0.14, 0.35, 0.45, 1.0) # #245973
const ASPHALT: Color = Color(0.16, 0.17, 0.18, 1.0) # #292B2E
const ASPHALT_DARK: Color = Color(0.07, 0.08, 0.09, 1.0) # #121417
const ROAD_MARKING: Color = Color(0.86, 0.82, 0.68, 1.0) # #DBD1AD
const SIDEWALK: Color = Color(0.69, 0.68, 0.63, 1.0) # #B0ADA0

const BUILDING_COMMON: Color = Color(0.36, 0.38, 0.43, 1.0) # #5C606E
const BUILDING_COMMERCIAL: Color = Color(0.28, 0.35, 0.42, 1.0) # #48596B
const BUILDING_INSTITUTIONAL: Color = Color(0.48, 0.38, 0.16, 1.0) # #7A622A
const BUILDING_DEGRADED: Color = Color(0.35, 0.32, 0.28, 1.0) # #5A5148

const AVAILABLE: Color = Color(0.38, 0.39, 0.38, 1.0) # #616360
const BLOCKED: Color = Color(0.20, 0.20, 0.22, 1.0) # #333339
const BLOCKED_IN_FOCUS: Color = Color(0.29, 0.30, 0.30, 1.0) # #4A4D4C
const SELECTED: Color = Color(0.91, 0.79, 0.48, 1.0) # #E8C97A
const PLAYER: Color = Color(0.18, 0.44, 0.93, 1.0) # #2F6FED
const AUCTION: Color = Color(0.85, 0.56, 0.20, 1.0) # #D99032
const CONSTRUCTION: Color = Color(0.84, 0.69, 0.25, 1.0) # #D6B13F
const COMPLETE: Color = Color(0.30, 0.66, 0.48, 1.0) # #4CA87A
const DEGRADED: Color = Color(0.42, 0.35, 0.27, 1.0) # #6B5A46
const INTERDICTED: Color = Color(0.79, 0.30, 0.30, 1.0) # #C94C4C
const INFO: Color = Color(0.30, 0.48, 0.79, 1.0) # #4C7AC9

const ROAD_LOCAL: Color = ASPHALT
const ROAD_AVENUE: Color = Color(0.82, 0.80, 0.70, 1.0)
const ROAD_COASTAL: Color = Color(0.22, 0.50, 0.58, 1.0)
const ROAD_BRIDGE: Color = SIDEWALK
const ROAD_LOGISTICS: Color = Color(0.46, 0.39, 0.28, 1.0)
const ROAD_PORT: Color = Color(0.28, 0.31, 0.36, 1.0)
const ROAD_INACTIVE: Color = Color(0.16, 0.16, 0.16, 1.0)
const ROAD_PROJECT: Color = AUCTION
const BLOCK_OUTLINE: Color = Color(0.12, 0.14, 0.13, 1.0)
const REGION_COVER: Color = Color(0.12, 0.13, 0.12, 1.0)
const SECTOR_RELEASED: Color = Color(0.25, 0.39, 0.28, 1.0)
const SECTOR_LOCKED: Color = Color(0.23, 0.24, 0.23, 1.0)
const SECTOR_NEXT: Color = Color(0.48, 0.39, 0.18, 1.0)
const BLOCK_RESIDENTIAL: Color = Color(0.35, 0.48, 0.38, 1.0)
const BLOCK_COMMERCIAL: Color = Color(0.34, 0.38, 0.48, 1.0)
const BLOCK_TOURISM: Color = Color(0.50, 0.45, 0.30, 1.0)
const BLOCK_INSTITUTIONAL: Color = Color(0.45, 0.36, 0.18, 1.0)
const BLOCK_GREEN: Color = Color(0.29, 0.43, 0.31, 1.0)
const BLOCK_MIXED: Color = Color(0.36, 0.40, 0.38, 1.0)

const LANDMARK_PORT: Color = Color(0.20, 0.25, 0.32, 1.0)
const LANDMARK_TRANSPORT: Color = Color(0.68, 0.66, 0.58, 1.0)
const LANDMARK_CENTER: Color = Color(0.76, 0.59, 0.22, 1.0)
const LANDMARK_TOURISM: Color = BEACH
const LANDMARK_NATURE: Color = GROUND_PREMIUM
const LANDMARK_INSTITUTIONAL: Color = BUILDING_INSTITUTIONAL
const LANDMARK_GOVERNANCE: Color = Color(0.58, 0.45, 0.18, 1.0)
const LANDMARK_WATER: Color = WATER
const LANDMARK_COMMUNITY: Color = Color(0.43, 0.58, 0.38, 1.0)
const LANDMARK_SERVICE: Color = Color(0.52, 0.48, 0.36, 1.0)

static func class_color(location_class: String) -> Color:
	match location_class:
		"S":
			return SELECTED
		"A":
			return Color(0.34, 0.78, 0.95, 1.0)
		"B":
			return COMPLETE
		"C":
			return BEACH
		"D":
			return DEGRADED
	return AVAILABLE

static func upt_color(fill_ratio: float) -> Color:
	if fill_ratio >= 0.85:
		return INTERDICTED
	if fill_ratio >= 0.45:
		return CONSTRUCTION
	if fill_ratio > 0.0:
		return COMPLETE
	return Color(0.34, 0.38, 0.36, 1.0)

static func valuation_heat_color(factor: float) -> Color:
	if factor >= 1.45:
		return Color(0.89, 0.49, 0.20, 0.42)
	if factor >= 1.20:
		return Color(0.91, 0.74, 0.26, 0.38)
	if factor >= 1.02:
		return Color(0.36, 0.70, 0.48, 0.34)
	if factor >= 0.90:
		return Color(0.30, 0.48, 0.79, 0.32)
	return Color(0.79, 0.30, 0.30, 0.34)

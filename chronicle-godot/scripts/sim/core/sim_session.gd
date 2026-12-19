extends RefCounted
class_name V5SimSession

const SimRegistryModel = preload("res://scripts/sim/core/sim_registry.gd")
const CanonWorld = preload("res://scripts/sim/generation/canon_world_setup.gd")
const SimContextModel = preload("res://scripts/sim/core/sim_context.gd")
const SimWorldLogModel = preload("res://scripts/sim/core/sim_world_log.gd")
const SimSnapshotBuilderModel = preload("res://scripts/sim/core/sim_snapshot_builder.gd")
const ActionAffordanceModel = preload("res://scripts/sim/action/action_affordance_system.gd")
const TransactionResolverModel = preload("res://scripts/sim/transaction/transaction_resolver.gd")
const TransactionWorldWriterModel = preload("res://scripts/sim/transaction/transaction_world_writer.gd")
const TravelResolverModel = preload("res://scripts/sim/travel/travel_resolver.gd")
const ChallengeResolverModel = preload(
	"res://scripts/sim/challenge/challenge_resolver.gd"
)
const CombatEncounterResolverModel = preload(
	"res://scripts/sim/combat/combat_encounter_resolver.gd"
)
const CombatEncounterDirectorModel = preload(
	"res://scripts/sim/combat/combat_encounter_director.gd"
)
const ReturnEchoResolverModel = preload(
	"res://scripts/sim/echo/return_echo_resolver.gd"
)
const InvestigationResolverModel = preload(
	"res://scripts/sim/investigation/investigation_resolver.gd"
)
const WorldTickAdapterModel = preload(
	"res://scripts/sim/world_tick/world_tick_adapter.gd"
)
const FactStoreModel = preload("res://scripts/sim/fact/fact_store.gd")
const EntityStoreModel = preload("res://scripts/sim/entity/entity_store.gd")
const StateStoreModel = preload("res://scripts/sim/state/state_store.gd")
const CharacterFeatureStoreModel = preload(
	"res://scripts/sim/character_feature/character_feature_store.gd"
)
const RelationshipStoreModel = preload("res://scripts/sim/relationship/relationship_store.gd")
const MemoryStoreModel = preload("res://scripts/sim/memory/memory_store.gd")
const TraceStoreModel = preload("res://scripts/sim/trace/trace_store.gd")
const RumorStoreModel = preload("res://scripts/sim/rumor/rumor_store.gd")
const PressureStoreModel = preload("res://scripts/sim/pressure/pressure_store.gd")
const ResourceStockStoreModel = preload(
	"res://scripts/sim/resource/resource_stock_store.gd"
)
const ObligationStoreModel = preload("res://scripts/sim/obligation/obligation_store.gd")
const ExchangeStoreModel = preload("res://scripts/sim/exchange/exchange_store.gd")
const ItemStoreModel = preload("res://scripts/sim/item/item_store.gd")
const EquipmentLoadoutStoreModel = preload(
	"res://scripts/sim/equipment/equipment_loadout_store.gd"
)
const ChronicleStoreModel = preload(
	"res://scripts/sim/chronicle/chronicle_store.gd"
)
const InvestigationLeadStoreModel = preload(
	"res://scripts/sim/investigation/investigation_lead_store.gd"
)
const DeferredConsequenceStoreModel = preload(
	"res://scripts/sim/deferred/deferred_consequence_store.gd"
)
const SaveEnvelopeServiceModel = preload(
	"res://scripts/sim/save/save_envelope_service.gd"
)
const MarketServiceModel = preload(
	"res://scripts/sim/economy/market_service.gd"
)
const ResidentGeneratorModel = preload(
	"res://scripts/sim/generation/resident_generator.gd"
)
const SettlementGeneratorModel = preload(
	"res://scripts/sim/generation/settlement_generator.gd"
)
const SettlementNetworkGeneratorModel = preload(
	"res://scripts/sim/generation/settlement_network_generator.gd"
)
const OrganizationGeneratorModel = preload(
	"res://scripts/sim/generation/organization_generator.gd"
)
const IndustryCatalog = preload("res://scripts/sim/settlement/industry_runtime_catalog.gd")
const EconomicSetup = preload("res://scripts/sim/economy/economic_world_setup.gd")
const ResourceAccess = preload("res://scripts/sim/resource/resource_access.gd")
const DailyLife = preload("res://scripts/sim/npc/resident_daily_life_system.gd")
const FoodAccess = preload("res://scripts/sim/economy/resident_food_access.gd")
const FamilyFood = preload("res://scripts/sim/npc/household_provisioning.gd")
const FoodCarting = preload("res://scripts/sim/economy/resident_food_carting.gd")
const FoodStorage = preload("res://scripts/sim/economy/worksite_food_storage.gd")
const FoodHauling = preload("res://scripts/sim/economy/household_food_hauling.gd")
const FoodBudget = preload("res://scripts/sim/economy/household_food_budget.gd")
const Subsistence = preload("res://scripts/sim/npc/resident_subsistence.gd")
const WorkRules = preload("res://scripts/sim/economy/work_rules_setup.gd")
const ContentExtension = preload("res://scripts/sim/generation/world_content_extension.gd")
const Community = preload("res://scripts/sim/organization/local_cooperation.gd")
const CommunityKnowledge = preload("res://scripts/sim/npc/community_knowledge.gd")
const WorldDangerSetup = preload("res://scripts/sim/combat/world_danger_setup.gd")
const WorldDanger = preload("res://scripts/sim/combat/world_danger_system.gd")
const ActivityChoice = preload("res://scripts/sim/npc/resident_activity_choice.gd")
const PlayerLife = preload("res://scripts/sim/player/player_life.gd")
const Body = preload("res://scripts/sim/npc/body_condition.gd")
const Integration = preload("res://scripts/sim/generation/world_integration.gd")
const JourneySetup = preload("res://scripts/sim/generation/journey_content_setup.gd")
const WildernessSetup = preload("res://scripts/sim/generation/wilderness_setup.gd")
const Situations = preload("res://scripts/sim/situation/situation_builder.gd")
const EquipmentIntents = preload("res://scripts/sim/situation/equipment_intents.gd")

const CONTENT_PACK_ID := "chronicle.base"
const CONTENT_PACK_VERSION := 7
const WORLD_DANGER_DEFINITIONS_MIGRATION := "base_v6_to_v7_world_danger_definitions"
const WORK_INTENT_DEFINITIONS_MIGRATION := "base_v5_to_v6_work_intent_definitions"
const FIBER_ROPE_DURABILITY_MIGRATION := "base_v2_to_v3_fiber_rope_durability"
const RESIDENT_ACTIVITY_DEFINITIONS_MIGRATION := "base_v3_to_v4_resident_activity_definitions"
const SUBSISTENCE_DEFINITIONS_MIGRATION := "base_v4_to_v5_subsistence_definitions"

const RELATIONSHIP_AXIS_DEFS_PATH := (
	"res://data/sim/raw/relationship_defs/relationship_axis_defs.json"
)
const STATE_DEFS_PATH := "res://data/sim/raw/state_defs/basic_state_defs.json"
const OBJECT_DEFS_PATH := "res://data/sim/raw/object_defs/basic_object_defs.json"
const CHARACTER_FEATURE_DEFS_PATH := (
	"res://data/sim/raw/character_feature_defs/basic_character_feature_defs.json"
)
const ITEM_DEFS_PATH := "res://data/sim/raw/item_defs/basic_item_defs.json"
const EQUIPMENT_SLOT_DEFS_PATH := (
	"res://data/sim/raw/equipment_slot_defs/basic_equipment_slot_defs.json"
)
const AUTONOMOUS_ACTION_RULES_PATH := (
	"res://data/sim/raw/npc_action_rules/basic_npc_action_rules.json"
)
const NPC_NEED_PROFILES_PATH := (
	"res://data/sim/raw/npc_need_profiles/basic_npc_need_profiles.json"
)
const SAVE_BUILD_ID := "chronicle-v5.5-save-envelope-1"

var registry: Variant = null
var context: Variant = null
var rules: Array = []
var stores: Dictionary = {}
var world_log: Variant = null
var snapshot_builder: Variant = null
var affordance_system: Variant = null
var resolver: Variant = null
var writer: Variant = null
var travel_resolver: Variant = null
var challenge_resolver: Variant = null
var combat_encounter_resolver: Variant = null
var combat_encounter_director: Variant = null
var return_echo_resolver: Variant = null
var investigation_resolver: Variant = null
var world_tick_adapter: Variant = null
var autonomous_action_rules: Array = []
var npc_need_profiles: Array = []
var npc_livelihood_profiles: Array = []
var settlement_network_runtime: Dictionary = {}
var travel_routes: Array = []
var challenge_definitions: Array = []
var combat_encounter_definitions: Array = []
var combat_encounter_seed: int = 1
var combat_encounter_selections: Dictionary = {}
var combat_encounter_selection_reports: Dictionary = {}
var return_echo_definitions: Array = []
var investigation_definitions: Array = []
var market_policies: Array = []
var settlement_generation_report: Dictionary = {}
var resident_generation_report: Dictionary = {}
var organization_generation_report: Dictionary = {}
var challenge_rng: RandomNumberGenerator = RandomNumberGenerator.new()
var save_envelope_service: Variant = SaveEnvelopeServiceModel.new()
var market_service: Variant = MarketServiceModel.new()
var fixture_source_path: String = ""
var fixture_source_data: Dictionary = {}
var rule_source_paths: Array = []

var fixture_id: String = ""
var initialized: bool = false
var action_count: int = 0
var travel_count: int = 0
var challenge_count: int = 0
var challenge_preparation_count: int = 0
var combat_encounter_count: int = 0
var return_echo_count: int = 0
var investigation_count: int = 0
var investigation_defer_count: int = 0
var candidate_generation_count: int = 0
var world_tick_count: int = 0
var current_day: int = 1
var current_hour: int = 8
var elapsed_hours_since_start: int = 0


func start_from_fixture_path(
		fixture_path: String,
		raw_rule_paths: Array,
		options: Dictionary = {}
) -> Dictionary:
	var loader = SimRegistryModel.new()
	var fixture: Dictionary = loader.load_json(fixture_path)
	if fixture.is_empty():
		_reset_runtime()
		return _start_failure("fixture_not_loaded")
	if options.has("challenge_seed_override"):
		fixture["challenge_seed"] = int(options.get(
			"challenge_seed_override", fixture.get("challenge_seed", 1)
		))
	if options.has("resident_daily_life_version"):
		var version := int(options.resident_daily_life_version)
		if version not in [0, 1]:
			_reset_runtime()
			return _start_failure("unsupported_resident_daily_life_version")
		if version == 1:
			fixture["resident_daily_life"] = DailyLife.PROFILE.duplicate(true)
	if int(options.get("resident_food_access_version", 0)) not in [0, 1]:
		_reset_runtime()
		return _start_failure("unsupported_resident_food_access_version")
	if int(options.get("resident_food_access_version", 0)) == 1:
		if not DailyLife.enabled(fixture.get("resident_daily_life", {})):
			return _start_failure("food_access_requires_daily_life")
		fixture.resident_daily_life["food_access"] = FoodAccess.PROFILE.duplicate(true)
	if int(options.get("household_provisioning_version", 0)) not in [0, 1]:
		return _start_failure("unsupported_household_provisioning_version")
	if int(options.get("household_provisioning_version", 0)) == 1:
		if not FoodAccess.enabled(fixture.get("resident_daily_life", {}).get("food_access", {})):
			return _start_failure("household_provisioning_requires_food_access")
		fixture.resident_daily_life.food_access["household_provisioning"] = FamilyFood.PROFILE.duplicate(true)
	if int(options.get("food_carting_version", 0)) not in [0, 1]:
		return _start_failure("unsupported_food_carting_version")
	if int(options.get("food_carting_version", 0)) == 1:
		if not FoodAccess.enabled(fixture.get("resident_daily_life", {}).get("food_access", {})):
			return _start_failure("food_carting_requires_food_access")
		fixture.resident_daily_life.food_access["carting"] = FoodCarting.PROFILE.duplicate(true)
	if int(options.get("worksite_food_storage_version", 0)) not in [0, 1]:
		return _start_failure("unsupported_worksite_food_storage_version")
	if int(options.get("worksite_food_storage_version", 0)) == 1:
		if not FoodAccess.enabled(fixture.get("resident_daily_life", {}).get("food_access", {})):
			return _start_failure("worksite_food_storage_requires_food_access")
		fixture.resident_daily_life.food_access["worksite_storage"] = FoodStorage.PROFILE.duplicate(true)
	if int(options.get("household_food_hauling_version", 0)) not in [0, 1]:
		return _start_failure("unsupported_household_food_hauling_version")
	if int(options.get("household_food_hauling_version", 0)) == 1:
		if not FoodAccess.enabled(fixture.get("resident_daily_life", {}).get("food_access", {})):
			return _start_failure("food_hauling_requires_food_access")
		fixture.resident_daily_life.food_access["hauling"] = FoodHauling.PROFILE.duplicate(true)
	if int(options.get("household_food_budget_version", 0)) not in [0, 1]:
		return _start_failure("unsupported_household_food_budget_version")
	if int(options.get("household_food_budget_version", 0)) == 1:
		if not FoodAccess.enabled(fixture.get("resident_daily_life", {}).get("food_access", {})):
			return _start_failure("food_budget_requires_food_access")
		fixture.resident_daily_life.food_access["household_budget"] = FoodBudget.PROFILE.duplicate(true)
	if int(options.get("household_purchase_funding_version", 0)) != 0:
		return _start_failure("unsupported_household_purchase_funding_version")
	if int(options.get("resident_subsistence_version", 0)) not in [0, 1]:
		return _start_failure("unsupported_resident_subsistence_version")
	if int(options.get("resident_subsistence_version", 0)) == 1:
		if not FoodAccess.enabled(fixture.get("resident_daily_life", {}).get("food_access", {})):
			return _start_failure("subsistence_requires_food_access")
		fixture.resident_daily_life.food_access["subsistence"] = Subsistence.PROFILE.duplicate(true)
	if options.get("community_rules_version", 0) not in [0, 1]:
		return _start_failure("unsupported_community_rules_version")
	if options.get("community_rules_version", 0) == 1:
		fixture["community_rules"] = Community.PROFILE.duplicate(true)
	if options.get("player_life_version", 0) not in [0, 1, 2]:
		return _start_failure("unsupported_player_life_version")
	if options.get("player_life_version", 0) == 1:
		fixture["player_life"] = PlayerLife.PROFILE.duplicate(true)
	elif options.get("player_life_version", 0) == 2:
		fixture["player_life"] = PlayerLife.PROFILE_V2.duplicate(true)
	if options.get("body_rules_version", 0) not in [0, 1]:
		return _start_failure("unsupported_body_rules_version")
	if options.get("body_rules_version", 0) == 1:
		fixture["body_rules"] = Body.PROFILE.duplicate(true)
	if options.get("world_danger_version", 0) not in [0, 1]:
		return _start_failure("unsupported_world_danger_version")
	if options.get("world_danger_version", 0) == 1:
		fixture["world_danger"] = WorldDangerSetup.PROFILE.duplicate(true)
		fixture.world_danger["seed"] = int(fixture.get("challenge_seed", 1))
	if options.get("work_rules_version", 0) not in [0, 1]:
		return _start_failure("unsupported_work_rules_version")
	if options.get("work_rules_version", 0) == 1:
		fixture["work_rules"] = loader.load_json(WorkRules.DEFAULT_PATH)
		if fixture.work_rules.is_empty():
			return _start_failure("work_rules_not_loaded")
	if options.get("content_extension_version", 0) not in [0, 1, 2]:
		return _start_failure("unsupported_content_extension_version")
	if options.has("content_extension_path") and options.get("content_extension_version", 0) not in [1, 2]:
		return _start_failure("content_path_requires_explicit_version")
	if options.get("content_extension_version", 0) in [1, 2]:
		var content_path := ContentExtension.V2_PATH if options.content_extension_version == 2 else ContentExtension.DEFAULT_PATH
		if not options.get("content_extension_path", content_path) is String:
			return _start_failure("invalid_content_extension_path")
		fixture["content_extension"] = loader.load_json(str(options.get("content_extension_path", content_path)))
		if fixture.content_extension.is_empty():
			return _start_failure("content_extension_not_loaded")
		if fixture.content_extension.get("version") != options.content_extension_version:
			return _start_failure("content_extension_version_mismatch")
	if options.get("integration_rules_version", 0) not in [0, 1, 2]:
		return _start_failure("unsupported_integration_rules_version")
	if options.get("integration_rules_version", 0) in [1, 2]:
		fixture["integration_rules"] = Integration.load_pack(int(options.integration_rules_version))
	if options.get("journey_rules_version", 0) not in [0, 1, 2, 3]:
		return _start_failure("unsupported_journey_rules_version")
	if options.get("journey_rules_version", 0) in [1, 2, 3]:
		fixture["journey_rules"] = JourneySetup.load_rules(int(options.journey_rules_version))
	if options.get("situation_rules_version", 0) not in [0, 1, 2]:
		return _start_failure("unsupported_situation_rules_version")
	if options.get("situation_rules_version", 0) in [1, 2]:
		if options.get("journey_rules_version", 0) != 3:
			return _start_failure("situations_require_roaming_clock")
		fixture["situation_rules"] = EquipmentIntents.rules(int(options.situation_rules_version))
		fixture.journey_rules.events = []
		fixture.journey_rules.sites = []
		fixture.journey_rules.caches = []
	if options.get("journey_utility_version", 0) not in [0, 1]:
		return _start_failure("unsupported_journey_utility_version")
	if options.get("journey_utility_version", 0) == 1:
		fixture["journey_utility_rules"] = PlayerLife.Utility.PROFILE.duplicate(true)
	if options.get("invitation_version", 0) not in [0, 1] or (options.get("invitation_version", 0) == 1 and options.get("wilderness_version") != 2):
		return _start_failure("invalid_invitation_version")
	if options.get("wilderness_version", 0) not in [0, 1, 2]:
		return _start_failure("unsupported_wilderness_version")
	if options.get("wilderness_version", 0) > 0:
		fixture["wilderness_rules"] = WildernessSetup.load_rules(int(options.wilderness_version))
		if options.get("invitation_version") == 1:
			fixture.wilderness_rules.mirror["invitation_version"] = 1
	var result := start_from_fixture_data(fixture, raw_rule_paths)
	if bool(result.get("success", false)):
		if (
			settlement_generation_report.is_empty()
			and resident_generation_report.is_empty()
			and organization_generation_report.is_empty()
		):
			fixture_source_path = fixture_path
			fixture_source_data = {}
	return result


func start_from_fixture_data(fixture: Dictionary, raw_rule_paths: Array) -> Dictionary:
	_reset_runtime()
	if fixture.is_empty():
		return _start_failure("fixture_not_loaded")
	var content_error := ContentExtension.validate(fixture.get("content_extension", {}))
	if content_error != "":
		return _start_failure(content_error)
	if not fixture.get("work_rules", {}) is Dictionary:
		return _start_failure("work_rules_not_dictionary")
	var community_error := Community.validate(fixture.get("community_rules", {}))
	if community_error != "":
		return _start_failure(community_error)
	var danger_error := WorldDangerSetup.validate(fixture.get("world_danger", {}))
	if danger_error != "":
		return _start_failure(danger_error)
	fixture = fixture.duplicate(true)
	var canon_result := CanonWorld.prepare(fixture)
	if not canon_result.ok:
		return _start_failure(str(canon_result.error))
	if int(fixture.get("resident_daily_life", {}).get("version", 0)) not in [0, 1]:
		return _start_failure("unsupported_resident_daily_life_version")
	var choice_error := ActivityChoice.validate(fixture.get("resident_daily_life", {}).get("activity_choice", {}))
	if choice_error != "":
		return _start_failure(choice_error)
	if int(fixture.get("resident_daily_life", {}).get("food_access", {}).get("version", 0)) not in [0, 1]:
		return _start_failure("unsupported_resident_food_access_version")
	var food_config: Dictionary = fixture.get("resident_daily_life", {}).get("food_access", {})
	var subsistence_error := Subsistence.validate_config(food_config.get("subsistence", {}))
	if subsistence_error != "":
		return _start_failure(subsistence_error)
	if Subsistence.enabled(food_config.get("subsistence", {})) and not FoodAccess.enabled(food_config):
		return _start_failure("subsistence_requires_food_access")
	var storage_config: Dictionary = food_config.get("worksite_storage", {})
	var storage_error := FoodStorage.validate_config(storage_config)
	if storage_error != "":
		return _start_failure(storage_error)
	if FoodStorage.enabled(storage_config) and not FoodAccess.enabled(food_config):
		return _start_failure("worksite_food_storage_requires_food_access")
	var carting_config: Dictionary = food_config.get("carting", {})
	var carting_error := FoodCarting.validate(carting_config)
	if carting_error != "":
		return _start_failure(carting_error)
	if FoodCarting.enabled(carting_config) and not FoodAccess.enabled(food_config):
		return _start_failure("food_carting_requires_food_access")
	var family_config: Dictionary = food_config.get("household_provisioning", {})
	var budget_config: Dictionary = food_config.get("household_budget", {})
	var budget_error := FoodBudget.validate_config(budget_config)
	if budget_error != "":
		return _start_failure(budget_error)
	if FoodBudget.enabled(budget_config) and (not FoodStorage.enabled(storage_config) or not FamilyFood.enabled(family_config)):
		return _start_failure("food_budget_requires_storage_and_family")
	if int(food_config.get("purchase_funding", {}).get("version", 0)) != 0:
		return _start_failure("unsupported_household_purchase_funding_version")
	var haul_config: Dictionary = food_config.get("hauling", {})
	var haul_error := FoodHauling.validate_config(haul_config)
	if haul_error != "":
		return _start_failure(haul_error)
	if FoodHauling.enabled(haul_config) and (not FoodStorage.enabled(storage_config) or not FamilyFood.enabled(family_config) or FoodCarting.enabled(carting_config)):
		return _start_failure("food_hauling_requires_storage_family_and_no_self_funded_carting")
	if int(family_config.get("version", 0)) not in [0, 1]:
		return _start_failure("unsupported_household_provisioning_version")
	if FamilyFood.enabled(family_config):
		if int(family_config.get("social_presence_version", 0)) not in [0, 1]:
			return _start_failure("unsupported_household_social_presence_version")
		if not FoodAccess.enabled(food_config):
			return _start_failure("household_provisioning_requires_food_access")
		if int(family_config.get("memory_hours", 0)) < 1 or int(family_config.get("maximum_recipients", 0)) not in range(1, 9) \
				or int(family_config.get("self_reserve", -1)) < 0 or int(family_config.get("minimum_support", -1)) < 0:
			return _start_failure("invalid_household_provisioning_config")
		if not family_config.get("travel_hours") is Dictionary:
			return _start_failure("invalid_household_provisioning_travel")
		for value: Variant in family_config.travel_hours.values():
			if not (value is int or value is float) or int(value) < 1:
				return _start_failure("invalid_household_provisioning_travel")
	if FoodAccess.enabled(food_config) and not DailyLife.enabled(fixture.get("resident_daily_life", {})):
		return _start_failure("food_access_requires_daily_life")
	var food_batch: Dictionary = food_config.get("production_batch", {})
	if int(food_batch.get("version", 0)) not in [0, 1]:
		return _start_failure("unsupported_food_production_batch_version")
	if FoodAccess.enabled(food_batch) and (int(food_batch.get("work_hours", 0)) < 1 or int(food_batch.get("portions", 0)) < 1):
		return _start_failure("invalid_food_production_batch")
	var settlement_result := _apply_settlement_generation(fixture)
	if not bool(settlement_result.get("ok", false)):
		var failed := _start_failure("settlement_generation_failed")
		failed["generation_error"] = str(settlement_result.get("error", ""))
		return failed
	fixture = settlement_result.get("fixture", fixture)
	settlement_generation_report = (
		settlement_result.get("report", {}) as Dictionary
	).duplicate(true)
	var generation_result := _apply_resident_generation(fixture)
	if not bool(generation_result.get("ok", false)):
		var failed := _start_failure("resident_generation_failed")
		failed["generation_error"] = str(generation_result.get("error", ""))
		return failed
	fixture = generation_result.get("fixture", fixture)
	resident_generation_report = (
		generation_result.get("report", {}) as Dictionary
	).duplicate(true)
	var organization_result := _apply_organization_generation(fixture)
	if not bool(organization_result.get("ok", false)):
		var failed := _start_failure("organization_generation_failed")
		failed["generation_error"] = str(organization_result.get("error", ""))
		return failed
	fixture = organization_result.get("fixture", fixture)
	organization_generation_report = (
		organization_result.get("report", {}) as Dictionary
	).duplicate(true)
	content_error = ContentExtension.prepare(fixture)
	if content_error != "":
		return _start_failure(content_error)
	danger_error = WorldDangerSetup.validate(fixture.get("world_danger", {}))
	if danger_error != "":
		return _start_failure(danger_error)
	FoodAccess.configure_fixture(fixture)
	if fixture.get("work_rules", {}).is_empty():
		FoodStorage.configure_fixture(fixture)
	FoodBudget.configure_fixture(fixture)
	CanonWorld.bind_locations(fixture)
	var economic_result := EconomicSetup.configure_fixture(fixture)
	if not bool(economic_result.get("ok", false)):
		return _start_failure(str(economic_result.get("error", "economic_setup_failed")))
	fixture = economic_result.get("fixture", fixture)

	var definition_report: Dictionary = registry.load_raw_definition_files([
		STATE_DEFS_PATH,
		OBJECT_DEFS_PATH,
		CHARACTER_FEATURE_DEFS_PATH,
		ITEM_DEFS_PATH,
		EQUIPMENT_SLOT_DEFS_PATH,
	])
	if not bool(definition_report.get("ok", false)):
		var failed := _start_failure("raw_definition_contract_invalid")
		failed["definition_report"] = definition_report
		return failed
	content_error = ContentExtension.register_items(fixture, registry)
	if content_error != "":
		return _start_failure(content_error)
	var integration_error := Integration.register_items(fixture, registry)
	if integration_error != "":
		return _start_failure(integration_error)
	var journey_item_error := JourneySetup.register_items(fixture, registry)
	if journey_item_error != "":
		return _start_failure(journey_item_error)
	var work_rules_error := WorkRules.configure(fixture, registry)
	if work_rules_error != "":
		return _start_failure(work_rules_error)
	content_error = ContentExtension.validate_compiled(fixture)
	if content_error != "":
		return _start_failure(content_error)
	content_error = ContentExtension.configure_commons(fixture)
	if content_error != "":
		return _start_failure(content_error)
	FoodStorage.configure_fixture(fixture, registry)
	community_error = Community.configure(fixture)
	if community_error != "":
		return _start_failure(community_error)
	danger_error = WorldDangerSetup.configure(fixture)
	if danger_error != "":
		return _start_failure(danger_error)
	var player_error := PlayerLife.configure(fixture)
	if player_error != "":
		return _start_failure(player_error)
	var body_error := Body.configure(fixture)
	if body_error != "":
		return _start_failure(body_error)
	integration_error = Integration.configure(fixture, registry)
	if integration_error != "":
		return _start_failure(integration_error)
	var journey_error := JourneySetup.configure(fixture, registry)
	if journey_error != "":
		return _start_failure(journey_error)
	if fixture.has("situation_rules"):
		var situation_rules: Variant = fixture.situation_rules
		if not situation_rules is Dictionary or (situation_rules.get("version") != 1 and situation_rules.get("version") != 2) or situation_rules.size() != EquipmentIntents.RULES.size() \
				or not EquipmentIntents.RULES.keys().all(func(key: String) -> bool: return situation_rules.get(key) == EquipmentIntents.rules(int(situation_rules.version))[key]) \
				or fixture.get("journey_rules", {}).get("version") != 3 or not fixture.get("journey_rules", {}).get("events", []).is_empty():
			return _start_failure("situation_bootstrap_mismatch")
	var utility_error := PlayerLife.Utility.validate(fixture)
	if utility_error != "":
		return _start_failure(utility_error)
	var wilderness_error := WildernessSetup.configure(fixture, registry)
	if wilderness_error != "":
		return _start_failure(wilderness_error)
	registry.load_action_rules(raw_rule_paths)
	rules = registry.get_action_rules()
	fixture_source_data = fixture.duplicate(true)
	rule_source_paths = raw_rule_paths.duplicate(true)
	context = SimContextModel.new(fixture)
	fixture_id = str(fixture.get("fixture_id", ""))
	if fixture_id == "":
		return _start_failure("missing_fixture_id")
	if str(context.world_id) == "":
		context.world_id = "world.%s" % fixture_id

	_configure_world_time(fixture)
	travel_routes = (fixture.get("travel_routes", []) as Array).duplicate(true)
	challenge_definitions = (
		fixture.get("challenges", []) as Array
	).duplicate(true)
	combat_encounter_definitions = (
		fixture.get("combat_encounters", []) as Array
	).duplicate(true)
	combat_encounter_seed = int(fixture.get(
		"combat_encounter_seed",
		fixture.get("challenge_seed", 1)
	))
	return_echo_definitions = (
		fixture.get("return_echoes", []) as Array
	).duplicate(true)
	investigation_definitions = (
		fixture.get("investigations", []) as Array
	).duplicate(true)
	market_policies = (
		fixture.get("market_policies", []) as Array
	).duplicate(true)
	var autonomous_rule_data: Dictionary = registry.load_json(
		AUTONOMOUS_ACTION_RULES_PATH
	)
	autonomous_action_rules = (
		autonomous_rule_data.get("rules", []) as Array
	).duplicate(true)
	autonomous_action_rules.append_array(
		(fixture.get("autonomous_action_rules", []) as Array).duplicate(true)
	)
	var need_profile_data: Dictionary = registry.load_json(
		NPC_NEED_PROFILES_PATH
	)
	npc_need_profiles = (
		need_profile_data.get("profiles", []) as Array
	).duplicate(true)
	npc_need_profiles.append_array(
		(fixture.get("npc_need_profiles", []) as Array).duplicate(true)
	)
	ContentExtension.Meal.configure_needs(npc_need_profiles, fixture)
	Body.configure_needs(npc_need_profiles, fixture)
	world_tick_adapter.configure_autonomous_actions(
		autonomous_action_rules
	)
	world_tick_adapter.configure_need_profiles(npc_need_profiles)
	npc_livelihood_profiles = (
		fixture.get("generated_livelihood_profiles", []) as Array
	).duplicate(true)
	world_tick_adapter.configure_livelihood_profiles(
		npc_livelihood_profiles
	)
	settlement_network_runtime = (
		fixture.get("settlement_network_runtime", {}) as Dictionary
	).duplicate(true)
	world_tick_adapter.configure_settlement_network(
		settlement_network_runtime
	)
	var daily_config: Dictionary = fixture.get("resident_daily_life", {}).duplicate(true)
	if WildernessSetup.shared(fixture):
		daily_config["mirror_sites"] = WildernessSetup.sites(fixture)
	if fixture.has("situation_rules"):
		daily_config["situation_rules"] = fixture.situation_rules.duplicate(true)
	world_tick_adapter.configure_daily_life(daily_config, travel_routes)
	var organization_runtime_config := (
		fixture.get("organization_runtime", {}) as Dictionary
	).duplicate(true)
	var organization_generation_config: Dictionary = fixture.get(
		"organization_generation", {}
	)
	var organization_definition_path := str(
		organization_generation_config.get("definition_path", "")
	)
	if (
		bool(organization_runtime_config.get("lifecycle_enabled", false))
		and organization_definition_path != ""
	):
		var organization_definition: Dictionary = registry.load_json(
			organization_definition_path
		)
		organization_runtime_config["lifecycle_prototypes"] = (
			organization_definition.get("prototypes", []) as Array
		).duplicate(true)
	world_tick_adapter.configure_organization_runtime(
		organization_runtime_config
	)
	challenge_rng.seed = int(fixture.get("challenge_seed", 1))
	var initial_store_report := _create_stores(fixture)
	if not bool(initial_store_report.get("ok", false)):
		var failed := _start_failure("fixture_initial_store_data_invalid")
		failed["initial_store_report"] = initial_store_report
		return failed
	var entity_report: Dictionary = stores["entity_store"].get_contract_report()
	var state_report: Dictionary = stores["state_store"].get_contract_report()
	var character_feature_report: Dictionary = stores[
		"character_feature_store"
	].get_contract_report()
	var item_report: Dictionary = stores["item_store"].get_contract_report()
	var equipment_report: Dictionary = stores[
		"equipment_store"
	].get_contract_report()
	if not bool(entity_report.get("ok", false)) or not bool(
		state_report.get("ok", false)
	) or not bool(character_feature_report.get("ok", false)) or not bool(
		item_report.get("ok", false)
	) or not bool(
		equipment_report.get("ok", false)
	):
		var failed := _start_failure("fixture_store_contract_invalid")
		failed["entity_report"] = entity_report
		failed["state_report"] = state_report
		failed["character_feature_report"] = character_feature_report
		failed["item_report"] = item_report
		failed["equipment_report"] = equipment_report
		return failed
	context.release_runtime_sources()
	var economic_error := _validate_economic_references()
	if economic_error != "":
		return _start_failure(economic_error)
	initialized = true
	return {
		"success": true,
		"fixture_id": fixture_id,
		"rule_count": rules.size(),
		"challenge_definition_count": challenge_definitions.size(),
		"combat_encounter_definition_count": combat_encounter_definitions.size(),
		"combat_encounter_seed": combat_encounter_seed,
		"return_echo_definition_count": return_echo_definitions.size(),
		"investigation_definition_count": investigation_definitions.size(),
		"autonomous_action_rule_count": autonomous_action_rules.size(),
		"npc_need_profile_count": npc_need_profiles.size(),
		"settlement_generation": settlement_generation_report.duplicate(true),
		"resident_generation": resident_generation_report.duplicate(true),
		"organization_generation": organization_generation_report.duplicate(true),
		"candidate_count": get_action_candidates().size(),
		"definition_count": int(definition_report.get(
			"total_definition_count",
			0
		)),
		"definition_report": definition_report,
		"entity_contract_report": entity_report,
		"state_contract_report": state_report,
		"character_feature_contract_report": character_feature_report,
		"item_contract_report": item_report,
		"equipment_contract_report": equipment_report,
		"time": get_time_summary(),
	}


func is_ready() -> bool:
	return initialized


func get_snapshot() -> Variant:
	if not initialized:
		return null
	var snapshot = snapshot_builder.build_snapshot(context, stores, false, get_time_summary())
	snapshot.location = IndustryCatalog.location(snapshot, snapshot.location)
	return snapshot


func get_market_stock_view(
		market_policy_id: String,
		buyer_entity_id: String = ""
) -> Dictionary:
	if not initialized:
		return {"offers": [], "error": "session_not_ready"}
	var policy := _find_market_policy(market_policy_id)
	if policy.is_empty():
		return {"offers": [], "error": "market_policy_not_found"}
	var buyer_id := buyer_entity_id
	if buyer_id == "":
		buyer_id = str(context.actor_id)
	return market_service.build_stock_view(policy, stores, buyer_id)


func execute_market_trade(
		market_policy_id: String,
		intent: Dictionary
) -> Dictionary:
	if not initialized:
		return {"success": false, "error": "session_not_ready"}
	var policy := _find_market_policy(market_policy_id)
	if policy.is_empty():
		return {"success": false, "error": "market_policy_not_found"}
	var normalized := intent.duplicate(true)
	if str(normalized.get("buyer_entity_id", "")) == "":
		normalized["buyer_entity_id"] = str(context.actor_id)
	return market_service.execute_trade(
		policy,
		normalized,
		stores,
		writer,
		get_time_summary()
	)


func get_action_candidates(snapshot: Variant = null) -> Array:
	if snapshot == null:
		snapshot = get_snapshot()
	if snapshot == null:
		return []
	return affordance_system.generate_candidates(snapshot, rules)


func get_action_options(snapshot: Variant = null) -> Array:
	if initialized and WorldDanger.enabled(fixture_source_data.get("world_danger", {})) and not get_combat_encounter_options(snapshot).is_empty():
		return []
	var rows: Array = []
	for candidate: Variant in get_action_candidates(snapshot):
		rows.append(candidate.to_dict())
	return rows


func get_travel_options(snapshot: Variant = null) -> Array:
	if initialized and PlayerLife.enabled(fixture_source_data) and stores.state_store.get_state(str(context.actor_id), "daily_route_id", "") != "":
		return []
	if initialized and WorldDanger.enabled(fixture_source_data.get("world_danger", {})) and not get_combat_encounter_options(snapshot).is_empty():
		return []
	if not initialized:
		return []
	var rows: Array = []
	if snapshot == null:
		snapshot = get_snapshot()
	var food_count := int(snapshot.get_player_value("food_count", 0))
	for route: Dictionary in _current_travel_routes(snapshot):
		if str(route.get("from_location_id", "")) != context.location_id:
			continue
		if not _route_discovery_requirements_met(route, snapshot):
			continue
		var to_location_id := str(route.get("to_location_id", ""))
		var destination: Dictionary = context.get_location(to_location_id)
		destination = IndustryCatalog.location(snapshot, destination)
		var route_food_cost := int(route.get("food_cost", 0))
		var food_cost := maxi(route_food_cost, 0)
		var access_contract_valid := _route_access_contract_valid(route)
		var access_allowed := _route_access_time_allows(route)
		var required_items_ready := _route_required_items_met(
			route,
			snapshot
		)
		var can_travel := (
			not destination.is_empty()
			and bool(route.get("enabled", true))
			and int(route.get("hours", 0)) > 0
			and route_food_cost >= 0
			and food_count >= food_cost
			and access_contract_valid
			and access_allowed
			and required_items_ready
		)
		rows.append({
			"route_id": str(route.get("route_id", "")),
			"from_location_id": context.location_id,
			"to_location_id": to_location_id,
			"destination_name": str(
				destination.get("display_name", to_location_id)
			),
			"label": str(route.get("label", "前往新的地点")),
			"hours": int(route.get("hours", 0)),
			"food_cost": food_cost,
			"access_hint": str(route.get("access_hint", "")),
			"can_travel": can_travel,
			"blocked_reason": (
				"" if can_travel else _travel_blocked_reason(
					route,
					destination,
					int(route.get("hours", 0)),
					food_count,
					route_food_cost,
					snapshot
				)
			),
		})
	return rows


func get_challenge_options(snapshot: Variant = null) -> Array:
	if not initialized:
		return []
	if snapshot == null:
		snapshot = get_snapshot()
	var rows: Array = []
	for challenge: Dictionary in challenge_definitions:
		if str(challenge.get("location_id", "")) != context.location_id:
			continue
		if not _challenge_requirements_met(challenge, snapshot):
			continue
		var target_id := str(challenge.get("target_entity_id", ""))
		if snapshot.get_entity(target_id).is_empty():
			continue
		var status_key := str(
			challenge.get("status_state_key", "challenge_status")
		)
		var available_status := str(
			challenge.get("available_status", "available")
		)
		if str(snapshot.get_entity_state(
			target_id,
			status_key,
			available_status
		)) != available_status:
			continue

		var preparation: Dictionary = challenge.get("preparation", {})
		var preparation_state_key := str(
			preparation.get("state_key", "prepared")
		)
		var prepared := bool(snapshot.get_entity_state(
			target_id,
			preparation_state_key,
			false
		))
		var stat_key := str(challenge.get("stat_key", "perception"))
		var stat_value := int(snapshot.get_player_value(stat_key, 0))
		var preparation_bonus := int(preparation.get("bonus", 0))
		var check_text := "d%d + %s %d%s / 难度 %d" % [
			int(challenge.get("die_sides", 20)),
			str(challenge.get("stat_label", stat_key)),
			stat_value,
			(
				" + 准备 %d" % preparation_bonus
				if prepared
				else ""
			),
			int(challenge.get("difficulty", 10)),
		]
		if not prepared and not preparation.is_empty():
			rows.append({
				"option_id": str(preparation.get(
					"option_id",
					"prepare:%s" % str(challenge.get("challenge_id", ""))
				)),
				"challenge_id": str(challenge.get("challenge_id", "")),
				"option_type": "prepare",
				"action_type": "preparation",
				"label": str(preparation.get("label", "[准备] 检查危险")),
				"hours": int(preparation.get("hours", 1)),
				"risk_label": str(challenge.get("risk_label", "未知")),
				"risk_description": str(
					challenge.get("risk_description", "")
				),
				"check_text": check_text,
				"preparation_only": bool(
					challenge.get("preparation_only", false)
				),
				"preparation_applied": false,
				"preparation_bonus": preparation_bonus,
				"can_execute": true,
				"blocked_reason": "",
			})

		if not bool(challenge.get("preparation_only", false)):
			var attempt: Dictionary = challenge.get("attempt", {})
			rows.append({
				"option_id": str(attempt.get(
					"option_id",
					"attempt:%s" % str(challenge.get("challenge_id", ""))
				)),
				"challenge_id": str(challenge.get("challenge_id", "")),
				"option_type": "attempt",
				"action_type": "danger",
				"label": str(attempt.get("label", "[危险] 尝试进入")),
				"hours": int(
					attempt.get("hours", challenge.get("hours", 1))
				),
				"risk_label": str(challenge.get("risk_label", "未知")),
				"risk_description": str(
					challenge.get("risk_description", "")
				),
				"check_text": check_text,
				"preparation_applied": prepared,
				"preparation_bonus": preparation_bonus if prepared else 0,
				"success_hint": str(
					(challenge.get("success", {}) as Dictionary).get(
						"hint",
						""
					)
				),
				"failure_hint": str(
					(challenge.get("failure", {}) as Dictionary).get(
						"hint",
						""
					)
				),
				"can_execute": true,
				"blocked_reason": "",
			})
	return rows


func get_combat_encounter_options(snapshot: Variant = null) -> Array:
	if initialized and WorldDanger.enabled(fixture_source_data.get("world_danger", {})):
		return WorldDanger.new().options(get_snapshot() if snapshot == null else snapshot,
			str(context.player.get("id", "player")), get_time_summary(), fixture_source_data.world_danger, registry)
	if not initialized:
		return []
	if snapshot == null:
		snapshot = get_snapshot()
	var rows: Array = []
	for encounter: Dictionary in _active_combat_encounter_definitions(snapshot):
		if not _combat_encounter_requirements_met(encounter, snapshot):
			continue
		if (
			_combat_encounter_resolved(encounter, snapshot)
			or _combat_encounter_group_resolved(encounter, snapshot)
		):
			continue
		var enemy: Dictionary = encounter.get("enemy", {})
		if snapshot.get_entity(str(enemy.get("entity_id", ""))).is_empty():
			continue
		for approach_value: Variant in encounter.get("approaches", []):
			if not approach_value is Dictionary:
				continue
			var approach := approach_value as Dictionary
			var approach_id := str(approach.get("approach_id", ""))
			var preview: Dictionary = combat_encounter_resolver.preview(
				encounter, snapshot, approach_id
			)
			if not bool(preview.get("ok", false)):
				continue
			rows.append({
				"option_id": str(approach.get(
					"option_id",
					"combat:%s:%s" % [
						str(encounter.get("encounter_id", "")),
						approach_id,
					]
				)),
				"encounter_id": str(encounter.get("encounter_id", "")),
				"selection_group_id": str(encounter.get(
					"selection_group_id", ""
				)),
				"selection_context": _combat_selection_context(encounter),
				"encounter_title": str(encounter.get(
					"title", "眼前的遭遇"
				)),
				"encounter_description": str(encounter.get(
					"description", ""
				)),
				"approach_id": approach_id,
				"label": str(approach.get("label", "处理遭遇")),
				"action_type": str(approach.get("action_type", "danger")),
				"hours": maxi(int(approach.get("hours", 1)), 1),
				"preview": preview.duplicate(true),
				"can_execute": bool(preview.get("can_execute", true)),
				"blocked_reason": str(preview.get("blocked_reason", "")),
			})
	return rows


func get_combat_encounter_director_summary() -> Dictionary:
	if not initialized:
		return {}
	var active := _active_combat_encounter_definitions(get_snapshot())
	var active_ids: Array[String] = []
	for encounter: Dictionary in active:
		active_ids.append(str(encounter.get("encounter_id", "")))
	return {
		"seed": combat_encounter_seed,
		"selections": combat_encounter_selections.duplicate(true),
		"selection_count": combat_encounter_selections.size(),
		"reports": combat_encounter_selection_reports.duplicate(true),
		"active_encounter_ids": active_ids,
	}


func get_return_echo_options(snapshot: Variant = null) -> Array:
	if not initialized:
		return []
	if snapshot == null:
		snapshot = get_snapshot()
	var rows: Array = []
	for definition: Dictionary in return_echo_definitions:
		if not _return_echo_is_available(definition, snapshot):
			continue
		var target_id := str(definition.get("target_entity_id", ""))
		var target: Dictionary = snapshot.get_entity(target_id)
		var item_id := str(definition.get("required_item_id", ""))
		var item: Dictionary = snapshot.get_item(item_id)
		rows.append({
			"option_id": str(
				definition.get(
					"option_id",
					"return_echo:%s"
					% str(definition.get("echo_id", ""))
				)
			),
			"echo_id": str(definition.get("echo_id", "")),
			"target_entity_id": target_id,
			"target_display_name": str(
				target.get("display_name", target_id)
			),
			"item_id": item_id,
			"item_display_name": str(
				item.get("display_name", item_id)
			),
			"label": str(
				definition.get("label", "[旧物] 请对方辨认")
			),
			"hours": int(definition.get("hours", 1)),
			"action_type": "relic",
			"hint": str(
				definition.get(
					"hint",
					"让眼前的人辨认你从旅途中带回的旧物。"
				)
			),
			"can_execute": true,
			"blocked_reason": "",
		})
	return rows


func execute_return_echo_option(
		option_id: String,
		metadata: Dictionary = {}
) -> Dictionary:
	if not initialized:
		return _return_echo_failure(
			"session_not_initialized",
			option_id
		)
	var option := _find_return_echo_option(option_id)
	if option.is_empty():
		return _return_echo_failure(
			"return_echo_option_not_found",
			option_id
		)
	var definition := _find_return_echo_definition(
		str(option.get("echo_id", ""))
	)
	if definition.is_empty():
		return _return_echo_failure(
			"return_echo_definition_not_found",
			option_id
		)
	var hours := int(option.get("hours", 1))
	if hours <= 0:
		return _return_echo_failure(
			"invalid_return_echo_hours",
			option_id
		)

	var tick_result := advance_time(
		hours,
		"after_return_echo",
		{
			"scope_type": "location",
			"scope_id": context.location_id,
			"source": str(
				metadata.get(
					"source",
					"SimSession.execute_return_echo_option"
				)
			),
			"label": str(option.get("label", "辨认旧物")),
		}
	)
	if not bool(tick_result.get("success", false)):
		return _return_echo_failure(
			str(tick_result.get("error_reason", "world_tick_failed")),
			option_id
		)

	var transaction_result: Variant = return_echo_resolver.resolve(
		definition,
		get_snapshot(),
		return_echo_count + 1,
		get_time_summary()
	)
	if str(transaction_result.contract_status) == "invalid_contract":
		return _return_echo_failure(
			str(transaction_result.error_reason),
			option_id
		)
	writer.apply_result(transaction_result, stores)

	var event_id := return_echo_count + 1
	var log_entry := _build_return_echo_log_entry(
		option,
		transaction_result,
		event_id
	)
	world_log.append_entry(log_entry)
	return_echo_count += 1
	return {
		"success": true,
		"error": "",
		"fixture_id": fixture_id,
		"option_id": option_id,
		"echo_id": str(option.get("echo_id", "")),
		"item_id": str(option.get("item_id", "")),
		"target_id": str(option.get("target_entity_id", "")),
		"transaction_result": transaction_result.to_dict(),
		"tick_result": tick_result,
		"world_log_entry": log_entry.duplicate(true),
		"time": get_time_summary(),
		"return_echo_count": return_echo_count,
		"store_summary": get_store_summary(),
	}


func get_investigation_options(snapshot: Variant = null) -> Array:
	if not initialized:
		return []
	if snapshot == null:
		snapshot = get_snapshot()
	var rows: Array = []
	for lead: Dictionary in snapshot.get_open_investigation_leads():
		var definition := _find_investigation_definition(
			str(lead.get("lead_id", ""))
		)
		if (
			definition.is_empty()
			or not _investigation_lead_is_available(
				definition,
				lead,
				snapshot
			)
		):
			continue
		var investigate: Dictionary = definition.get("investigate", {})
		if not investigate.is_empty():
			rows.append(_investigation_option_row(
				investigate,
				lead
			))
		var defer: Dictionary = definition.get("defer", {})
		if (
			str(lead.get("disposition", "fresh")) == "fresh"
			and not defer.is_empty()
		):
			rows.append(_investigation_option_row(defer, lead))
	return rows


func execute_investigation_option(
		option_id: String,
		metadata: Dictionary = {}
) -> Dictionary:
	if not initialized:
		return _investigation_failure(
			"session_not_initialized",
			option_id
		)
	var option := _find_investigation_option(option_id)
	if option.is_empty():
		return _investigation_failure(
			"investigation_option_not_found",
			option_id
		)
	var lead_id := str(option.get("lead_id", ""))
	var lead: Dictionary = get_snapshot().get_investigation_lead(
		lead_id
	)
	var definition := _find_investigation_definition(lead_id)
	if lead.is_empty() or definition.is_empty():
		return _investigation_failure(
			"investigation_definition_not_found",
			option_id
		)
	var hours := int(option.get("hours", 0))
	if hours <= 0:
		return _investigation_failure(
			"invalid_investigation_hours",
			option_id
		)

	var option_type := str(option.get("option_type", ""))
	var tick_result := advance_time(
		hours,
		"after_investigation_%s" % option_type,
		{
			"scope_type": "location",
			"scope_id": context.location_id,
			"source": str(
				metadata.get(
					"source",
					"SimSession.execute_investigation_option"
				)
			),
			"label": str(option.get("label", "处理调查方向")),
		}
	)
	if not bool(tick_result.get("success", false)):
		return _investigation_failure(
			str(tick_result.get("error_reason", "world_tick_failed")),
			option_id
		)

	var event_id := (
		investigation_count
		+ investigation_defer_count
		+ 1
	)
	var transaction_result: Variant = investigation_resolver.resolve(
		definition,
		lead,
		option_type,
		get_snapshot(),
		event_id,
		get_time_summary()
	)
	if str(transaction_result.contract_status) == "invalid_contract":
		return _investigation_failure(
			str(transaction_result.error_reason),
			option_id
		)
	writer.apply_result(transaction_result, stores)

	var log_entry := _build_investigation_log_entry(
		option,
		transaction_result,
		event_id
	)
	world_log.append_entry(log_entry)
	if option_type == "defer":
		investigation_defer_count += 1
	else:
		investigation_count += 1
	return {
		"success": true,
		"error": "",
		"fixture_id": fixture_id,
		"option_id": option_id,
		"option_type": option_type,
		"lead_id": lead_id,
		"transaction_result": transaction_result.to_dict(),
		"tick_result": tick_result,
		"world_log_entry": log_entry.duplicate(true),
		"time": get_time_summary(),
		"investigation_count": investigation_count,
		"investigation_defer_count": investigation_defer_count,
		"store_summary": get_store_summary(),
	}


func execute_combat_encounter_option(
		option_id: String,
		metadata: Dictionary = {}
) -> Dictionary:
	if option_id.begins_with("world_combat:") and initialized:
		return _execute_world_combat(option_id)
	if not initialized:
		return _combat_encounter_failure(
			"session_not_initialized", option_id
		)
	var option := _find_combat_encounter_option(option_id)
	if option.is_empty():
		return _combat_encounter_failure(
			"combat_encounter_option_not_found", option_id
		)
	if not bool(option.get("can_execute", false)):
		return _combat_encounter_failure(
			"combat_encounter_option_blocked", option_id
		)
	var encounter := _find_combat_encounter_definition(
		str(option.get("encounter_id", ""))
	)
	if encounter.is_empty():
		return _combat_encounter_failure(
			"combat_encounter_not_found", option_id
		)

	var roll := 0
	if metadata.has("roll_override"):
		if str(metadata.get("source", "")) != "test_injection":
			return _combat_encounter_failure(
				"roll_override_requires_test_injection", option_id
			)
		roll = int(metadata.get("roll_override", 0))
		if roll < 1 or roll > 6:
			return _combat_encounter_failure(
				"invalid_roll_override", option_id
			)
	else:
		roll = challenge_rng.randi_range(1, 6)

	var hours := int(option.get("hours", 1))
	var tick_result := advance_time(
		hours,
		"after_combat_encounter",
		{
			"scope_type": "location",
			"scope_id": context.location_id,
			"source": "SimSession.execute_combat_encounter_option",
			"label": str(option.get("label", "处理遭遇")),
		}
	)
	if not bool(tick_result.get("success", false)):
		return _combat_encounter_failure(
			str(tick_result.get("error_reason", "world_tick_failed")),
			option_id
		)

	var event_id := combat_encounter_count + 1
	var transaction_result: Variant = (
		combat_encounter_resolver.resolve_attempt(
			encounter,
			get_snapshot(),
			str(option.get("approach_id", "")),
			roll,
			event_id,
			get_time_summary()
		)
	)
	if not writer.apply_result(transaction_result, stores):
		var failed := _combat_encounter_failure(
			str(transaction_result.error_reason), option_id
		)
		failed["transaction_result"] = transaction_result.to_dict()
		failed["tick_result"] = tick_result
		return failed

	var log_entry := _build_combat_encounter_log_entry(
		option, transaction_result, event_id, roll
	)
	world_log.append_entry(log_entry)
	combat_encounter_count += 1
	var narrative: Dictionary = transaction_result.narrative_result
	return {
		"success": true,
		"error": "",
		"fixture_id": fixture_id,
		"option_id": option_id,
		"encounter_id": str(option.get("encounter_id", "")),
		"approach_id": str(option.get("approach_id", "")),
		"selection_group_id": str(option.get("selection_group_id", "")),
		"outcome": str(narrative.get("outcome", "")),
		"hours": hours,
		"roll": roll,
		"preview": option.get("preview", {}),
		"transaction_result": transaction_result.to_dict(),
		"tick_result": tick_result,
		"world_log_entry": log_entry.duplicate(true),
		"time": get_time_summary(),
		"combat_encounter_count": combat_encounter_count,
		"combat_encounter_selections": (
			combat_encounter_selections.duplicate(true)
		),
		"store_summary": get_store_summary(),
	}


func _execute_world_combat(option_id: String) -> Dictionary:
	var option := _find_combat_encounter_option(option_id)
	if option.is_empty():
		return _combat_encounter_failure("world_combat_option_unavailable", option_id)
	var tick := get_time_summary()
	var actor := str(context.player.get("id", "player"))
	var snapshot: Variant = get_snapshot()
	var threat: Dictionary = snapshot.get_entity(str(option.enemy_id))
	var result: Variant = WorldDanger.new().resolve_round(snapshot, actor, threat, str(option.approach_id),
		challenge_rng.randi_range(1, 6), tick, fixture_source_data.world_danger, registry)
	# The selected round occupies the following hour; the hourly AI must not act twice.
	result.add_state_change({"entity_id": actor, "key": "danger_round_hour", "to": WorldDanger.hour(tick) + 1})
	if not writer.apply_result(result, stores):
		return _combat_encounter_failure(result.error_reason, option_id)
	var advanced := advance_time(1, "world_combat_round", {"scope_type": "global", "scope_id": "", "source": "world_combat"})
	if not advanced.get("success", false):
		return _combat_encounter_failure("world_combat_tick_failed", option_id)
	if not result.narrative_result.get("ended", false):
		var after: Variant = get_snapshot()
		if WorldDanger.opponent(after, actor, get_time_summary(), fixture_source_data.world_danger).is_empty():
			var ending := WorldDanger.departure_reason(after, after.get_entity(str(threat.id)), get_time_summary(), fixture_source_data.world_danger)
			result.narrative_result["ended"] = true
			result.narrative_result["end_reason"] = ending.reason
			result.narrative_result["end_source_fact_ids"] = ending.source_fact_ids
			result.narrative_result["title"] = "交锋结束"
			result.narrative_result["summary"] += "\n随后，" + str(ending.summary)
	combat_encounter_count += 1
	var log_entry := _build_combat_encounter_log_entry(option, result, combat_encounter_count, int(result.narrative_result.roll))
	world_log.append_entry(log_entry)
	return {"success": true, "option_id": option_id, "hours": 1, "outcome": result.narrative_result.outcome,
		"preview": option.preview,
		"transaction_result": result.to_dict(), "tick_result": advanced, "world_log_entry": log_entry,
		"time": get_time_summary(), "combat_encounter_count": combat_encounter_count}


func recover_from_danger() -> Dictionary:
	if not initialized or not WorldDanger.enabled(fixture_source_data.get("world_danger", {})):
		return {"success": false, "error": "world_danger_not_enabled"}
	if PlayerLife.enabled(fixture_source_data) and stores.state_store.get_state(str(context.actor_id), "daily_route_id", "") != "":
		return {"success": false, "error": "cannot_rest_while_traveling"}
	var snapshot: Variant = get_snapshot()
	var actor := str(context.player.get("id", "player"))
	if not get_combat_encounter_options(snapshot).is_empty():
		return {"success": false, "error": "cannot_rest_in_combat"}
	var now := WorldDanger.hour(get_time_summary())
	var nourished := int(snapshot.get_player_value("danger_rest_nourished_until", 0)) > now
	var needs_food := int(snapshot.get_player_value("health", 100)) < 100 or not WorldDanger.wounds(snapshot, actor).is_empty()
	var food := WorldDanger.recovery_food(snapshot, actor)
	var transaction := preload("res://scripts/sim/transaction/transaction_result.gd").new()
	if needs_food and not nourished and not food.is_empty():
		var fact := {"fact_id": "fact.world_danger_recovery_meal.%s.%d" % [actor, now],
			"fact_type": "actor_ate_for_recovery", "actor_id": actor, "source_id": actor,
			"item_instance_id": food.item_instance_id, "location_id": context.location_id,
			"day": current_day, "hour": current_hour, "summary": "吃掉一份随身食物，支持接下来六小时的休养。"}
		transaction.add_fact(fact)
		transaction.add_item_change({"operation": "consume", "item_instance_id": food.item_instance_id, "quantity": 1,
			"beneficiary_id": actor, "provider_id": actor, "source_fact_ids": [fact.fact_id]})
		transaction.add_state_change({"entity_id": actor, "key": "danger_rest_nourished_until", "to": now + 6})
		transaction.add_state_change({"entity_id": actor, "key": "hunger", "degrade": 2})
		ContentExtension.Meal.append(transaction, actor, food, fixture_source_data.get("content_extension", {}).get("meal_rules", {}), get_time_summary())
	transaction.add_state_change({"entity_id": actor, "key": "daily_activity", "to": "resting"})
	transaction.mark_resolved("world_danger_rest")
	if not writer.apply_result(transaction, stores):
		return {"success": false, "error": transaction.error_reason}
	var result := advance_time(1, "world_danger_rest", {"scope_type": "global", "scope_id": "", "source": "world_danger_rest"})
	var finish := preload("res://scripts/sim/transaction/transaction_result.gd").new()
	finish.add_state_change({"entity_id": actor, "key": "daily_activity", "to": "home"})
	if not writer.apply_result(finish, stores):
		return {"success": false, "error": finish.error_reason}
	return result


func execute_challenge_option(
		option_id: String,
		metadata: Dictionary = {}
) -> Dictionary:
	if not initialized:
		return _challenge_failure("session_not_initialized", option_id)
	var option := _find_challenge_option(option_id)
	if option.is_empty():
		return _challenge_failure("challenge_option_not_found", option_id)
	var challenge := _find_challenge_definition(
		str(option.get("challenge_id", ""))
	)
	if challenge.is_empty():
		return _challenge_failure("challenge_not_found", option_id)

	var option_type := str(option.get("option_type", ""))
	var die_sides := int(challenge.get("die_sides", 20))
	var roll := 0
	if option_type == "attempt":
		if metadata.has("roll_override"):
			if str(metadata.get("source", "")) != "test_injection":
				return _challenge_failure(
					"roll_override_requires_test_injection",
					option_id
				)
			roll = int(metadata.get("roll_override", 0))
			if roll < 1 or roll > die_sides:
				return _challenge_failure("invalid_roll_override", option_id)
		else:
			roll = challenge_rng.randi_range(1, die_sides)
	elif option_type != "prepare":
		return _challenge_failure("invalid_challenge_option", option_id)

	var hours := int(option.get("hours", 1))
	if hours <= 0:
		return _challenge_failure("invalid_challenge_hours", option_id)
	var tick_result := advance_time(
		hours,
		"after_challenge_%s" % option_type,
		{
			"scope_type": "location",
			"scope_id": context.location_id,
			"source": "SimSession.execute_challenge_option",
			"label": str(option.get("label", "challenge")),
		}
	)
	if not bool(tick_result.get("success", false)):
		return _challenge_failure(
			str(tick_result.get("error_reason", "world_tick_failed")),
			option_id
		)

	var snapshot: Variant = get_snapshot()
	var event_id := challenge_count + challenge_preparation_count + 1
	var transaction_result: Variant
	if option_type == "prepare":
		transaction_result = challenge_resolver.resolve_preparation(
			challenge,
			snapshot,
			event_id
		)
	else:
		transaction_result = challenge_resolver.resolve_attempt(
			challenge,
			snapshot,
			roll,
			event_id,
			get_time_summary()
		)
	writer.apply_result(transaction_result, stores)

	var log_entry := _build_challenge_log_entry(
		option,
		transaction_result,
		event_id
	)
	world_log.append_entry(log_entry)
	if option_type == "prepare":
		challenge_preparation_count += 1
	else:
		challenge_count += 1

	var narrative: Dictionary = transaction_result.narrative_result
	return {
		"success": str(transaction_result.contract_status)
			!= "invalid_contract",
		"error": str(transaction_result.error_reason),
		"fixture_id": fixture_id,
		"option_id": option_id,
		"challenge_id": str(option.get("challenge_id", "")),
		"option_type": option_type,
		"outcome": str(narrative.get("outcome", "")),
		"hours": hours,
		"roll": roll,
		"transaction_result": transaction_result.to_dict(),
		"tick_result": tick_result,
		"world_log_entry": log_entry.duplicate(true),
		"time": get_time_summary(),
		"challenge_count": challenge_count,
		"challenge_preparation_count": challenge_preparation_count,
		"store_summary": get_store_summary(),
	}


func travel(route_id: String, metadata: Dictionary = {}) -> Dictionary:
	if not initialized:
		return _travel_failure("session_not_initialized", route_id)

	var pre_travel_snapshot: Variant = get_snapshot()
	var route := _find_travel_route(route_id, context.location_id, pre_travel_snapshot)
	if route.is_empty():
		return _travel_failure("route_not_found", route_id)
	if not bool(route.get("enabled", true)):
		return _travel_failure("route_closed", route_id)
	if not _route_discovery_requirements_met(route, pre_travel_snapshot):
		return _travel_failure("route_not_discovered", route_id)

	var to_location_id := str(route.get("to_location_id", ""))
	var destination: Dictionary = context.get_location(to_location_id)
	var hours := int(route.get("hours", 0))
	var food_cost := int(route.get("food_cost", 0))
	if destination.is_empty():
		return _travel_failure("destination_not_found", route_id)
	if (
		hours <= 0
		or food_cost < 0
		or not _route_access_contract_valid(route)
	):
		return _travel_failure("invalid_route_contract", route_id)
	if not _route_access_time_allows(route):
		return _travel_failure("outside_access_window", route_id)
	if not _route_required_items_met(route, pre_travel_snapshot):
		return _travel_failure("missing_required_item", route_id)
	if int(pre_travel_snapshot.get_player_value("food_count", 0)) < food_cost:
		return _travel_failure("insufficient_food", route_id)

	var from_location_id: String = str(context.location_id)
	var rush: bool = metadata.get("pace", "walk") == "rush"
	if metadata.get("pace", "walk") not in ["walk", "rush"]:
		return _travel_failure("invalid_travel_pace", route_id)
	if rush:
		var denial: String = PlayerLife.Utility.rush_denial(self, route)
		if denial != "":
			return _travel_failure(denial, route_id)
		hours -= int(PlayerLife.Utility.PROFILE.rush_hours_saved)
	if PlayerLife.enabled(fixture_source_data):
		if stores.state_store.get_state(str(context.actor_id), "daily_route_id", "") != "" or not get_combat_encounter_options().is_empty():
			return _travel_failure("player_cannot_depart_now", route_id)
		var departure := preload("res://scripts/sim/transaction/transaction_result.gd").new()
		var fact_id := "fact.player_departure.%d" % elapsed_hours_since_start
		departure.add_fact({"fact_id": fact_id, "fact_type": "actor_departed", "actor_id": context.actor_id,
			"location_id": from_location_id, "from_location_id": from_location_id, "to_location_id": to_location_id, "route_id": route_id,
			"day": current_day, "hour": current_hour, "summary": "你动身前往%s，途中不能同时工作或交易。" % destination.display_name})
		if rush:
			departure.facts_added[0].merge({"pace": "rush", "travel_hours": hours, "extra_fatigue": PlayerLife.Utility.PROFILE.rush_fatigue_cost})
			departure.facts_added[0].summary += "加快脚程省1小时，额外增加2疲劳。"
			PlayerLife.set_state(departure, str(context.actor_id), "fatigue", int(pre_travel_snapshot.player.fatigue) + int(PlayerLife.Utility.PROFILE.rush_fatigue_cost))
		PlayerLife.set_state(departure, str(context.actor_id), "daily_route_id", route_id)
		PlayerLife.set_state(departure, str(context.actor_id), "daily_destination_id", to_location_id)
		PlayerLife.set_state(departure, str(context.actor_id), "daily_travel_remaining", hours)
		PlayerLife.set_state(departure, str(context.actor_id), "daily_departure_fact_id", fact_id)
		PlayerLife.set_state(departure, str(context.actor_id), "daily_activity", "traveling")
		if metadata.has("lake_partner"):
			if rush:
				return _travel_failure("invalid_companion_pace", route_id)
			var rejected := PlayerLife.Lake.depart(self, departure, route, str(metadata.lake_partner), fact_id)
			if rejected != "":
				return _travel_failure(rejected, route_id)
		departure.mark_resolved("player_departure")
		if not writer.apply_result(departure, stores):
			return _travel_failure(departure.error_reason, route_id)
		var first_hour := advance_time(1, "player_journey")
		travel_count += 1
		if fixture_source_data.get("situation_rules", {}).get("version") == 2 and first_hour.get("success", false) \
			and get_combat_encounter_options().is_empty() and int(get_snapshot().player.health) >= int(pre_travel_snapshot.player.health):
			var remaining: int = int(get_snapshot().player.get("daily_travel_remaining", 0))
			if remaining > 0:
				var continued: Dictionary = PlayerLife.Local.advance_block(self, {"action_id": "journey_block", "hours": remaining})
				continued.merge({"route_id": route_id, "from_location_id": from_location_id, "to_location_id": to_location_id,
					"hours": int(continued.get("hours", 0)) + 1, "time": get_time_summary()}, true)
				return PlayerLife.feedback(continued, ("加快脚程，出发时已额外增加2疲劳。" if rush else "") + "动身并走过第一个小时后，" + str(continued.get("player_life_feedback", {}).get("body", "")))
		var travel_summary := str(departure.facts_added[0].summary)
		if metadata.has("lake_partner"):
			travel_summary = str(departure.facts_added.back().summary)
			if first_hour.get("success", false) and context.location_id == to_location_id:
				travel_summary = "你已到达%s。照应同行人额外疲劳+1。" % destination.display_name
		elif first_hour.get("success", false) and context.location_id == to_location_id:
			travel_summary = "沿路走了1小时，已经抵达%s。" % destination.display_name
			if rush:
				travel_summary += "加快脚程省1小时，额外增加2疲劳。"
		return PlayerLife.feedback({"success": first_hour.get("success", false), "route_id": route_id,
			"hours": 1, "from_location_id": from_location_id, "to_location_id": to_location_id,
			"tick_result": first_hour, "time": get_time_summary()}, travel_summary)
	var tick_metadata := {
		"scope_type": "location",
		"scope_id": from_location_id,
		"source": "SimSession.travel",
		"label": str(route.get("label", "travel")),
		"time_key": str(route.get("time_key", "after_route_travel")),
		"include_due_checks": true,
	}
	var raw_tick_metadata: Variant = metadata.get("tick_metadata", {})
	if not raw_tick_metadata is Dictionary:
		return _travel_failure("invalid_tick_metadata", route_id)
	tick_metadata.merge(
		(raw_tick_metadata as Dictionary),
		true
	)
	tick_metadata["scope_type"] = "location"
	tick_metadata["scope_id"] = from_location_id
	var tick_result := advance_time(
		hours,
		str(route.get("trigger_key", "after_route_travel")),
		tick_metadata
	)
	if not bool(tick_result.get("success", false)):
		return _travel_failure(
			str(tick_result.get("error_reason", "world_tick_failed")),
			route_id
		)

	var snapshot: Variant = get_snapshot()
	var transaction_result: Variant = travel_resolver.resolve(
		route,
		snapshot,
		travel_count + 1
	)
	writer.apply_result(transaction_result, stores)
	if not context.set_current_location(to_location_id):
		return _travel_failure("destination_switch_failed", route_id)

	var log_entry := _build_travel_log_entry(
		route,
		transaction_result,
		travel_count
	)
	world_log.append_entry(log_entry)
	travel_count += 1
	return {
		"success": true,
		"error": "",
		"fixture_id": fixture_id,
		"route_id": route_id,
		"from_location_id": from_location_id,
		"to_location_id": to_location_id,
		"destination": destination.duplicate(true),
		"hours": hours,
		"food_cost": food_cost,
		"transaction_result": transaction_result.to_dict(),
		"tick_result": tick_result,
		"world_log_entry": log_entry.duplicate(true),
		"time": get_time_summary(),
		"travel_count": travel_count,
		"store_summary": get_store_summary(),
	}


func execute_timed_action(action_id: String, metadata: Dictionary = {}) -> Dictionary:
	if not initialized:
		return _execution_failure("session_not_initialized", action_id)
	var snapshot: Variant = get_snapshot()
	var candidates: Array = affordance_system.generate_candidates(snapshot, rules)
	candidate_generation_count += 1
	var candidate: Variant = _find_candidate_by_action_id(candidates, action_id)
	if candidate == null:
		return _candidate_not_found(action_id, "", "", candidates)
	if not bool(candidate.can_execute):
		return _candidate_blocked(candidate, candidates.size())
	var hours := maxi(int(candidate.extra.get("hours", 1)), 0)
	var result := _execute_candidate(snapshot, candidate, candidates.size(), metadata)
	if not bool(result.get("success", false)):
		return result
	result["hours"] = hours
	if hours > 0:
		result["tick_result"] = advance_time(hours, "after_player_action", {
			"label": str(candidate.label),
			"source": str(metadata.get("source", "SimSession.execute_timed_action")),
		})
		result["time_advanced"] = bool(result["tick_result"].get("success", false))
	else:
		result["time_advanced"] = true
	result["time"] = get_time_summary()
	return result


# Transaction-only entry point for injected simulations and low-level contract tests.
func execute_action(action_id: String, metadata: Dictionary = {}) -> Dictionary:
	if not initialized:
		return _execution_failure("session_not_initialized", action_id)

	var snapshot: Variant = get_snapshot()
	var candidates: Array = affordance_system.generate_candidates(snapshot, rules)
	candidate_generation_count += 1
	var candidate: Variant = _find_candidate_by_action_id(candidates, action_id)
	if candidate == null:
		return _candidate_not_found(action_id, "", "", candidates)
	if not bool(candidate.can_execute):
		return _candidate_blocked(candidate, candidates.size())
	return _execute_candidate(snapshot, candidate, candidates.size(), metadata)


func execute_selection(
		rule_id: String,
		target_id: String = "",
		metadata: Dictionary = {}
) -> Dictionary:
	if not initialized:
		return _execution_failure("session_not_initialized", "")

	var snapshot: Variant = get_snapshot()
	var candidates: Array = affordance_system.generate_candidates(snapshot, rules)
	candidate_generation_count += 1
	var candidate: Variant = _find_candidate(candidates, rule_id, target_id)
	if candidate == null:
		return _candidate_not_found("", rule_id, target_id, candidates)
	if not bool(candidate.can_execute):
		return _candidate_blocked(candidate, candidates.size())
	return _execute_candidate(snapshot, candidate, candidates.size(), metadata)


func advance_time(
		hours: int,
		trigger_key: String,
		metadata: Dictionary = {}
) -> Dictionary:
	if not initialized:
		return _tick_failure("session_not_initialized")
	if hours <= 0:
		return _tick_failure("invalid_elapsed_hours")

	var scope_type := str(metadata.get("scope_type", "location"))
	var scope_id := str(metadata.get("scope_id", context.location_id))
	var next_time := _projected_time(hours)
	var due_kinds_value: Variant = metadata.get(
		"due_kinds",
		["obligation", "exchange"]
	)
	if not (due_kinds_value is Array):
		return _tick_failure("invalid_due_kinds")
	var due_kinds: Array = (due_kinds_value as Array).duplicate(true)
	var tick_event := {
		"tick_event_id": str(metadata.get(
			"tick_event_id",
			"%s_time_%d" % [fixture_id, world_tick_count + 1]
		)),
		"tick_type": "time_event",
		"trigger_key": trigger_key,
		"scope_type": scope_type,
		"scope_id": scope_id,
		"day": int(next_time.get("day", current_day)),
		"hour": int(next_time.get("hour", current_hour)),
		"start_day": current_day,
		"start_hour": current_hour,
		"time_key": str(metadata.get("time_key", trigger_key)),
		"source": str(metadata.get("source", "SimSession.advance_time")),
		"label": str(metadata.get("label", "advance time")),
		"elapsed_hours": hours,
		"max_triggers": int(metadata.get("max_triggers", 0)),
		"include_due_checks": bool(metadata.get("include_due_checks", true)),
		"due_kinds": due_kinds,
	}
	return advance_world(tick_event, hours)


func advance_world(tick_event: Dictionary, elapsed_hours_delta: int = 0) -> Dictionary:
	if not initialized:
		return _tick_failure("session_not_initialized")

	var result: Dictionary = world_tick_adapter.apply_tick_event(
		context,
		stores,
		tick_event
	)
	for entry: Dictionary in result.get("world_log_entries", []):
		world_log.append_entry(entry)

	if bool(result.get("success", false)):
		_advance_clock(maxi(elapsed_hours_delta, 0))
		world_tick_count += 1

	result["fixture_id"] = fixture_id
	result["time"] = get_time_summary()
	result["world_tick_count"] = world_tick_count
	result["session_world_log_summary"] = get_world_log_summary()
	return result


func get_time_summary() -> Dictionary:
	var time := {
		"day": current_day,
		"hour": current_hour,
		"world_tick_count": world_tick_count,
		"elapsed_hours": elapsed_hours_since_start,
	}
	if int(fixture_source_data.get("journey_rules", {}).get("version", 0)) in [2, 3] and stores.has("state_store"):
		time["minute"] = int(stores.state_store.get_state(str(context.actor_id), "player_action_minutes", 0))
	return time


func get_world_log_entries() -> Array:
	if world_log == null:
		return []
	return world_log.list_entries()


func get_world_log_entry_count() -> int:
	return 0 if world_log == null else world_log.entries.size()


func get_world_log_summary() -> Dictionary:
	if world_log == null:
		return {}
	return world_log.summary()


func get_store_summary() -> Dictionary:
	if not initialized:
		return _empty_store_summary()
	return {
		"entities": stores["entity_store"].list_entities().size(),
		"facts": stores["fact_store"].facts.size(),
		"states": _count_states(stores["state_store"]),
		"character_features": _count_character_features(
			stores["character_feature_store"]
		),
		"relationships": _count_relationship_axes(stores["relationship_store"]),
		"memories": stores["memory_store"].memories.size(),
		"traces": stores["trace_store"].list_traces().size(),
		"rumors": stores["rumor_store"].list_rumors().size(),
		"pressures": stores["pressure_store"].list_pressures().size(),
		"resource_stocks": stores[
			"resource_stock_store"
		].list_stocks().size(),
		"obligations": stores["obligation_store"].list_obligations().size(),
		"exchanges": stores["exchange_store"].list_exchanges().size(),
		"items": stores["item_store"].items.size(),
		"equipment_loadouts": stores["equipment_store"].list_loadouts().size(),
		"chronicle_entries": (
			stores["chronicle_store"].list_entries().size()
		),
		"investigation_leads": (
			stores["investigation_store"].list_leads().size()
		),
		"deferred_consequences": (
			stores["deferred_consequence_store"]
			.list_deferred_consequences()
			.size()
		),
	}


func get_settlement_network_summary() -> Dictionary:
	return settlement_network_runtime.duplicate(true)


func get_store_snapshots() -> Dictionary:
	if not initialized:
		return {}
	return {
		"entities": stores["entity_store"].list_entities(),
		"facts": stores["fact_store"].list_facts(),
		"states": stores["state_store"].states.duplicate(true),
		"talent_assignments": stores[
			"character_feature_store"
		].list_talent_assignments(),
		"trait_instances": stores[
			"character_feature_store"
		].list_trait_instances(),
		"mark_instances": stores[
			"character_feature_store"
		].list_mark_instances(),
		"skill_progress": stores[
			"character_feature_store"
		].list_skill_progress(),
		"relationships": stores["relationship_store"].relations.duplicate(true),
		"memories": stores["memory_store"].memories.duplicate(true),
		"traces": stores["trace_store"].list_traces(),
		"rumors": stores["rumor_store"].list_rumors(),
		"pressures": stores["pressure_store"].list_pressures(),
		"resource_stocks": stores[
			"resource_stock_store"
		].list_stocks(),
		"obligations": stores["obligation_store"].list_obligations(),
		"exchanges": stores["exchange_store"].list_exchanges(),
		"items": stores["item_store"].list_items(),
		"equipment_loadouts": stores["equipment_store"].list_loadouts(),
		"chronicle_entries": stores["chronicle_store"].list_entries(),
		"investigation_leads": stores["investigation_store"].list_leads(),
		"deferred_consequences": (
			stores["deferred_consequence_store"].list_deferred_consequences()
		),
	}


func build_save_envelope_seed() -> Dictionary:
	if not initialized:
		return {}
	var store_records := get_store_snapshots()
	store_records["items"] = stores["item_store"].list_item_records()
	return {
		"schema_version": 1,
		"payload_kind": "save_envelope_seed",
		"world_id": str(context.world_id),
		"fixture_id": fixture_id,
		"location_id": str(context.location_id),
		"world_time": get_time_summary(),
		"runtime_cursors": {
			"action_count": action_count,
			"travel_count": travel_count,
			"challenge_count": challenge_count,
			"challenge_preparation_count": challenge_preparation_count,
			"combat_encounter_count": combat_encounter_count,
			"combat_encounter_seed": combat_encounter_seed,
			"combat_encounter_selections": (
				combat_encounter_selections.duplicate(true)
			),
			"return_echo_count": return_echo_count,
			"investigation_count": investigation_count,
			"investigation_defer_count": investigation_defer_count,
			"candidate_generation_count": candidate_generation_count,
			"world_tick_count": world_tick_count,
			"elapsed_hours_since_start": elapsed_hours_since_start,
		},
		"stores": store_records,
		"definition_manifest": {
			"required_definition_ids": _registered_definition_ids(),
		},
	}


func build_save_envelope(options: Dictionary = {}) -> Dictionary:
	if not initialized:
		return {}
	var generated_timestamp := _utc_timestamp()
	var save_id := str(options.get(
		"save_id",
		"save.%s.%d" % [
			fixture_id,
			int(Time.get_unix_time_from_system()),
		]
	))
	var timestamp := str(options.get("saved_at_utc", generated_timestamp))
	var source_kind := str(options.get("source_kind", "player_save"))
	var envelope := {
		"schema_version": 1,
		"payload_kind": "save_envelope",
		"save_id": save_id,
		"world_id": str(context.world_id),
		"build_id": SAVE_BUILD_ID,
		"created_at_utc": str(options.get("created_at_utc", timestamp)),
		"saved_at_utc": timestamp,
		"source_kind": source_kind,
		"bootstrap": {
			"fixture_path": fixture_source_path,
			"fixture_data": fixture_source_data.duplicate(true),
			"rule_paths": rule_source_paths.duplicate(true),
		},
		"world_time": {
			"day": current_day,
			"hour": current_hour,
			"tick": world_tick_count,
			"elapsed_hours": elapsed_hours_since_start,
		},
		"rng_states": {
			"challenge_rng_state": str(challenge_rng.state),
		},
		"session": {
			"fixture_id": fixture_id,
			"actor_entity_id": str(context.actor_id),
			"current_location_id": str(context.location_id),
			"settlement_generation": (
				settlement_generation_report.duplicate(true)
			),
			"resident_generation": resident_generation_report.duplicate(true),
			"organization_generation": (
				organization_generation_report.duplicate(true)
			),
			"runtime_cursors": _runtime_cursor_save_data(),
			"life_project_runtime": (
				options.get("life_project_runtime", {}) as Dictionary
			).duplicate(true),
		},
		"stores": _store_save_data(),
		"world_log": world_log.to_save_data(),
		"definition_manifest": {
			"content_pack_id": CONTENT_PACK_ID,
			"content_pack_version": CONTENT_PACK_VERSION,
			"required_definition_ids": _registered_definition_ids(),
		},
	}
	return save_envelope_service.finalize_envelope(envelope)


func save_to_path(path: String, options: Dictionary = {}) -> Dictionary:
	var envelope := build_save_envelope(options)
	if envelope.is_empty():
		return _save_failure("session_not_initialized", "build")
	return save_envelope_service.save_to_path(path, envelope)


func load_from_path(path: String) -> Dictionary:
	var read_report: Dictionary = save_envelope_service.load_from_path(path)
	if not bool(read_report.get("ok", false)):
		_reset_runtime()
		return read_report
	var result := load_from_save_envelope(read_report.get("envelope", {}))
	result["path"] = path
	var migrations: Array = (read_report.get("migrations", []) as Array).duplicate()
	for migration: Variant in result.get("migrations", []):
		if migration not in migrations:
			migrations.append(migration)
	result["migrations"] = migrations
	return result


func load_from_save_envelope(source: Variant) -> Dictionary:
	var envelope_report: Dictionary = (
		save_envelope_service.validate_and_migrate(source)
	)
	if not bool(envelope_report.get("ok", false)):
		_reset_runtime()
		return envelope_report
	var envelope: Dictionary = envelope_report.get("envelope", {})
	var bootstrap: Dictionary = envelope.get("bootstrap", {})
	var rule_paths: Array = (
		bootstrap.get("rule_paths", []) as Array
	).duplicate(true)
	var start_result: Dictionary
	var source_path := str(bootstrap.get("fixture_path", ""))
	var source_data: Dictionary = bootstrap.get("fixture_data", {})
	if not source_data.is_empty():
		start_result = start_from_fixture_data(source_data, rule_paths)
	elif source_path != "":
		start_result = start_from_fixture_path(source_path, rule_paths)
	else:
		_reset_runtime()
		return _save_failure("save_bootstrap_fixture_missing", "bootstrap")
	if not bool(start_result.get("success", false)):
		_reset_runtime()
		return _save_failure(
			"save_bootstrap_failed:%s" % str(start_result.get("error", "")),
			"bootstrap"
		)
	if str(envelope.get("world_id", "")) != str(context.world_id):
		_reset_runtime()
		return _save_failure("save_world_id_mismatch", "bootstrap")
	var manifest_report := _validate_definition_manifest(
		envelope.get("definition_manifest", {})
	)
	if not bool(manifest_report.get("ok", false)):
		_reset_runtime()
		return manifest_report
	var migrated_store_data: Variant = _migrate_store_save_data(
		envelope.get("stores", {}), manifest_report.get("migrations", [])
	)
	var session_data: Dictionary = envelope.get("session", {})
	if str(session_data.get("actor_entity_id", "")) != str(context.actor_id):
		_reset_runtime()
		return _save_failure("save_actor_id_mismatch", "session")
	# Position-dependent reference checks must use the saved position, not the bootstrap hub.
	if not context.set_current_location(str(session_data.get("current_location_id", ""))):
		_reset_runtime()
		return _save_failure("save_location_unknown", "session")
	var store_report := _load_store_save_data(migrated_store_data, CommunityKnowledge.hour(envelope.get("world_time", {})))
	if not bool(store_report.get("ok", false)):
		_reset_runtime()
		return store_report
	var log_report: Dictionary = world_log.load_save_data(
		envelope.get("world_log", [])
	)
	if not bool(log_report.get("ok", false)):
		_reset_runtime()
		return _save_failure(
			"save_world_log_invalid:%s" % ",".join(log_report.get("errors", [])),
			"world_log"
		)
	settlement_generation_report = (
		session_data.get(
			"settlement_generation", settlement_generation_report
		) as Dictionary
	).duplicate(true)
	resident_generation_report = (
		session_data.get(
			"resident_generation", resident_generation_report
		) as Dictionary
	).duplicate(true)
	organization_generation_report = (
		session_data.get(
			"organization_generation", organization_generation_report
		) as Dictionary
	).duplicate(true)
	_restore_runtime_cursors(session_data.get("runtime_cursors", {}))
	var time_data: Dictionary = envelope.get("world_time", {})
	current_day = maxi(int(time_data.get("day", 1)), 1)
	current_hour = posmod(int(time_data.get("hour", 8)), 24)
	world_tick_count = maxi(int(time_data.get(
		"tick", world_tick_count
	)), 0)
	elapsed_hours_since_start = maxi(int(time_data.get(
		"elapsed_hours", elapsed_hours_since_start
	)), 0)
	var rng_states: Dictionary = envelope.get("rng_states", {})
	if not rng_states.has("challenge_rng_state"):
		_reset_runtime()
		return _save_failure("save_rng_state_missing", "rng")
	challenge_rng.state = int(str(rng_states.get("challenge_rng_state", "0")))
	initialized = true
	return {
		"success": true,
		"ok": true,
		"error": "",
		"phase": "restored",
		"save_id": str(envelope.get("save_id", "")),
		"source_kind": str(envelope.get("source_kind", "")),
		"fixture_id": fixture_id,
		"time": get_time_summary(),
		"candidate_count": affordance_system.generate_candidates(
			get_snapshot(), rules
		).size(),
		"life_project_runtime": (
			session_data.get("life_project_runtime", {}) as Dictionary
		).duplicate(true),
		"migrations": (envelope_report.get("migrations", []) as Array)
			+ (manifest_report.get("migrations", []) as Array),
	}


func build_result_summary(extra: Dictionary = {}) -> Dictionary:
	if not initialized:
		var failed := {
			"fixture_id": fixture_id,
			"success": false,
			"error": "session_not_initialized",
			"steps_executed": action_count,
			"world_log": get_world_log_entries(),
			"store_summary": get_store_summary(),
		}
		failed.merge(extra, true)
		return failed

	var final_snapshot: Variant = get_snapshot()
	var final_candidates: Array = affordance_system.generate_candidates(final_snapshot, rules)
	var result := {
		"fixture_id": fixture_id,
		"success": true,
		"steps_executed": action_count,
		"journeys_completed": travel_count,
		"challenges_resolved": challenge_count,
		"challenge_preparations": challenge_preparation_count,
		"combat_encounters_resolved": combat_encounter_count,
		"combat_encounter_selections": (
			combat_encounter_selections.duplicate(true)
		),
		"settlement_generation": settlement_generation_report.duplicate(true),
		"resident_generation": resident_generation_report.duplicate(true),
		"organization_generation": organization_generation_report.duplicate(true),
		"return_echoes_resolved": return_echo_count,
		"investigations_resolved": investigation_count,
		"investigations_deferred": investigation_defer_count,
		"world_ticks_executed": world_tick_count,
		"time": get_time_summary(),
		"candidate_selection_source": "ActionAffordanceSystem",
		"candidate_context_source": "SimSnapshot",
		"resolver_context_source": "SimSnapshot",
		"candidate_generation_count": candidate_generation_count,
		"world_log": get_world_log_entries(),
		"world_log_summary": get_world_log_summary(),
		"snapshot_summary": _snapshot_summary(final_snapshot, final_candidates),
		"store_summary": get_store_summary(),
		"store_snapshots": get_store_snapshots(),
	}
	result.merge(extra, true)
	return result


func _reset_runtime() -> void:
	registry = SimRegistryModel.new()
	context = null
	rules = []
	stores = {}
	world_log = SimWorldLogModel.new()
	snapshot_builder = SimSnapshotBuilderModel.new()
	affordance_system = ActionAffordanceModel.new()
	affordance_system.configure(registry)
	resolver = TransactionResolverModel.new()
	writer = TransactionWorldWriterModel.new()
	travel_resolver = TravelResolverModel.new()
	challenge_resolver = ChallengeResolverModel.new()
	combat_encounter_resolver = CombatEncounterResolverModel.new()
	combat_encounter_resolver.configure(registry)
	combat_encounter_director = CombatEncounterDirectorModel.new()
	return_echo_resolver = ReturnEchoResolverModel.new()
	investigation_resolver = InvestigationResolverModel.new()
	world_tick_adapter = WorldTickAdapterModel.new()
	world_tick_adapter.configure_registry(registry)
	autonomous_action_rules = []
	npc_need_profiles = []
	npc_livelihood_profiles = []
	settlement_network_runtime = {}
	travel_routes = []
	challenge_definitions = []
	combat_encounter_definitions = []
	combat_encounter_seed = 1
	combat_encounter_selections = {}
	combat_encounter_selection_reports = {}
	return_echo_definitions = []
	investigation_definitions = []
	market_policies = []
	settlement_generation_report = {}
	resident_generation_report = {}
	organization_generation_report = {}
	challenge_rng = RandomNumberGenerator.new()
	market_service = MarketServiceModel.new()
	fixture_source_path = ""
	fixture_source_data = {}
	rule_source_paths = []
	fixture_id = ""
	initialized = false
	action_count = 0
	travel_count = 0
	challenge_count = 0
	challenge_preparation_count = 0
	combat_encounter_count = 0
	return_echo_count = 0
	investigation_count = 0
	investigation_defer_count = 0
	candidate_generation_count = 0
	world_tick_count = 0
	current_day = 1
	current_hour = 8
	elapsed_hours_since_start = 0


func _apply_settlement_generation(fixture: Dictionary) -> Dictionary:
	var network_config: Dictionary = fixture.get(
		"settlement_network_generation", {}
	)
	if not network_config.is_empty():
		var network_definition_path := str(network_config.get(
			"definition_path", ""
		))
		if network_definition_path == "":
			return {"ok": false, "error": "generation_definition_path_missing"}
		var network_definition: Dictionary = registry.load_json(
			network_definition_path
		)
		if network_definition.is_empty():
			return {"ok": false, "error": "generation_definition_not_loaded"}
		fixture_source_path = ""
		fixture_source_data = fixture.duplicate(true)
		return SettlementNetworkGeneratorModel.new().generate_fixture(
			fixture, network_config, network_definition
		)
	var config: Dictionary = fixture.get("settlement_generation", {})
	if config.is_empty():
		return {"ok": true, "fixture": fixture.duplicate(true), "report": {}}
	var definition_path := str(config.get("definition_path", ""))
	if definition_path == "":
		return {"ok": false, "error": "generation_definition_path_missing"}
	var definition: Dictionary = registry.load_json(definition_path)
	if definition.is_empty():
		return {"ok": false, "error": "generation_definition_not_loaded"}
	fixture_source_path = ""
	fixture_source_data = fixture.duplicate(true)
	return SettlementGeneratorModel.new().generate_fixture(
		fixture, config, definition
	)


func _apply_resident_generation(fixture: Dictionary) -> Dictionary:
	var configs: Array = fixture.get("resident_generations", [])
	if not configs.is_empty():
		if fixture.has("resident_network_generation_result"):
			return {
				"ok": true,
				"fixture": fixture.duplicate(true),
				"report": (
					fixture.get("resident_network_generation_result", {}) as Dictionary
				).duplicate(true),
			}
		var generated_fixture := fixture.duplicate(true)
		var reports: Array = []
		var resident_ids: Array = []
		var household_ids: Array = []
		for config_value: Variant in configs:
			if not config_value is Dictionary:
				return {"ok": false, "error": "resident_generation_config_invalid"}
			var site_config := (config_value as Dictionary).duplicate(true)
			var site_definition_path := str(site_config.get(
				"definition_path", ""
			))
			if site_definition_path == "":
				return {"ok": false, "error": "generation_definition_path_missing"}
			var site_definition: Dictionary = registry.load_json(
				site_definition_path
			)
			if site_definition.is_empty():
				return {"ok": false, "error": "generation_definition_not_loaded"}
			generated_fixture.erase("resident_generation_result")
			var site_result: Dictionary = ResidentGeneratorModel.new().generate_fixture(
				generated_fixture, site_config, site_definition
			)
			if not bool(site_result.get("ok", false)):
				return site_result
			generated_fixture = (
				site_result.get("fixture", generated_fixture) as Dictionary
			).duplicate(true)
			var site_report: Dictionary = (
				site_result.get("report", {}) as Dictionary
			).duplicate(true)
			reports.append(site_report)
			resident_ids.append_array(site_report.get("resident_ids", []))
			household_ids.append_array(site_report.get("household_ids", []))
		generated_fixture.erase("resident_generation_result")
		var network_report := {
			"ok": true,
			"site_count": reports.size(),
			"resident_count": resident_ids.size(),
			"household_count": household_ids.size(),
			"resident_ids": resident_ids,
			"household_ids": household_ids,
			"site_reports": reports,
		}
		generated_fixture["resident_network_generation_result"] = (
			network_report.duplicate(true)
		)
		return {
			"ok": true,
			"fixture": generated_fixture,
			"report": network_report,
		}
	var config: Dictionary = fixture.get("resident_generation", {})
	if config.is_empty():
		return {"ok": true, "fixture": fixture, "report": {}}
	var definition_path := str(config.get("definition_path", ""))
	if definition_path == "":
		return {"ok": false, "error": "generation_definition_path_missing"}
	var definition: Dictionary = registry.load_json(definition_path)
	if definition.is_empty():
		return {"ok": false, "error": "generation_definition_not_loaded"}
	var resolved_config := config.duplicate(true)
	resolved_config["seed"] = int(config.get(
		"seed", fixture.get("challenge_seed", 1)
	))
	return ResidentGeneratorModel.new().generate_fixture(
		fixture, resolved_config, definition
	)


func _apply_organization_generation(fixture: Dictionary) -> Dictionary:
	var config: Dictionary = fixture.get("organization_generation", {})
	if config.is_empty():
		return {"ok": true, "fixture": fixture, "report": {}}
	var definition_path := str(config.get("definition_path", ""))
	if definition_path == "":
		return {
			"ok": false,
			"error": "organization_generation_definition_path_missing",
		}
	var definition: Dictionary = registry.load_json(definition_path)
	if definition.is_empty():
		return {
			"ok": false,
			"error": "organization_generation_definition_not_loaded",
		}
	var resolved_config := config.duplicate(true)
	resolved_config["seed"] = int(config.get(
		"seed", fixture.get("challenge_seed", 1)
	))
	return OrganizationGeneratorModel.new().generate_fixture(
		fixture, resolved_config, definition
	)


func _registered_definition_ids() -> Array:
	var ids: Array = []
	for kind: String in [
		"state",
		"object",
		"talent",
		"trait",
		"mark",
		"skill",
		"item",
		"equipment_slot",
	]:
		for definition_id: String in registry.list_definitions(kind).keys():
			ids.append("%s:%s" % [kind, definition_id])
	ids.sort()
	return ids


func _find_market_policy(market_policy_id: String) -> Dictionary:
	for policy: Dictionary in market_policies:
		if str(policy.get("market_policy_id", "")) == market_policy_id:
			return policy.duplicate(true)
	return {}


func get_save_store_data() -> Dictionary:
	return _store_save_data()


func validate_persistent_references() -> Dictionary:
	return _validate_save_references()


func _store_save_data() -> Dictionary:
	var features: Dictionary = stores[
		"character_feature_store"
	].to_save_data()
	return {
		"entities": stores["entity_store"].to_save_data(),
		"states": stores["state_store"].to_save_data(),
		"facts": stores["fact_store"].to_save_data(),
		"memories": stores["memory_store"].to_save_data(),
		"relationships": stores["relationship_store"].to_save_data(),
		"traces": stores["trace_store"].to_save_data(),
		"rumors": stores["rumor_store"].to_save_data(),
		"pressures": stores["pressure_store"].to_save_data(),
		"resource_stocks": stores[
			"resource_stock_store"
		].to_save_data(),
		"obligations": stores["obligation_store"].to_save_data(),
		"exchanges": stores["exchange_store"].to_save_data(),
		"deferred_consequences": stores[
			"deferred_consequence_store"
		].to_save_data(),
		"character_features": features,
		"items": stores["item_store"].to_save_data(),
		"equipment_loadouts": stores["equipment_store"].to_save_data(),
		"chronicle_entries": stores["chronicle_store"].to_save_data(),
		"investigation_leads": stores["investigation_store"].to_save_data(),
	}


func _load_store_save_data(data: Variant, restored_hour: int = -1) -> Dictionary:
	if not data is Dictionary:
		return _save_failure("save_stores_not_dictionary", "stores")
	var source := data as Dictionary
	var loaders := [
		["entity_store", "entities"],
		["state_store", "states"],
		["fact_store", "facts"],
		["relationship_store", "relationships"],
		["memory_store", "memories"],
		["trace_store", "traces"],
		["rumor_store", "rumors"],
		["pressure_store", "pressures"],
		["resource_stock_store", "resource_stocks"],
		["obligation_store", "obligations"],
		["exchange_store", "exchanges"],
		["deferred_consequence_store", "deferred_consequences"],
		["character_feature_store", "character_features"],
		["item_store", "items"],
		["equipment_store", "equipment_loadouts"],
		["chronicle_store", "chronicle_entries"],
		["investigation_store", "investigation_leads"],
	]
	for row: Array in loaders:
		var store_key := str(row[0])
		var data_key := str(row[1])
		if not source.has(data_key):
			if data_key == "resource_stocks":
				continue
			return _save_failure(
				"save_store_missing:%s" % data_key,
				"stores"
			)
		var report: Dictionary = stores[store_key].load_save_data(
			source.get(data_key)
		)
		if not bool(report.get("ok", false)):
			return _save_failure(
				"save_store_invalid:%s:%s" % [
					data_key,
					",".join(report.get("errors", [])),
				],
				"stores"
			)
	return _validate_save_references(restored_hour)


func _validate_definition_manifest(value: Variant) -> Dictionary:
	if not value is Dictionary:
		return _save_failure("save_definition_manifest_invalid", "definitions")
	var required: Variant = (value as Dictionary).get(
		"required_definition_ids", []
	)
	if not required is Array:
		return _save_failure("save_definition_ids_not_array", "definitions")
	var expected := _registered_definition_ids()
	var actual := (required as Array).duplicate(true)
	actual.sort()
	var pack_id := str(value.get("content_pack_id", ""))
	var pack_version := int(value.get("content_pack_version", 0))
	if pack_id != CONTENT_PACK_ID:
		return _save_failure("save_definition_manifest_mismatch", "definitions")
	if actual == expected:
		if pack_version == CONTENT_PACK_VERSION:
			return {"ok": true, "error": "", "phase": "definitions"}
		return _save_failure("save_definition_manifest_mismatch", "definitions")
	# Upgrade exact historical manifests, not arbitrary subsets of current definitions.
	var previous := expected.duplicate()
	for key: String in WorldDangerSetup.STATE_KEYS:
		previous.erase("state:state.entity." + key)
	previous.erase("object:object.creature")
	if pack_version == 6 and actual == previous:
		return {"ok": true, "error": "", "phase": "definitions", "migrations": [WORLD_DANGER_DEFINITIONS_MIGRATION]}
	for key: String in ActivityChoice.STATE_KEYS:
		previous.erase("state:state.character." + key)
	if pack_version == 5 and actual == previous:
		return {"ok": true, "error": "", "phase": "definitions", "migrations": [WORK_INTENT_DEFINITIONS_MIGRATION]}
	for key: String in Subsistence.STATE_KEYS:
		previous.erase("state:state.character." + key)
	if pack_version == 4 and actual == previous:
		return {"ok": true, "error": "", "phase": "definitions", "migrations": [SUBSISTENCE_DEFINITIONS_MIGRATION, WORK_INTENT_DEFINITIONS_MIGRATION]}
	for key: String in DailyLife.STATE_KEYS:
		previous.erase("state:state.character." + key)
	if pack_version in [2, 3] and actual == previous:
		var migrations := [RESIDENT_ACTIVITY_DEFINITIONS_MIGRATION, SUBSISTENCE_DEFINITIONS_MIGRATION, WORK_INTENT_DEFINITIONS_MIGRATION]
		if pack_version == 2:
			migrations.push_front(FIBER_ROPE_DURABILITY_MIGRATION)
		return {"ok": true, "error": "", "phase": "definitions", "migrations": migrations}
	previous.erase("item:item.fiber_rope")
	if pack_version == 1 and actual == previous:
		return {
			"ok": true,
			"error": "",
			"phase": "definitions",
			"migrations": [
				"base_v1_to_v2_fiber_rope",
				FIBER_ROPE_DURABILITY_MIGRATION,
				RESIDENT_ACTIVITY_DEFINITIONS_MIGRATION,
				SUBSISTENCE_DEFINITIONS_MIGRATION,
				WORK_INTENT_DEFINITIONS_MIGRATION,
			],
		}
	return _save_failure("save_definition_manifest_mismatch", "definitions")


func _migrate_store_save_data(value: Variant, migrations: Variant) -> Variant:
	if not value is Dictionary or not migrations is Array:
		return value
	var migrated: Dictionary = (value as Dictionary).duplicate(true)
	if FIBER_ROPE_DURABILITY_MIGRATION not in (migrations as Array):
		return migrated
	var item_rows: Variant = migrated.get("items", [])
	if not item_rows is Array:
		return migrated
	var definition: Dictionary = stores["item_store"].get_item_definition(
		"item.fiber_rope"
	)
	var maximum := int((definition.get("durability", {}) as Dictionary).get(
		"maximum", 0
	))
	if maximum < 1:
		return migrated
	var migrated_items: Array = (item_rows as Array).duplicate(true)
	for index: int in range(migrated_items.size()):
		var row_value: Variant = migrated_items[index]
		if not row_value is Dictionary:
			continue
		var item: Dictionary = (row_value as Dictionary).duplicate(true)
		if str(item.get("item_def_id", "")) != "item.fiber_rope":
			continue
		var condition_value: Variant = item.get("condition", {})
		if not condition_value is Dictionary:
			continue
		var condition: Dictionary = (condition_value as Dictionary).duplicate(true)
		if condition.has("maximum_durability") or condition.has("durability"):
			continue
		condition["maximum_durability"] = maximum
		condition["durability"] = maximum
		condition["quality"] = str(condition.get("quality", "serviceable"))
		item["condition"] = condition
		migrated_items[index] = item
	migrated["items"] = migrated_items
	return migrated


func _validate_save_references(restored_hour: int = -1) -> Dictionary:
	var continuity_error := preload("res://scripts/sim/situation/situation_continuity.gd").validate(self, restored_hour)
	if continuity_error != "":
		return _save_failure(continuity_error, "references")
	var interest_error := preload("res://scripts/sim/situation/interest_projection.gd").validate(self, restored_hour)
	if interest_error != "":
		return _save_failure(interest_error, "references")
	var journey_error := JourneySetup.validate_save(fixture_source_data, stores)
	if journey_error != "":
		return {"success": false, "error": journey_error}
	var body_error := Body.validate_save(fixture_source_data, stores)
	if body_error != "":
		return _save_failure(body_error, "references")
	var integration_error := Integration.validate_save(fixture_source_data, stores)
	if integration_error != "":
		return _save_failure(integration_error, "references")
	var community_error := Community.validate_references(fixture_source_data, stores, context.locations)
	if community_error != "":
		return _save_failure(community_error, "references")
	var player_error := PlayerLife.validate_save(fixture_source_data, stores, context.locations, str(context.actor_id), str(context.location_id))
	if player_error != "":
		return _save_failure(player_error, "references")
	var danger_error := WorldDangerSetup.validate_references(fixture_source_data, stores, context.locations, str(context.actor_id), str(context.location_id))
	if danger_error != "":
		return _save_failure(danger_error, "references")
	var custody_error := FoodHauling.validate_custody(stores)
	if custody_error != "":
		return _save_failure(custody_error, "references")
	var budget_error := FoodBudget.validate_references(stores, context.locations)
	if budget_error != "":
		return _save_failure(budget_error, "references")
	var economic_error := _validate_economic_references()
	if economic_error != "":
		return _save_failure(economic_error, "references")
	var entity_store: Variant = stores["entity_store"]
	for pantry_id: String in fixture_source_data.get("household_food_storage_generated", {}).get("pantry_ids", []):
		if "household_food_store" not in entity_store.get_entity(pantry_id).get("tags", []):
			return _save_failure("missing_household_food_pantry", "references")
	for order: Dictionary in stores.exchange_store.list_exchanges():
		var haul_error := FoodHauling.validate_order(order, stores, context.locations)
		if haul_error != "":
			return _save_failure(haul_error, "references")
	for depot_id: String in fixture_source_data.get("worksite_food_storage_generated", {}).get("depot_ids", []):
		if not entity_store.has_entity(depot_id) or "worksite_food_store" not in entity_store.get_entity(depot_id).get("tags", []):
			return _save_failure("missing_worksite_food_depot", "references")
	for entity: Dictionary in entity_store.entities.values():
		var depot_error := FoodStorage.validate_depot(entity, stores, context.locations)
		if depot_error != "":
			return _save_failure(depot_error, "references")
	var fact_store: Variant = stores["fact_store"]
	var item_store: Variant = stores["item_store"]
	var industry_error := IndustryCatalog.validate_references(stores, context.locations, registry)
	if industry_error != "":
		return _save_failure("save_industry_" + industry_error, "references")
	for entity_id: String in stores["state_store"].states.keys():
		var entity_states: Dictionary = stores["state_store"].states[entity_id]
		for state_key: String in ["household_id", "settlement_id"]:
			if not entity_states.has(state_key):
				continue
			var target_entity_id := str(entity_states.get(state_key, ""))
			if target_entity_id == "" or not entity_store.has_entity(
				target_entity_id
			):
				return _save_failure(
					"save_state_entity_reference_unknown:%s:%s" % [
						entity_id, state_key,
					],
					"references"
				)
		for state_key: String in ["home_location_id", "workplace_id"]:
			if not entity_states.has(state_key):
				continue
			var target_location_id := str(entity_states.get(state_key, ""))
			if target_location_id == "" or not context.locations.has(
				target_location_id
			):
				return _save_failure(
					"save_state_location_reference_unknown:%s:%s" % [
						entity_id, state_key,
					],
					"references"
				)
		for state_key: String in ["daily_goal_id", "daily_workplace_id", "daily_destination_id", "subsistence_workplace_id"]:
			var target := str(entity_states.get(state_key, ""))
			if target != "" and not context.locations.has(target):
				return _save_failure("save_daily_location_unknown:%s:%s" % [entity_id, state_key], "references")
		for state_key: String in ["daily_departure_fact_id", "daily_presence_fact_id"]:
			var source := str(entity_states.get(state_key, ""))
			if source != "" and fact_store.get_fact(source).get("actor_id", "") != entity_id:
				return _save_failure("save_daily_fact_unknown:%s:%s" % [entity_id, state_key], "references")
		var pending_route := str(entity_states.get("daily_route_id", ""))
		if pending_route != "":
			var departure: Dictionary = fact_store.get_fact(str(entity_states.get("daily_departure_fact_id", "")))
			if int(entity_states.get("daily_travel_remaining", 0)) <= 0 \
					or str(departure.get("route_id", "")) != pending_route \
					or str(departure.get("to_location_id", "")) != str(entity_states.get("daily_destination_id", "")):
				return _save_failure("save_daily_journey_invalid:%s" % entity_id, "references")
	for source_id: String in stores["relationship_store"].relations.keys():
		if not entity_store.has_entity(source_id):
			return _save_failure(
				"save_relationship_source_unknown:%s" % source_id,
				"references"
			)
		for target_id: String in (
			stores["relationship_store"].relations[source_id] as Dictionary
		).keys():
			if not entity_store.has_entity(target_id):
				return _save_failure(
					"save_relationship_target_unknown:%s" % target_id,
					"references"
				)
	for memory: Dictionary in stores["memory_store"].to_save_data():
		var community_memory_error := CommunityKnowledge.validate_memory(memory, stores, context.locations, fixture_source_data.get("community_rules", {}), restored_hour if restored_hour >= 0 else CommunityKnowledge.hour(get_time_summary()))
		if community_memory_error != "":
			return _save_failure(community_memory_error, "references")
		var family_memory_error := FamilyFood.validate_memory(memory, stores, context.locations)
		if family_memory_error != "":
			return _save_failure(family_memory_error, "references")
		if not entity_store.has_entity(str(memory.get("owner_id", ""))):
			return _save_failure("save_memory_owner_unknown", "references")
		for fact_id: Variant in memory.get("source_fact_ids", []):
			if fact_store.get_fact(str(fact_id)).is_empty():
				return _save_failure(
					"save_memory_fact_unknown:%s" % fact_id,
					"references"
				)
	for entry: Dictionary in stores["chronicle_store"].to_save_data():
		for fact_id: Variant in entry.get("source_fact_ids", []):
			if fact_store.get_fact(str(fact_id)).is_empty():
				return _save_failure(
					"save_chronicle_fact_unknown:%s" % fact_id,
					"references"
				)
	var item_records: Array = item_store.to_save_data()
	for item: Dictionary in item_records:
		var holder: Dictionary = item.get("holder", {})
		if (
			str(holder.get("kind", "")) == "container"
			and item_store.get_item(str(holder.get("id", ""))).is_empty()
		):
			return _save_failure("save_item_container_unknown", "references")
		for history: Dictionary in item.get("history", []):
			var fact_id := str(history.get("fact_id", ""))
			if fact_id != "" and fact_store.get_fact(fact_id).is_empty():
				return _save_failure(
					"save_item_history_fact_unknown:%s" % fact_id,
					"references"
				)
	var resource_store: Variant = stores["resource_stock_store"]
	var resource_integrity: Dictionary = resource_store.validate_integrity()
	if not bool(resource_integrity.get("ok", false)):
		return _save_failure(
			"save_resource_stocks_invalid:%s" % ",".join(
				resource_integrity.get("errors", [])
			),
			"references"
		)
	for stock: Dictionary in resource_store.list_stocks():
		var settlement_id := str(stock.get("settlement_id", ""))
		if not entity_store.has_entity(settlement_id):
			return _save_failure(
				"save_resource_settlement_unknown:%s" % settlement_id,
				"references"
			)
		var location_id := str(stock.get("location_id", ""))
		if location_id != "" and not context.locations.has(location_id):
			return _save_failure(
				"save_resource_location_unknown:%s" % location_id,
				"references"
			)
		for feature_id: Variant in stock.get("facility_entity_ids", []):
			if not entity_store.has_entity(str(feature_id)):
				return _save_failure(
					"save_resource_facility_unknown:%s" % feature_id,
					"references"
				)
		for fact_id: Variant in stock.get("source_fact_ids", []):
			if fact_store.get_fact(str(fact_id)).is_empty():
				return _save_failure(
					"save_resource_fact_unknown:%s" % fact_id,
					"references"
				)
	var equipment_report: Dictionary = stores[
		"equipment_store"
	].validate_integrity()
	if not bool(equipment_report.get("ok", false)):
		return _save_failure(
			"save_equipment_invalid:%s" % ",".join(
				equipment_report.get("errors", [])
			),
			"references"
		)
	return {"ok": true, "error": "", "phase": "references"}


func _validate_economic_references() -> String:
	var error := ResourceAccess.validate_references(stores)
	if error != "":
		return "economic_resource_" + error
	if not stores["item_store"].conserve_currency:
		return ""
	var expected := int(fixture_source_data.get("economic_generation_result", {}).get("initial_currency_total", -1))
	if expected < 0 or TransactionWorldWriterModel._currency_total(stores["item_store"]) != expected:
		return "economic_currency_total_mismatch"
	for site: Dictionary in settlement_network_runtime.get("sites", []):
		if int(stores["state_store"].get_state(str(site["settlement_id"]), "economic_contract_version", 0)) != 1:
			return "economic_settlement_contract_missing"
	return ""


func _runtime_cursor_save_data() -> Dictionary:
	return {
		"action_count": action_count,
		"travel_count": travel_count,
		"challenge_count": challenge_count,
		"challenge_preparation_count": challenge_preparation_count,
		"combat_encounter_count": combat_encounter_count,
		"combat_encounter_seed": combat_encounter_seed,
		"combat_encounter_selections": (
			combat_encounter_selections.duplicate(true)
		),
		"return_echo_count": return_echo_count,
		"investigation_count": investigation_count,
		"investigation_defer_count": investigation_defer_count,
		"candidate_generation_count": candidate_generation_count,
		"world_tick_count": world_tick_count,
		"elapsed_hours_since_start": elapsed_hours_since_start,
	}


func _restore_runtime_cursors(value: Variant) -> void:
	var cursors: Dictionary = value if value is Dictionary else {}
	action_count = maxi(int(cursors.get("action_count", 0)), 0)
	travel_count = maxi(int(cursors.get("travel_count", 0)), 0)
	challenge_count = maxi(int(cursors.get("challenge_count", 0)), 0)
	challenge_preparation_count = maxi(int(cursors.get(
		"challenge_preparation_count", 0
	)), 0)
	combat_encounter_count = maxi(int(cursors.get(
		"combat_encounter_count", 0
	)), 0)
	combat_encounter_seed = int(cursors.get(
		"combat_encounter_seed", combat_encounter_seed
	))
	var saved_encounter_selections: Variant = cursors.get(
		"combat_encounter_selections", {}
	)
	combat_encounter_selections = (
		(saved_encounter_selections as Dictionary).duplicate(true)
		if saved_encounter_selections is Dictionary
		else {}
	)
	combat_encounter_selection_reports = {}
	return_echo_count = maxi(int(cursors.get("return_echo_count", 0)), 0)
	investigation_count = maxi(int(cursors.get("investigation_count", 0)), 0)
	investigation_defer_count = maxi(int(cursors.get(
		"investigation_defer_count", 0
	)), 0)
	candidate_generation_count = maxi(int(cursors.get(
		"candidate_generation_count", 0
	)), 0)
	world_tick_count = maxi(int(cursors.get("world_tick_count", 0)), 0)
	elapsed_hours_since_start = maxi(int(cursors.get(
		"elapsed_hours_since_start", 0
	)), 0)


func _save_failure(error: String, phase: String) -> Dictionary:
	return {"success": false, "ok": false, "error": error, "phase": phase}


func _utc_timestamp() -> String:
	var value := Time.get_datetime_string_from_system(true, false)
	return value if value.ends_with("Z") else value + "Z"


func _create_stores(fixture: Dictionary) -> Dictionary:
	var entity_store = EntityStoreModel.new()
	entity_store.configure_definitions(
		registry.list_definitions("object"),
		false
	)
	entity_store.load_from_context(context)
	var state_store = StateStoreModel.new()
	state_store.configure_definitions(
		registry.list_definitions("state"),
		entity_store,
		false
	)
	state_store.load_from_context(context)
	var relationship_store = RelationshipStoreModel.new()
	relationship_store.load_axis_defs(RELATIONSHIP_AXIS_DEFS_PATH)
	var fact_store = FactStoreModel.new()
	for fact: Dictionary in fixture.get("known_facts", []):
		fact_store.add_fact(fact)
	var item_store = ItemStoreModel.new()
	item_store.conserve_currency = int(fixture.get("economic_contract", {}).get("version", 0)) == 1
	item_store.configure(
		registry.list_definitions("item"),
		entity_store,
		context.locations,
		fact_store
	)
	item_store.load_initial_items(
		(fixture.get("initial_items", []) as Array).duplicate(true)
	)
	var equipment_store = EquipmentLoadoutStoreModel.new()
	equipment_store.configure(
		registry.list_definitions("equipment_slot"),
		entity_store,
		item_store,
		fact_store
	)
	equipment_store.load_initial_loadouts(
		fixture.get("initial_equipment_loadouts", [])
	)
	equipment_store.ensure_loadout(str(context.actor_id))
	var character_feature_store = CharacterFeatureStoreModel.new()
	character_feature_store.configure({
		"talent": registry.list_definitions("talent"),
		"trait": registry.list_definitions("trait"),
		"mark": registry.list_definitions("mark"),
		"skill": registry.list_definitions("skill"),
	}, entity_store, fact_store)
	character_feature_store.load_initial_data(fixture, context)
	var memory_store = MemoryStoreModel.new()
	var trace_store = TraceStoreModel.new()
	var rumor_store = RumorStoreModel.new()
	var pressure_store = PressureStoreModel.new()
	var resource_stock_store = ResourceStockStoreModel.new()
	resource_stock_store.access_version = int(fixture.get("economic_contract", {}).get("version", 0))
	var obligation_store = ObligationStoreModel.new()
	var exchange_store = ExchangeStoreModel.new()
	var chronicle_store = ChronicleStoreModel.new()
	var investigation_store = InvestigationLeadStoreModel.new()
	var deferred_store = DeferredConsequenceStoreModel.new()
	stores = {
		"entity_store": entity_store,
		"fact_store": fact_store,
		"state_store": state_store,
		"character_feature_store": character_feature_store,
		"relationship_store": relationship_store,
		"memory_store": memory_store,
		"trace_store": trace_store,
		"rumor_store": rumor_store,
		"pressure_store": pressure_store,
		"resource_stock_store": resource_stock_store,
		"obligation_store": obligation_store,
		"exchange_store": exchange_store,
		"item_store": item_store,
		"equipment_store": equipment_store,
		"chronicle_store": chronicle_store,
		"investigation_store": investigation_store,
		"deferred_consequence_store": deferred_store,
	}
	var reports := {
		"relationships": relationship_store.load_save_data(
			fixture.get("initial_relationships", {})
		),
		"memories": memory_store.load_save_data(
			fixture.get("initial_memories", [])
		),
		"traces": trace_store.load_save_data(fixture.get("initial_traces", [])),
		"rumors": rumor_store.load_save_data(fixture.get("initial_rumors", [])),
		"pressures": pressure_store.load_save_data(
			fixture.get("initial_pressures", [])
		),
		"resource_stocks": resource_stock_store.load_initial_stocks(
			fixture.get("initial_resource_stocks", [])
		),
		"obligations": obligation_store.load_save_data(
			fixture.get("initial_obligations", [])
		),
		"exchanges": exchange_store.load_save_data(
			fixture.get("initial_exchanges", [])
		),
		"deferred_consequences": deferred_store.load_save_data(
			fixture.get("initial_deferred_consequences", [])
		),
		"chronicle_entries": chronicle_store.load_save_data(
			fixture.get("initial_chronicle_entries", [])
		),
		"investigation_leads": investigation_store.load_save_data(
			fixture.get("initial_investigation_leads", [])
		),
	}
	var errors: Array[String] = []
	for key: String in reports.keys():
		var report: Dictionary = reports[key]
		if not bool(report.get("ok", false)):
			errors.append("%s:%s" % [
				key,
				",".join(report.get("errors", [])),
			])
	return {"ok": errors.is_empty(), "errors": errors, "reports": reports}


func _execute_candidate(
		snapshot: Variant,
		candidate: Variant,
		candidate_count: int,
		metadata: Dictionary
) -> Dictionary:
	var transaction_result: Variant = resolver.resolve_action(candidate, snapshot)
	writer.apply_result(transaction_result, stores)

	var step_index := int(metadata.get("step_index", action_count))
	var step_id := str(metadata.get("step_id", "live_action_%d" % action_count))
	var log_entry := _build_world_log_entry(
		step_index,
		step_id,
		candidate,
		transaction_result,
		candidate_count
	)
	world_log.append_entry(log_entry)
	action_count += 1

	var contract_status := str(transaction_result.contract_status)
	return {
		"success": contract_status != "invalid_contract",
		"error": str(transaction_result.error_reason),
		"fixture_id": fixture_id,
		"step_index": step_index,
		"step_id": step_id,
		"action_id": str(candidate.action_id),
		"rule_id": str(candidate.rule_id),
		"target_id": str(candidate.target_id),
		"contract_status": contract_status,
		"candidate": candidate.to_dict(),
		"transaction_result": transaction_result.to_dict(),
		"world_log_entry": log_entry.duplicate(true),
		"store_summary": get_store_summary(),
	}


func _configure_world_time(fixture: Dictionary) -> void:
	var time_data: Dictionary = fixture.get("world_time", {})
	current_day = maxi(int(time_data.get("day", 1)), 1)
	current_hour = posmod(int(time_data.get("hour", 8)), 24)


func _projected_time(hours: int) -> Dictionary:
	var absolute_hour := current_hour + maxi(hours, 0)
	return {
		"day": current_day + int(absolute_hour / 24),
		"hour": posmod(absolute_hour, 24),
	}


func _advance_clock(hours: int) -> void:
	var projected := _projected_time(hours)
	current_day = int(projected.get("day", current_day))
	current_hour = int(projected.get("hour", current_hour))
	elapsed_hours_since_start += maxi(hours, 0)


func _find_candidate_by_action_id(candidates: Array, action_id: String) -> Variant:
	for candidate: Variant in candidates:
		if str(candidate.action_id) == action_id:
			return candidate
	return null


func _find_travel_route(
	route_id: String, from_location_id: String, snapshot: Variant
) -> Dictionary:
	for route: Dictionary in _current_travel_routes(snapshot):
		if str(route.get("route_id", "")) != route_id:
			continue
		if str(route.get("from_location_id", "")) != from_location_id:
			continue
		return route.duplicate(true)
	return {}


func _current_travel_routes(snapshot: Variant) -> Array:
	var rows := travel_routes.duplicate(true)
	rows.append_array(IndustryCatalog.routes(snapshot))
	return rows


func _find_challenge_option(option_id: String) -> Dictionary:
	for option: Dictionary in get_challenge_options():
		if str(option.get("option_id", "")) == option_id:
			return option.duplicate(true)
	return {}


func _find_combat_encounter_option(option_id: String) -> Dictionary:
	for option: Dictionary in get_combat_encounter_options():
		if str(option.get("option_id", "")) == option_id:
			return option.duplicate(true)
	return {}


func _active_combat_encounter_definitions(snapshot: Variant) -> Array:
	var selection: Dictionary = combat_encounter_director.select_for_location(
		combat_encounter_definitions,
		snapshot,
		combat_encounter_seed,
		combat_encounter_selections
	)
	var selection_value: Variant = selection.get("selections", {})
	combat_encounter_selections = (
		(selection_value as Dictionary).duplicate(true)
		if selection_value is Dictionary
		else {}
	)
	var reports_value: Variant = selection.get("reports", {})
	combat_encounter_selection_reports = (
		(reports_value as Dictionary).duplicate(true)
		if reports_value is Dictionary
		else {}
	)
	return (selection.get("encounters", []) as Array).duplicate(true)


func _combat_selection_context(encounter: Dictionary) -> Dictionary:
	var group_id := str(encounter.get("selection_group_id", ""))
	if group_id == "":
		return {}
	var report: Dictionary = combat_encounter_selection_reports.get(
		group_id, {}
	)
	return {
		"group_id": group_id,
		"seed": combat_encounter_seed,
		"candidate_count": int(report.get("candidate_count", 0)),
		"eligible_candidate_count": int(report.get(
			"eligible_candidate_count", -1
		)),
		"selected_encounter_id": str(report.get(
			"selected_encounter_id", ""
		)),
		"locked": bool(report.get("locked", false)),
	}


func _find_combat_encounter_definition(encounter_id: String) -> Dictionary:
	for encounter: Dictionary in combat_encounter_definitions:
		if str(encounter.get("encounter_id", "")) == encounter_id:
			return encounter.duplicate(true)
	return {}


func _combat_encounter_requirements_met(
		encounter: Dictionary, snapshot: Variant
) -> bool:
	var facts: Array = snapshot.get_facts()
	for fact_type: Variant in encounter.get("required_fact_types", []):
		if not _facts_include_type(facts, str(fact_type)):
			return false
	for requirement_value: Variant in encounter.get("required_facts", []):
		if not requirement_value is Dictionary:
			continue
		var requirement := requirement_value as Dictionary
		if not _facts_include_type_for_target(
			facts,
			str(requirement.get("fact_type", "")),
			str(requirement.get("target_id", ""))
		):
			return false
	return true


func _combat_encounter_resolved(
		encounter: Dictionary, snapshot: Variant
) -> bool:
	var encounter_id := str(encounter.get("encounter_id", ""))
	for fact: Dictionary in snapshot.get_facts():
		if (
			str(fact.get("fact_type", ""))
				== "actor_resolved_combat_encounter"
			and str(fact.get("encounter_id", "")) == encounter_id
		):
			return true
	return false


func _combat_encounter_group_resolved(
		encounter: Dictionary, snapshot: Variant
) -> bool:
	var group_id := str(encounter.get("selection_group_id", ""))
	if group_id == "":
		return false
	for fact: Dictionary in snapshot.get_facts():
		if str(fact.get("fact_type", "")) != "actor_resolved_combat_encounter":
			continue
		var resolved := _find_combat_encounter_definition(str(
			fact.get("encounter_id", "")
		))
		if str(resolved.get("selection_group_id", "")) == group_id:
			return true
	return false


func _find_challenge_definition(challenge_id: String) -> Dictionary:
	for challenge: Dictionary in challenge_definitions:
		if str(challenge.get("challenge_id", "")) == challenge_id:
			return challenge.duplicate(true)
	return {}


func _challenge_requirements_met(
		challenge: Dictionary,
		snapshot: Variant
) -> bool:
	var facts: Array = snapshot.get_facts()
	for fact_type_value: Variant in challenge.get(
		"required_fact_types",
		[]
	):
		if not _facts_include_type(facts, str(fact_type_value)):
			return false
	var actor_id := str(snapshot.get_player_value("id", "player"))
	for item_id_value: Variant in challenge.get(
		"required_item_ids",
		[]
	):
		var item_id := str(item_id_value)
		var item: Dictionary = snapshot.get_item(item_id)
		if (
			item_id == ""
			or item.is_empty()
			or str(item.get("owner_id", "")) != actor_id
		):
			return false
	return true


func _find_return_echo_option(option_id: String) -> Dictionary:
	for option: Dictionary in get_return_echo_options():
		if str(option.get("option_id", "")) == option_id:
			return option.duplicate(true)
	return {}


func _find_return_echo_definition(echo_id: String) -> Dictionary:
	for definition: Dictionary in return_echo_definitions:
		if str(definition.get("echo_id", "")) == echo_id:
			return definition.duplicate(true)
	return {}


func _return_echo_is_available(
		definition: Dictionary,
		snapshot: Variant
) -> bool:
	if (
		str(definition.get("location_id", ""))
		!= str(snapshot.location.get("id", ""))
	):
		return false
	var target_id := str(definition.get("target_entity_id", ""))
	if target_id == "" or snapshot.get_entity(target_id).is_empty():
		return false
	if not bool(snapshot.get_entity_state(target_id, "visible", false)):
		return false
	var completion_state_key := str(
		definition.get("completion_state_key", "return_echo_completed")
	)
	if bool(snapshot.get_entity_state(
		target_id,
		completion_state_key,
		false
	)):
		return false

	var item_id := str(definition.get("required_item_id", ""))
	var item: Dictionary = snapshot.get_item(item_id)
	var actor_id := str(snapshot.get_player_value("id", "player"))
	if item.is_empty() or str(item.get("owner_id", "")) != actor_id:
		return false
	for required_tag: Variant in definition.get(
		"required_item_tags",
		[]
	):
		if str(required_tag) not in (item.get("tags", []) as Array):
			return false
	var provenance: Dictionary = item.get("provenance", {})
	var required_provenance: Dictionary = definition.get(
		"required_item_provenance",
		{}
	)
	for key: String in required_provenance.keys():
		if provenance.get(key) != required_provenance.get(key):
			return false

	var facts: Array = snapshot.get_facts()
	for fact_type: Variant in definition.get(
		"required_fact_types",
		[]
	):
		if not _facts_include_type(facts, str(fact_type)):
			return false
	for route_id: Variant in definition.get("required_route_ids", []):
		if not _facts_include_route(facts, str(route_id)):
			return false
	var challenge_id := str(
		definition.get("required_challenge_id", "")
	)
	if (
		challenge_id != ""
		and not _facts_include_successful_challenge(
			facts,
			challenge_id
		)
	):
		return false
	return _facts_include_item_discovery(facts, item_id)


func _facts_include_type(facts: Array, fact_type: String) -> bool:
	for fact: Dictionary in facts:
		if str(fact.get("fact_type", "")) == fact_type:
			return true
	return false


func _facts_include_route(facts: Array, route_id: String) -> bool:
	for fact: Dictionary in facts:
		if (
			str(fact.get("fact_type", "")) == "actor_traveled_route"
			and str(fact.get("route_id", "")) == route_id
		):
			return true
	return false


func _facts_include_successful_challenge(
		facts: Array,
		challenge_id: String
) -> bool:
	for fact: Dictionary in facts:
		if (
			str(fact.get("fact_type", ""))
				== "actor_attempted_challenge"
			and str(fact.get("challenge_id", "")) == challenge_id
			and str(fact.get("outcome", "")) == "success"
		):
			return true
	return false


func _facts_include_item_discovery(
		facts: Array,
		item_id: String
) -> bool:
	for fact: Dictionary in facts:
		if (
			str(fact.get("fact_type", "")) == "actor_discovered_item"
			and str(fact.get("target_id", "")) == item_id
		):
			return true
	return false


func _find_investigation_option(option_id: String) -> Dictionary:
	for option: Dictionary in get_investigation_options():
		if str(option.get("option_id", "")) == option_id:
			return option.duplicate(true)
	return {}


func _find_investigation_definition(lead_id: String) -> Dictionary:
	for definition: Dictionary in investigation_definitions:
		if str(definition.get("lead_id", "")) == lead_id:
			return definition.duplicate(true)
	return {}


func _investigation_option_row(
		option: Dictionary,
		lead: Dictionary
) -> Dictionary:
	return {
		"option_id": str(option.get("option_id", "")),
		"option_type": str(option.get("option_type", "")),
		"lead_id": str(lead.get("lead_id", "")),
		"lead_title": str(lead.get("title", "调查方向")),
		"label": str(option.get("label", "处理调查方向")),
		"hours": int(option.get("hours", 0)),
		"action_type": str(
			option.get("action_type", "investigation")
		),
		"hint": str(option.get("hint", "")),
		"can_execute": true,
		"blocked_reason": "",
	}


func _investigation_lead_is_available(
		definition: Dictionary,
		lead: Dictionary,
		snapshot: Variant
) -> bool:
	var location_id := str(snapshot.location.get("id", ""))
	if (
		str(definition.get("location_id", "")) != location_id
		or str(lead.get("location_id", "")) != location_id
	):
		return false
	var target_id := str(definition.get("target_entity_id", ""))
	if (
		snapshot.get_entity(target_id).is_empty()
		or not bool(snapshot.get_entity_state(
			target_id,
			"visible",
			false
		))
	):
		return false

	var facts: Array = snapshot.get_facts()
	for source_fact_id: Variant in lead.get("source_fact_ids", []):
		if not _facts_include_id(facts, str(source_fact_id)):
			return false
	var required_fact_type := str(
		definition.get("required_fact_type", "")
	)
	if (
		required_fact_type != ""
		and not _facts_include_type_for_target(
			facts,
			required_fact_type,
			str(lead.get("lead_id", ""))
		)
	):
		return false

	var item_id := str(definition.get("required_item_id", ""))
	var item: Dictionary = snapshot.get_item(item_id)
	var actor_id := str(snapshot.get_player_value("id", "player"))
	if item.is_empty() or str(item.get("owner_id", "")) != actor_id:
		return false
	return true


func _facts_include_id(facts: Array, fact_id: String) -> bool:
	for fact: Dictionary in facts:
		if str(fact.get("fact_id", "")) == fact_id:
			return true
	return false


func _facts_include_type_for_target(
		facts: Array,
		fact_type: String,
		target_id: String
) -> bool:
	for fact: Dictionary in facts:
		if (
			str(fact.get("fact_type", "")) == fact_type
			and str(fact.get("target_id", "")) == target_id
		):
			return true
	return false


func _find_candidate(candidates: Array, rule_id: String, target_id: String) -> Variant:
	for candidate: Variant in candidates:
		if str(candidate.rule_id) != rule_id:
			continue
		if target_id != "" and str(candidate.target_id) != target_id:
			continue
		return candidate
	return null


func _candidate_not_found(
		action_id: String,
		rule_id: String,
		target_id: String,
		candidates: Array
) -> Dictionary:
	return {
		"success": false,
		"error": "candidate_not_found",
		"fixture_id": fixture_id,
		"action_id": action_id,
		"rule_id": rule_id,
		"target_id": target_id,
		"candidate_count": candidates.size(),
		"available_action_ids": _candidate_action_ids(candidates),
		"store_summary": get_store_summary(),
	}


func _candidate_blocked(candidate: Variant, candidate_count: int) -> Dictionary:
	return {
		"success": false,
		"error": "action_blocked",
		"blocked_reason": str(candidate.blocked_reason),
		"fixture_id": fixture_id,
		"action_id": str(candidate.action_id),
		"rule_id": str(candidate.rule_id),
		"target_id": str(candidate.target_id),
		"candidate_count": candidate_count,
		"candidate": candidate.to_dict(),
		"store_summary": get_store_summary(),
	}


func _execution_failure(error: String, action_id: String) -> Dictionary:
	return {
		"success": false,
		"error": error,
		"fixture_id": fixture_id,
		"action_id": action_id,
		"store_summary": get_store_summary(),
	}


func _travel_failure(error: String, route_id: String) -> Dictionary:
	return {
		"success": false,
		"error": error,
		"fixture_id": fixture_id,
		"route_id": route_id,
		"travel_count": travel_count,
		"time": get_time_summary(),
		"world_tick_count": world_tick_count,
		"store_summary": get_store_summary(),
	}


func _challenge_failure(error: String, option_id: String) -> Dictionary:
	return {
		"success": false,
		"error": error,
		"fixture_id": fixture_id,
		"option_id": option_id,
		"challenge_count": challenge_count,
		"challenge_preparation_count": challenge_preparation_count,
		"time": get_time_summary(),
		"world_tick_count": world_tick_count,
		"store_summary": get_store_summary(),
	}


func _combat_encounter_failure(
		error: String, option_id: String
) -> Dictionary:
	return {
		"success": false,
		"error": error,
		"fixture_id": fixture_id,
		"option_id": option_id,
		"combat_encounter_count": combat_encounter_count,
		"time": get_time_summary(),
		"world_tick_count": world_tick_count,
	}


func _return_echo_failure(error: String, option_id: String) -> Dictionary:
	return {
		"success": false,
		"error": error,
		"fixture_id": fixture_id,
		"option_id": option_id,
		"return_echo_count": return_echo_count,
		"time": get_time_summary(),
		"world_tick_count": world_tick_count,
		"store_summary": get_store_summary(),
	}


func _investigation_failure(error: String, option_id: String) -> Dictionary:
	return {
		"success": false,
		"error": error,
		"fixture_id": fixture_id,
		"option_id": option_id,
		"investigation_count": investigation_count,
		"investigation_defer_count": investigation_defer_count,
		"time": get_time_summary(),
		"world_tick_count": world_tick_count,
		"store_summary": get_store_summary(),
	}


func _travel_blocked_reason(
		route: Dictionary,
		destination: Dictionary,
		hours: int,
		food_count: int,
		food_cost: int,
		snapshot: Variant
) -> String:
	if not bool(route.get("enabled", true)):
		return "route_closed"
	if destination.is_empty():
		return "destination_not_found"
	if hours <= 0:
		return "invalid_route_contract"
	if food_cost < 0:
		return "invalid_route_contract"
	if not _route_access_contract_valid(route):
		return "invalid_route_contract"
	if not _route_access_time_allows(route):
		return "outside_access_window"
	if not _route_required_items_met(route, snapshot):
		return "missing_required_item"
	if food_count < food_cost:
		return "insufficient_food"
	return ""


func _route_discovery_requirements_met(
		route: Dictionary,
		snapshot: Variant
) -> bool:
	var required_fact_type := str(
		route.get("required_fact_type", "")
	)
	if required_fact_type == "":
		return true
	var required_target_id := str(
		route.get("required_fact_target_id", "")
	)
	for fact: Dictionary in snapshot.get_facts():
		if str(fact.get("fact_type", "")) != required_fact_type:
			continue
		if (
			required_target_id == ""
			or str(fact.get("target_id", "")) == required_target_id
		):
			return true
	return false


func _route_required_items_met(
		route: Dictionary,
		snapshot: Variant
) -> bool:
	var required_item_values: Variant = route.get("required_item_ids", [])
	if not required_item_values is Array:
		return false
	var actor_id := str(snapshot.get_player_value("id", "player"))
	for item_value: Variant in required_item_values:
		var item_id := str(item_value)
		var item: Dictionary = snapshot.get_item(item_id)
		if (
			item_id == ""
			or item.is_empty()
			or str(item.get("owner_id", "")) != actor_id
		):
			return false
	return true


func _route_access_time_allows(route: Dictionary) -> bool:
	if (
		not route.has("available_hour_start")
		and not route.has("available_hour_end")
	):
		return true
	if not _route_access_contract_valid(route):
		return false
	var start_hour := int(route.get("available_hour_start", -1))
	var end_hour := int(route.get("available_hour_end", -1))
	if start_hour < end_hour:
		return current_hour >= start_hour and current_hour < end_hour
	return current_hour >= start_hour or current_hour < end_hour


func _route_access_contract_valid(route: Dictionary) -> bool:
	var has_start := route.has("available_hour_start")
	var has_end := route.has("available_hour_end")
	if not has_start and not has_end:
		return true
	if has_start != has_end:
		return false
	var start_hour := int(route.get("available_hour_start", -1))
	var end_hour := int(route.get("available_hour_end", -1))
	return (
		start_hour >= 0
		and start_hour <= 23
		and end_hour >= 1
		and end_hour <= 24
		and start_hour != end_hour
	)


func _tick_failure(error: String) -> Dictionary:
	return {
		"success": false,
		"error_reason": error,
		"fixture_id": fixture_id,
		"time": get_time_summary(),
		"world_tick_count": world_tick_count,
		"store_summary": get_store_summary(),
	}


func _start_failure(error: String) -> Dictionary:
	return {
		"success": false,
		"error": error,
		"fixture_id": fixture_id,
		"rule_count": rules.size(),
		"candidate_count": 0,
	}


func _build_world_log_entry(
		step_index: int,
		step_id: String,
		candidate: Variant,
		result: Variant,
		candidate_count: int
) -> Dictionary:
	return {
		"entry_type": "player_action",
		"step_index": step_index,
		"step_id": step_id,
		"rule_id": str(candidate.rule_id),
		"action_id": str(candidate.action_id),
		"target_id": str(candidate.target_id),
		"target_display_name": str(candidate.target_display_name),
		"selected_from_candidates": true,
		"candidate_context_source": "SimSnapshot",
		"resolver_context_source": "SimSnapshot",
		"transaction_mode": str(result.transaction_mode),
		"contract_status": str(result.contract_status),
		"skip_reason": str(result.skip_reason),
		"error_reason": str(result.error_reason),
		"candidate_count": candidate_count,
		"facts_added": _fact_types(result.facts_added),
		"fact_ids": _fact_ids(result.facts_added),
		"state_changes": result.state_changes.duplicate(true),
		"state_change_count": result.state_changes.size(),
		"relationship_changes": result.relationship_changes.duplicate(true),
		"relationship_change_count": result.relationship_changes.size(),
		"memories_added": result.memories_added.duplicate(true),
		"memory_types": _memory_types(result.memories_added),
		"memory_count": result.memories_added.size(),
		"traces_added": result.traces_added.duplicate(true),
		"trace_types": _trace_types(result.traces_added),
		"trace_count": result.traces_added.size(),
		"rumors_added": result.rumors_added.duplicate(true),
		"rumor_seed_ids": _rumor_seed_ids(result.rumors_added),
		"rumor_seed_count": result.rumors_added.size(),
		"pressure_changes": result.pressure_changes.duplicate(true),
		"pressure_change_count": result.pressure_changes.size(),
		"obligations_added": result.obligations_added.duplicate(true),
		"obligation_count": result.obligations_added.size(),
		"exchanges_added": result.exchanges_added.duplicate(true),
		"exchange_count": result.exchanges_added.size(),
		"deferred_consequences_added": result.deferred_consequences_added.duplicate(true),
		"deferred_consequence_count": result.deferred_consequences_added.size(),
		"obligation_updates": result.obligation_updates.duplicate(true),
		"obligation_update_count": result.obligation_updates.size(),
		"exchange_updates": result.exchange_updates.duplicate(true),
		"exchange_update_count": result.exchange_updates.size(),
		"deferred_consequence_updates": result.deferred_consequence_updates.duplicate(true),
		"deferred_consequence_update_count": result.deferred_consequence_updates.size(),
		"item_changes": result.item_changes.duplicate(true),
		"item_change_count": result.item_changes.size(),
		"equipment_changes": result.equipment_changes.duplicate(true),
		"equipment_change_count": result.equipment_changes.size(),
		"narrative_summary": _narrative_summary(result.narrative_result),
		"narrative_result": result.narrative_result.duplicate(true),
	}


func _build_travel_log_entry(
		route: Dictionary,
		result: Variant,
		journey_index: int
) -> Dictionary:
	return {
		"entry_type": "travel",
		"step_index": journey_index,
		"step_id": "travel_%d" % journey_index,
		"route_id": str(route.get("route_id", "")),
		"from_location_id": str(route.get("from_location_id", "")),
		"to_location_id": str(route.get("to_location_id", "")),
		"hours": int(route.get("hours", 0)),
		"food_cost": int(route.get("food_cost", 0)),
		"transaction_mode": str(result.transaction_mode),
		"contract_status": str(result.contract_status),
		"skip_reason": str(result.skip_reason),
		"error_reason": str(result.error_reason),
		"facts_added": _fact_types(result.facts_added),
		"fact_ids": _fact_ids(result.facts_added),
		"state_changes": result.state_changes.duplicate(true),
		"state_change_count": result.state_changes.size(),
		"relationship_change_count": 0,
		"memory_count": 0,
		"trace_count": 0,
		"rumor_seed_count": 0,
		"pressure_change_count": 0,
		"obligation_count": 0,
		"exchange_count": 0,
		"deferred_consequence_count": 0,
		"obligation_update_count": 0,
		"exchange_update_count": 0,
		"deferred_consequence_update_count": 0,
		"item_change_count": 0,
		"equipment_change_count": 0,
		"narrative_summary": _narrative_summary(result.narrative_result),
		"narrative_result": result.narrative_result.duplicate(true),
	}


func _build_challenge_log_entry(
		option: Dictionary,
		result: Variant,
		event_id: int
) -> Dictionary:
	return {
		"entry_type": (
			"challenge_preparation"
			if str(option.get("option_type", "")) == "prepare"
			else "challenge_check"
		),
		"step_index": event_id - 1,
		"step_id": "challenge_%d" % event_id,
		"challenge_id": str(option.get("challenge_id", "")),
		"option_id": str(option.get("option_id", "")),
		"option_type": str(option.get("option_type", "")),
		"transaction_mode": str(result.transaction_mode),
		"contract_status": str(result.contract_status),
		"skip_reason": str(result.skip_reason),
		"error_reason": str(result.error_reason),
		"facts_added": _fact_types(result.facts_added),
		"fact_ids": _fact_ids(result.facts_added),
		"state_changes": result.state_changes.duplicate(true),
		"state_change_count": result.state_changes.size(),
		"relationship_change_count": 0,
		"memory_count": 0,
		"trace_count": 0,
		"rumor_seed_count": 0,
		"pressure_change_count": 0,
		"obligation_count": 0,
		"exchange_count": 0,
		"deferred_consequence_count": 0,
		"obligation_update_count": 0,
		"exchange_update_count": 0,
		"deferred_consequence_update_count": 0,
		"item_changes": result.item_changes.duplicate(true),
		"item_change_count": result.item_changes.size(),
		"equipment_changes": result.equipment_changes.duplicate(true),
		"equipment_change_count": result.equipment_changes.size(),
		"narrative_summary": _narrative_summary(result.narrative_result),
		"narrative_result": result.narrative_result.duplicate(true),
	}


func _build_combat_encounter_log_entry(
		option: Dictionary,
		result: Variant,
		event_id: int,
		roll: int
) -> Dictionary:
	return {
		"entry_type": "combat_encounter",
		"step_index": event_id - 1,
		"step_id": "combat_encounter_%d" % event_id,
		"encounter_id": str(option.get("encounter_id", "")),
		"selection_group_id": str(option.get("selection_group_id", "")),
		"option_id": str(option.get("option_id", "")),
		"approach_id": str(option.get("approach_id", "")),
		"roll": roll,
		"transaction_mode": str(result.transaction_mode),
		"contract_status": str(result.contract_status),
		"skip_reason": str(result.skip_reason),
		"error_reason": str(result.error_reason),
		"facts_added": _fact_types(result.facts_added),
		"fact_ids": _fact_ids(result.facts_added),
		"state_changes": result.state_changes.duplicate(true),
		"state_change_count": result.state_changes.size(),
		"relationship_change_count": result.relationship_changes.size(),
		"memory_count": result.memories_added.size(),
		"trace_count": result.traces_added.size(),
		"rumor_seed_count": result.rumors_added.size(),
		"pressure_change_count": result.pressure_changes.size(),
		"obligation_count": result.obligations_added.size(),
		"exchange_count": result.exchanges_added.size(),
		"deferred_consequence_count": (
			result.deferred_consequences_added.size()
		),
		"obligation_update_count": result.obligation_updates.size(),
		"exchange_update_count": result.exchange_updates.size(),
		"deferred_consequence_update_count": (
			result.deferred_consequence_updates.size()
		),
		"item_changes": result.item_changes.duplicate(true),
		"item_change_count": result.item_changes.size(),
		"equipment_changes": result.equipment_changes.duplicate(true),
		"equipment_change_count": result.equipment_changes.size(),
		"character_feature_change_count": (
			result.character_feature_changes.size()
		),
		"narrative_summary": _narrative_summary(result.narrative_result),
		"narrative_result": result.narrative_result.duplicate(true),
	}


func _build_return_echo_log_entry(
		option: Dictionary,
		result: Variant,
		event_id: int
) -> Dictionary:
	return {
		"entry_type": "return_echo",
		"step_index": event_id - 1,
		"step_id": "return_echo_%d" % event_id,
		"echo_id": str(option.get("echo_id", "")),
		"option_id": str(option.get("option_id", "")),
		"target_id": str(option.get("target_entity_id", "")),
		"item_id": str(option.get("item_id", "")),
		"transaction_mode": str(result.transaction_mode),
		"contract_status": str(result.contract_status),
		"skip_reason": str(result.skip_reason),
		"error_reason": str(result.error_reason),
		"facts_added": _fact_types(result.facts_added),
		"fact_ids": _fact_ids(result.facts_added),
		"state_changes": result.state_changes.duplicate(true),
		"state_change_count": result.state_changes.size(),
		"relationship_changes": result.relationship_changes.duplicate(true),
		"relationship_change_count": result.relationship_changes.size(),
		"memories_added": result.memories_added.duplicate(true),
		"memory_types": _memory_types(result.memories_added),
		"memory_count": result.memories_added.size(),
		"trace_count": 0,
		"rumor_seed_count": 0,
		"pressure_change_count": 0,
		"obligation_count": 0,
		"exchange_count": 0,
		"deferred_consequence_count": 0,
		"obligation_update_count": 0,
		"exchange_update_count": 0,
		"deferred_consequence_update_count": 0,
		"item_changes": result.item_changes.duplicate(true),
		"item_change_count": result.item_changes.size(),
		"equipment_changes": result.equipment_changes.duplicate(true),
		"equipment_change_count": result.equipment_changes.size(),
		"chronicle_entries_added": (
			result.chronicle_entries_added.duplicate(true)
		),
		"chronicle_entry_count": (
			result.chronicle_entries_added.size()
		),
		"investigation_changes": (
			result.investigation_changes.duplicate(true)
		),
		"investigation_change_count": (
			result.investigation_changes.size()
		),
		"narrative_summary": _narrative_summary(
			result.narrative_result
		),
		"narrative_result": result.narrative_result.duplicate(true),
	}


func _build_investigation_log_entry(
		option: Dictionary,
		result: Variant,
		event_id: int
) -> Dictionary:
	return {
		"entry_type": "investigation_choice",
		"step_index": event_id - 1,
		"step_id": "investigation_%d" % event_id,
		"lead_id": str(option.get("lead_id", "")),
		"option_id": str(option.get("option_id", "")),
		"option_type": str(option.get("option_type", "")),
		"hours": int(option.get("hours", 0)),
		"transaction_mode": str(result.transaction_mode),
		"contract_status": str(result.contract_status),
		"skip_reason": str(result.skip_reason),
		"error_reason": str(result.error_reason),
		"facts_added": _fact_types(result.facts_added),
		"fact_ids": _fact_ids(result.facts_added),
		"state_changes": result.state_changes.duplicate(true),
		"state_change_count": result.state_changes.size(),
		"relationship_changes": result.relationship_changes.duplicate(true),
		"relationship_change_count": result.relationship_changes.size(),
		"memories_added": result.memories_added.duplicate(true),
		"memory_types": _memory_types(result.memories_added),
		"memory_count": result.memories_added.size(),
		"trace_count": 0,
		"rumor_seed_count": 0,
		"pressure_change_count": 0,
		"obligation_count": 0,
		"exchange_count": 0,
		"deferred_consequence_count": 0,
		"obligation_update_count": 0,
		"exchange_update_count": 0,
		"deferred_consequence_update_count": 0,
		"item_changes": result.item_changes.duplicate(true),
		"item_change_count": result.item_changes.size(),
		"equipment_changes": result.equipment_changes.duplicate(true),
		"equipment_change_count": result.equipment_changes.size(),
		"chronicle_entries_added": (
			result.chronicle_entries_added.duplicate(true)
		),
		"chronicle_entry_count": (
			result.chronicle_entries_added.size()
		),
		"investigation_changes": (
			result.investigation_changes.duplicate(true)
		),
		"investigation_change_count": (
			result.investigation_changes.size()
		),
		"narrative_summary": _narrative_summary(
			result.narrative_result
		),
		"narrative_result": result.narrative_result.duplicate(true),
	}


func _snapshot_summary(snapshot: Variant, candidates: Array) -> Dictionary:
	return {
		"final_fact_count": snapshot.get_facts().size(),
		"final_trace_count": snapshot.get_visible_traces().size(),
		"final_rumor_count": snapshot.get_rumor_seeds().size(),
		"final_relationship_count": _count_snapshot_relationship_axes(snapshot),
		"final_memory_count": snapshot.memories.size(),
		"final_pressure_count": snapshot.get_pressures().size(),
		"final_obligation_count": snapshot.obligations.size(),
		"final_exchange_count": snapshot.exchanges.size(),
		"final_deferred_consequence_count": snapshot.deferred_consequences.size(),
		"final_item_count": snapshot.get_items().size(),
		"final_chronicle_entry_count": (
			snapshot.get_chronicle_entries().size()
		),
		"final_investigation_lead_count": (
			snapshot.get_investigation_leads().size()
		),
		"final_open_investigation_lead_count": (
			snapshot.get_open_investigation_leads().size()
		),
		"final_candidate_probe": {
			"rule_ids": _candidate_rule_ids(candidates),
			"action_ids": _candidate_action_ids(candidates),
		},
	}


func _fact_types(facts: Array) -> Array:
	var rows: Array = []
	for fact: Dictionary in facts:
		rows.append(str(fact.get("fact_type", fact.get("type", ""))))
	return rows


func _fact_ids(facts: Array) -> Array:
	var rows: Array = []
	for fact: Dictionary in facts:
		rows.append(str(fact.get("fact_id", "")))
	return rows


func _memory_types(memories: Array) -> Array:
	var rows: Array = []
	for memory: Dictionary in memories:
		rows.append(str(memory.get("memory_type", "")))
	return rows


func _trace_types(traces: Array) -> Array:
	var rows: Array = []
	for trace: Dictionary in traces:
		rows.append(str(trace.get("trace_type", "")))
	return rows


func _rumor_seed_ids(rumors: Array) -> Array:
	var rows: Array = []
	for rumor: Dictionary in rumors:
		rows.append(str(rumor.get("rumor_id", "")))
	return rows


func _narrative_summary(narrative_result: Dictionary) -> String:
	if narrative_result.has("summary"):
		return str(narrative_result.get("summary", ""))
	return str(narrative_result.get("body", ""))


func _candidate_rule_ids(candidates: Array) -> Array:
	var rows: Array = []
	for candidate: Variant in candidates:
		rows.append(str(candidate.rule_id))
	return rows


func _candidate_action_ids(candidates: Array) -> Array:
	var rows: Array = []
	for candidate: Variant in candidates:
		rows.append(str(candidate.action_id))
	return rows


func _count_states(state_store: Variant) -> int:
	var count := 0
	for entity_id: String in state_store.states.keys():
		var entity_states: Dictionary = state_store.states[entity_id]
		count += entity_states.size()
	return count


func _count_relationship_axes(relationship_store: Variant) -> int:
	var count := 0
	for source_id: String in relationship_store.relations.keys():
		var source_relations: Dictionary = relationship_store.relations[source_id]
		for target_id: String in source_relations.keys():
			var target_relations: Dictionary = source_relations[target_id]
			count += target_relations.size()
	return count


func _count_character_features(store: Variant) -> int:
	return (
		store.list_talent_assignments().size()
		+ store.list_trait_instances().size()
		+ store.list_mark_instances().size()
		+ store.list_skill_progress().size()
	)


func _count_snapshot_relationship_axes(snapshot: Variant) -> int:
	var count := 0
	for source_id: String in snapshot.relationships.keys():
		var source_relations: Dictionary = snapshot.relationships[source_id]
		for target_id: String in source_relations.keys():
			var target_relations: Dictionary = source_relations[target_id]
			count += target_relations.size()
	return count


func _empty_store_summary() -> Dictionary:
	return {
		"entities": 0,
		"facts": 0,
		"states": 0,
		"character_features": 0,
		"relationships": 0,
		"memories": 0,
		"traces": 0,
		"rumors": 0,
		"pressures": 0,
		"resource_stocks": 0,
		"obligations": 0,
		"exchanges": 0,
		"deferred_consequences": 0,
		"items": 0,
		"equipment_loadouts": 0,
		"chronicle_entries": 0,
		"investigation_leads": 0,
	}

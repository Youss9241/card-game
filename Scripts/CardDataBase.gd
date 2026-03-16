const CARDS = {#"shield"T, "agility"T,"slow"T,"rush"T,"combo"T,"flight"T,",
	"Ryu": {
		"attack": 3,
		"health": 6,
		"type": "Unit",    #VALIDER
		"color": "Red",
		"cost": 6,
		"rarety" : "Epic",
		
		"capacities": [{"type": "damage","amount":2 ,"target":-1}]
	},
	"Giant shuriken": {
		"type": "Spell",
		"color": "Red",         #NON
		"cost": 6,
		"target_team": 0,
		"rarety" : "Common",
		"capacities": [{"type": "damage", "amount":10,"target":0,"target_team": 0}]
	},
	"Dante": {
		"attack": 5,
		"health": 7,
		"type": "Unit",           #NON
		"color": "Purple",
		"rarety" : "Epic",
		"cost": 0,         #35  COUT 6 
		"tribe" : ["Demon"],
		"capacities": [{"type":"resonate","effects":[{"type":"boost_stats","amount1":1,"amount2":1,"target":-2}]}]
	},
	"Crocs Gelés": {
		"type": "Spell",
		"color": "Red",
		"cost": 1,             #VALIDER
		"target_team": 1,
		"rarety" : "common",
		"capacities": [{"type": "boost_damage", "amount":1,"target":0,"color":"Red","target_team": 1}]
	},
	"Rathalos": {
	"attack": 3,
	"health": 6,
	"type": "Unit",             #VALIDER
	"color": "Red",
	"cost": 7,
	"rarety": "Epic",
	"capacities": [{"type": "flight"}]
},
"Premiers Secours": {
	
	"type": "Spell",            #VALIDER
	"color": "Green",
	"cost": 3,
	"rarety": "Rare",
	"target_team": 1,
	"capacities":  [{"type": "boost_health", "amount":5,"target":0,"color":"Green","target_team": 1}]
},
"Héritier de l’ambition Wesker": {
	"attack": 17,
	"health": 17,            #VALIDER
	"type": "Unit",
	"color": "Black",
	"cost": 6,
	"rarety": "Legendary",
	"tribe" : ["Humain"],
	"capacities": [ {"type":"Dechainement","value":10,"used":false,"effects":[{"type":"destroy","target":1,"target_team":2}]},{ "type": "on_field", "effects": [ { "type": "boost_stats" ,"target": -2,"amount1":"-X","amount2":"-X","source":"hero_hp"} ] } ]
},
"Chun-Li": {
	"attack": 5,
	"health": 7,
	"type": "Unit",          #VALIDER
	"color": "Green",
	"cost": 8,
	"rarety": "Epic",
	"tribe" : ["Humain"],
	"capacities": [ { "type": "decimate", "effects":[{"type":"boost_stats","amount1":1,"amount2":3,"target":-2}]}]
},
"Destruction mutuelle": {
		"type": "Spell",
		"color": "Red",               #VALIDER
		"cost": 2,
		"target_team": 1,
		"rarety" : "Rare",
		"capacities": [{"type": "damage", "amount":5,"target":0,"target_team": 1,"mot_lien": "puis"},{"type": "damage", "amount":5,"target":1,"target_team": 2}]
	},
"Rathalos le Redoutable": {
	"attack": 3,
	"health": 7,
	"type": "Unit",
	"color": "Red",                #VALIDER
	"cost": 7,
	"rarety": "Legendary",
	"tribe": ["Monstre"],
	"capacities": [{"type": "flight"},{"type": "rush"},{ "type": "damage_on_hero", "effects": [ { "type": "damage" ,"amount":6,"target":1,"target_team": 2} ] } ]
},
"Ryu défiant le destin": {
		"attack": 3,
		"health": 6,
		"type": "Unit",
		"color": "Red",             #VALIDER
		"cost": 6,
		"tribe": ["Humain"],
		"rarety" : "legendary",
		"capacities":  [{"type": "rush"},{"type": "agility"}, { "type": "attaque", "effects":[{"type":"damage","amount":"X","target":-1,"source":"allied_actions"}]}]
	},
"Offrande d’âme": {
	
	"type": "Spell",            #VALIDER
	"color": "Green",
	"cost": 0,
	"rarety": "Legendary",
	"target_team": 1,
	"capacities":  [{"type": "boost_stats", "amount1":7,"amount2":7,"target":0,"target_team": 1,"condition":{"color":"Green"}},{"type": "sceau", "target":0,"target_team": 1,"same_target_cast": true,"ignore_target_text":true}]
},
"Soif d’âme": {
		"type": "Spell",
		"color": "Purple",         #VALIDER
		"cost": 2,
		"target_team": 2,
		"rarety" : "Common",
		"capacities": [{"type": "damage", "amount":2,"target":0,"target_team": 2,"lifesteal_hero": true}]
	},
	"Papillon indomptable": {
		"type": "Spell",
		"color": "Purple",
		"cost": 2,             #VALIDER a MOITIER
		"target_team": 0,
		"rarety" : "Epic",
		"capacities": [{"type": "boost_damage", "amount":-1,"target":0,"target_team": 0,"mot_lien": "puis","duration":1},{"type": "boost_damage", "amount":1,"target":1,"target_same": true}]
	},
"Barioth": {
		"attack": 1,
		"health": 8,
		"type": "Unit",    #VALIDER
		"color": "Red",
		"cost": 4,
		"rarety" : "Rare",
		"capacities": [{"type": "Vengeance","effects":[{"type": "boost_stats", "amount1": 2, "amount2": 3},{"type":"shield","action":"add","only_type_duration":true}]}],
		"tribe": ["Monstre"]
	},
"Tir écarté": {
		"type": "Spell",
		"color": "Red",         #NON
		"cost": 2,
		"target_team": 2,
		"tribe" : ["Monstre"],
		"rarety" : "Rare",
		"capacities": [{"type": "damage", "amount":3,"target":3,"target_team": 2,"split":true}]
	},
"Oichi":  {
	"attack": 0,
	"health": 8,            #VALIDER
	"type": "Unit",
	"color": "Black",
	"cost": 7,
	"rarety": "Legendary",
	"tribe" : ["Humain","Esprit"],
	"capacities": [ { "type": "on_field", "effects": [ { "type": "boost_damage", "target": -2, "amount": "X", "source": "cimetiere_allie","condition_source":{"tribe":"Esprit"}} ] },
	 { "type": "Mort", "effects": [ { "type": "destroy", "target": 1, "target_team": 2,"condition":{"value": 3,"operator": "<=", "stat": "attack"}  } ] } ]

},
"Canon Bestial":{
	
	"type": "Spell",            #VALIDER
	"color": "Green",
	"cost": 2,
	"rarety": "Common",
	"target_team": 1,
	"capacities":  [{"type": "boost_damage", "amount":2,"target":0,"target_team": 1}]
},
"Désamorcer":{
	
	"type": "Spell",            #VALIDER
	"color": "Green",
	"cost": 2,
	"rarety": "Common",
	"target_team": 2,
	"capacities":  [{"type": "sceau","target":0,"target_team": 2}]
},
"Saut mural":{
	
	"type": "Spell",            #VALIDER
	"color": "Green",
	"cost": 1,
	"rarety": "Common",
	"target_team": 1,
	"capacities":  [{"type":"dummy","target":0,"target_team": 1},{"type": "shield","action": "add","only_type_duration":true,"target_same_cast":true}]
},
"Tigre Neon": {
	"attack": 1,
	"health": 10,
	"type": "Unit",
	"color": "Red",                #VALIDER
	"cost": 3,
	"rarety": "Rare",
	"tribe": ["Machine"],
	"capacities": [{ "type": "damage_on_hero", "effects": [ { "type": "damage" ,"amount":1,"target":3,"target_team": 2} ] } ]
},
"Typhon rugissant": {
		"type": "Spell",
		"color": "Green",         #NON
		"cost": 2,
		"target_team": 0,
		"rarety" : "Legendary",
		"capacities": [{"type": "damage", "amount":7,"target":3,"target_team":0,"condition":{"has_capacity": "flight"},"mot_lien":"puis"},{"type": "flight","target":3,"target_team": 0,"action":"remove"}]
},
"Mangeur de Légendes Nergigante":  {
	"attack": 0,
	"health": 1,            #VALIDER
	"type": "Unit",
	"color": "Black",
	"cost": 6,
	"rarety": "Legendary",
	"tribe" : ["Monstre"],
	"capacities": [  
	 { "type": "send_to_grave", "target_zone": 1,"target":5 ,"mot_lien":"Puis"},{"type":"boost_stats","target":-2,"amount1":7,"amount2":7},{"type":"Quand un ennemie meurt",
	"effects":[{"type":"send_to_ex_pocket","target_zone":2,"target":1}]}]

},
"Reine Démon":{
	"type": "Spell",            #VALIDER
	"color": "Black",
	"cost": 3,
	"rarety": "Epic",
	"target_team": 1,
	"capacities":  [ { "type": "send_to_grave", "target_zone": 1,"target":3, },{"type": "invocation","target":1,"target_zone": 2,"ignore_target_text": true,"condition": {"type": "unit","tribe": "Esprit","stat": "cost","operator": "<=","value": 6} }]
},
"M. Bison": {
	"attack": 6,
	"health": 7,            #VALIDER
	"type": "Unit",
	"color": "Black",
	"cost": 8,
	"rarety": "Epic",
	"tribe" : ["Humain"],
	"capacities": [{"type":"Mort","effects":[
	{"type":"boost_stats","amount1":2,"amount2":2,"target":1,"target_zone":2,"condition":{"color":"Black","stat":"cost","operator":"<=","value":6,"type":"unit"}},
	{"type":"send_to_ex_pocket","target":1,"target_zone":2,"same_target_cast":true}
	]}]
},
"Coupe-griffes": {
		"type": "Spell",
		"color": "Purple",
		"cost": 3,             #VALIDER a MOITIER
		"target_team": 2,
		"rarety" : "Rare",
		"capacities": [{"type": "boost_damage", "amount":-3,"target":0,"target_team": 2,"duration":1}]
	},
"Intimidation Démoniaque":{
		"type": "Spell",
		"color": "Purple",
		"cost": 4,             #VALIDER a MOITIER
		"target_team": 2,
		"rarety" : "Rare",
		"capacities": [{"type": "return_back","target":0,"target_team": 2,"condition":{"stat":"cost","operator":"<=","value":5}}]
},
"Dragon de la Ruine": {
		"type": "Spell",
		"color": "Black",
		"cost": 4,             #VALIDER a MOITIER
		"target_team": 1,
		"rarety" : "Rare",
		"capacities": [{"type": "boost_stats", "amount1":3,"amount2":3,"target":3,"target_team": 1},{"type":"destroy_after_attack","duration":1,"same_target_cast":true}]
	},
"Faux Trône"
: {
		"type": "Spell",
		"color": "Black",
		"cost": 4,             #VALIDER a MOITIER
		"target_team": 1,
		"rarety" : "Rare",
		"capacities": [{"type": "send_to_grave", "target_zone": 1,"target":1,"condition_trie": {"stat": "cost", "desc": true} }]
	},
"Ashikaga Yoshiteru":{
	"attack":3,"health":7,"type":"Unit","color":"Green","cost":6,
	"rarety":"Rare","tribe":["Human"],
	"capacities":[{
		"type":"Level-up","xp_need":3,"xp_base":3,"level_actuel":1,
		"effects":{
			2:[{"type":"boost_health","amount":3,"target":-2,"ignore_target_text":true}],
			3:[
				{"type":"boost_damage","amount":1,"target":-2,"ignore_target_text":true},
				{"type":"agility"}
			]
		}
	}]
},
"Prédation égoïste":{
	"type": "Spell",            #VALIDER
	"color": "Black",
	"cost": 1,
	"rarety": "Common",
	"target_team": 1,
	"capacities":  [{"type": "destroy","target":0,"target_team": 1,"mot_lien": "puis"},{"type":"boost_health","target_hero":1,"amount":5}]
},
"Mort":{
	"type": "Spell",            #VALIDER
	"color": "Black",
	"cost": 2,
	"rarety": "Common",
	"target_team": 2,
	"capacities":  [{"type": "destroy","target":0,"target_team": 2,"condition":{"stat": "cost","operator": "<=","value": 3}},{"type":"sacrifice_hp","target_hero":1,"amount":2}]
},
"Pointes meurtrières":{
	"type": "Spell",            #VALIDER
	"color": "Black",
	"cost": 2,
	"rarety": "Common",
	"target_team": 2,
	"capacities":  [{"type": "destroy","target":1,"target_team": 2,"condition":{"stat": "attack","operator": "<=","value": 2}},{"type":"sacrifice_hp","target_hero":1,"amount":3}]
},
"Baril explosif":{
		"type": "Spell",
		"color": "Red",         #NON
		"cost": 2,
		"target_team": 2,
		"rarety" : "Common",
		"capacities": [{"type": "damage", "amount":1,"target":3,"target_team": 2}]
	},
"Pouvoir Psycho":{
	"type": "Spell",            #VALIDER
	"color": "Black",
	"cost": 2,
	"rarety": "Common",
	"target_team": 1,
	"capacities":  [{"type": "flight","target":0,"target_team": 1,"duration":1,"action": "add","only_type_duration":true},{"type":"sacrifice_hp","target_hero":1,"amount":3}]
	
},
"Ombre de la Ruine Kage":{
		"attack": 2,
		"health": 7,
		"type": "Unit",
		"color": "Red",             #VALIDER
		"cost": 6,
		"tribe": ["Spirit"],
		"rarety" : "legendary",
		"capacities": [{"type": "attaque", "effects":[{"type":"boost_damage","amount":3,"target":-2, 
		"condition_game":{"count":{"zone":"allied_actions"},"operator":"==","value":0}}]}, {"type": "rush"}, {"type":"Perforation"}, {"type":"insensible au dégat","duration_seconde":10}]
},

"État de néant":{
		"type": "Spell",
		"color": "Red",
		"cost": 1,             #VALIDER
		"target_team": 1,
		"rarety" : "Legendary",
		"capacities": [{"type": "boost_damage", "amount":"X","target":0,"target_team": 1,"source":"allied_actions"}]
	
},
#"Sakura":{
	#"attack": 3,
		#"health": 6,
		#"type": "Unit",    #VALIDER
		#"color": "Red",
		#"cost": 5,
		#"rarety" : "Rare",
		#"capacities": [{"type": "damage","amount":2 ,"target":-1},{"type":"Charge Art","amount":3},{"type":"when_stat_becomes","used":false,"stat": "attack","value": 5,"effects":[{"type": "Anti Riposte","action":"add","target":2,"target_team":1,"only_type_duration":false}]}]
#},
"Sakura":{
	"attack": 3,
		"health": 6,
		"type": "Unit",    #VALIDER
		"color": "Red",
		"cost": 5,
		"rarety" : "Rare",
		"capacities": [
		{
			"type": "when_stat_becomes",
			"used": false,
			"stat": "attack",
			"value": 5,
			"effects": [
				{"target":3,"target_team":1,"type":"dummy"}, 
				{"type":"attaque","action":"add","same_target_cast":true,"effects":[{"type":"damage","amount":2,"target":2,"target_team":2}]}
			]
		}
	]
},

"Magala Sombre":{
	"attack": 3,
		"health": 7,
		"type": "Unit",    #VALIDER
		"color": "Black",
		"cost": 6,
		"tribe" : ["Monster"],
		"rarety" : "Rare",
		"capacities":[{"type":"Propagation"},{
		"type":"Level-up","xp_need":6,"xp_base":6,"level_actuel":1,
		"effects":{
			2:[{"type":"turn_into","amount":"Magala Lumineux","target":-2}],
			
		}
	}]
},

#"Test":{
	#"attack": 4,
	#"health": 9,
	#"type": "Unit",            #VALIDER
	#"color": "Black",
	#"cost": 3,
	#"rarety": "Epic",
	#"capacities":  [ {"type": "invocation","target":2,"SourceCard":1,"ignore_target_text":true,"condition":{"type":"unit","name": ["Magala Lumineux", "Magala Sombre"]} }]
#},
"Destin de Sang":{
	"type": "Spell",
		"color": "Black",
		"cost": 2,             #VALIDERf
		"target_team": 1,
		"rarety" : "Legendary",
		"capacities": [{"type":"boost_damage","amount":"X","target":0,"target_team":1,"source":"cimetiere_allie","condition_source":{"color":"Black"}},{"type":"Mort","action":"add","only_type_duration":false,"same_target_cast": true,"effects":[{"type":"damage","amount":"X","target":1,"target_team":2,"source":"attack"}]}]
	
},
"Ryu Corrompu":{
	"attack": 2,
	"health": 8,
	"type": "Unit",            #VALIDER
	"color": "Red",
	"cost": 5,
	"rarety": "Epic",
	"tribe": ["Human"],
	"capacities":  [{"type":"damage","amount":3,"target":1,"target_team":2},{"type":"Ascension","effects":[{"type":"turn_into","target":-2,"amount":"Evil Ryu"}]}]
},
#"Test":{
	#"attack": 4,
	#"health": 9,
	#"type": "Unit",            #VALIDER
	#"color": "Black",
	#"cost": 3,
	#"rarety": "Epic",
	#"capacities":  [ {"type": "invocation","target":1,"target_zone":2,"ignore_target_text":true}]
#},
"Usurpateur Noir Urizen":{
	"attack": 4,
	"health": 7,
	"type": "Unit",            #VALIDER
	"color": "Black",
	"cost": 5,
	"rarety": "Epic",
	"capacities":  [ {"type":"Voile"},{"type":"sacrifice_hp","amount":"X","target_hero":1,"source":"hero_hp","modifiers": [
		{"op": "divide", "value": 2}	
	]},{
		"type":"Level-up","xp_need":3,"xp_base":3,"level_actuel":1,
		"effects":{
			2:[{"type":"destroy","target":1,"target_team":2,"condition":{"value": 3,"operator": "<=", "stat": "cost"}}],
			3:[{"type":"boost_health","amount":5,"target":-2}],
			4:[{"type":"destroy","target":1,"target_team":2}],
		}
	}]
},
"Plein potentiel":{
	"type": "Spell",
		"color": "Red",
		"cost": 5,             #VALIDERf
		"target_team": -1,
		"rarety" : "Epic",
		"capacities": [
	{
		"type": "invocation",
		"target": 2,
		"SourceCard": 1,
		"ignore_target_text": true,
		"condition": {
			"type": "unit",
			"stat": "cost",
			"operator": "==",
			"value": "X",
			"source": "boost_allie_Spell",
			"modifiers": [
				{"op": "add", "value": 5}
			]
		}
	}
]
	
},
"Poisson mort":{
	"attack": 1,
	"health": 4,            #VALIDER
	"type": "Unit",
	"color": "Black",
		"cost": 3,
	"rarety": "Commun",
	"tribe" : ["Esprit"],
	#"capacities": [  { "type": "send_to_ex_pocket","target":1,"target_zone":2,"ignore_target_text": true,"condition":{"color":"Black","stat":"cost","operator":"<=","value":6}}]
	"capacities" : [{"type":"Mort","effects":[{"type":"destroy","target":-1,"condition":{"value": 4,"operator": "<=", "stat": "health"}}]}]
},
"Genma King":{
	"attack": 2,
	"health": 12,            #VALIDER
	"type": "Unit",
	"color": "Black",
	"cost": 6,
	"rarety": "Legendary",
	"tribe" : ["Esprit"],
	#"capacities": [  { "type": "send_to_ex_pocket","target":1,"target_zone":2,"ignore_target_text": true,"condition":{"color":"Black","stat":"cost","operator":"<=","value":6}}]
	"capacities": [
	{
		"type": "Quand un ennemie meurt",
		"effects": [
			{"type":"dummy","target":1,"target_zone": 2,"condition":{"tribe":"Esprit"}},{
				"type": "shield",
				"action": "add",
				"only_type_duration":true,
				"target_same_cast":true,
				
			},
			{"type": "invocation","same_target_cast": true}
		]
	}
]
},
"Fleurs cauchemardesques":{

	"type": "Spell",            #VALIDER
	"color": "Black",
	"target_team":-1,
	"cost": 6,
	"rarety": "Legendary",
	"capacities":  [ {"type": "invocation","target":3,"SourceCard":1,"ignore_target_text":true,"condition":{"type":"unit","tribe":"Esprit","stat":"cost","operator":"<=","value":4}}]
},
"Général des Genma":{
	"type": "Unit",            #VALIDER
	"color": "Black",
	"attack": 5,
	"cost": 3,
	"health": 5,
	"tribe" : ["Esprit"],
	"rarety": "Commun",
	"capacities": [{"type":"boost_stats","amount1":-3,"amount2":-3,"target":-2}]
	
},
"Diablotin":{
	"type": "Unit",            #VALIDER
	"color": "Black",
	"attack": 3,
	"cost": 3,
	"health": 3,
	"tribe" : ["Esprit"],
	"rarety": "Rare",
	"capacities": [{"type":"on_field","effects":[{"type":"boost_health","amount":5,"target_hero":2}]}]
	
},
"Dame":{
	"type": "Unit",            #VALIDER
	"color": "Red",
	"attack": 2,
	"cost": 6,
	"health": 7,
	"tribe" : ["Human"],
	"rarety": "Epic",
	"capacities": [{"type":"damage","amount":7,"target":3,"target_team": 2,"split":true,"active_effet_degat":true},{"type":"destroy","target_zone":4,"target":3},{"type":"Détruit par effet de dégâts",
	"effects":[{"type":"boost_damage","amount":1,"target":-2}]}]
	
},
"frénésie":{
	"type": "Spell",
		"color": "Red",
		"cost": 2,             #VALIDER
		"target_team": 2,
		"rarety" : "Epic",
		"capacities": [{"type": "damage", "amount":"X","target":0,"target_team": 2,"source":"level_up"}]
},
"Axl":{
	"attack": 2,
		"health": 4,
		"type": "Unit",    #VALIDER
		"color": "Red",
		"cost": 3,
		"tribe" : ["Machine"],
		"rarety" : "Commun",
		"capacities":[{"type":"damage","amount":1,"target":-1},{
		"type":"Level-up","xp_need":3,"xp_base":3,"level_actuel":1,
		"effects":{
			2:[{"type":"boost_health","amount":3,"target":-2}],
			3:[{"target":-2,"type":"dummy"}, 
				{"type":"attaque","action":"add","same_target_cast":true,"effects":[{"type":"damage","amount":"X","target":-1,"source":"attack"}]}]
			
		}
	}]
},
"test": {
		"attack": 3,
		"health": 6,
		"type": "Unit",    #VALIDER
		"color": "Red",
		"cost": 3,
		"rarety" : "Epic",
		
		"capacities": [{"type": "Exploration","amount":2 ,"target":-1}]
	},





#,{"type": "invocation","target":1,"target_zone": 2,"ignore_target_text": true,"condition": {"type": "unit","tribe": "Esprit","stat": "cost","operator": "<=","value": 6} }




#1234567891011121314151617
#1234567891011121314151617




}

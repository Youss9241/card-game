const CARDS = {#"shield"T, "agility"T,"slow"T,"rush"T,"combo"T,"flight"T,",
	
"Magala Lumineux": {
	"attack": 4,
	"health": 9,
	"type": "Unit",    #VALIDER
	"color": "Green",
	"cost": 9,
	"tribe": ["Monster"],
	"rarety": "Epic",
	"capacities": [
		{"type": "Propagation"},
		{
			"type": "on_field",
			"effects": [
				{"type": "boost_health", "amount":6, "target_hero":1}
			]
		}
	]
},
"Evil Ryu":{
	"attack": 4,
	"health": 8,
	"type": "Unit",            #VALIDER
	"color": "Red",
	"cost": 6,
	"rarety": "Epic",
	"tribe": ["Human"],
	"capacities":  [{"type":"Eveillé"},{"type":"attaque","effects":[{"type":"destroy","target_zone":2,"target":1}]}]
},





}

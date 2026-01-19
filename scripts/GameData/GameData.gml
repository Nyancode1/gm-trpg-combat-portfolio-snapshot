// Action Library
global.actionLibrary = 
{
	attack :
	{
		name : "Nomal Attack",
		description : "{0} attack!",
		subMenu : "Attack",
		targetRequired : true,
		targetEnemyByDefault : true,
		targetAll : MODE.NEVER,
		userAnimation : "attack",
		effectSprite : sAttackBonk,
		effectOnTarget : MODE.ALWAYS,
		func : function(_user, _target){
			// ceil 모든실수를 올림으로 정수처리
			var _damage = ceil(_user.strength + random_range(-_user.strength*0.25, _user.strength*0.25));
			BattleChangeHP(_target[0], -_damage, 0);
		}
	},
	iec :
	{
		name : "Iec Spell",
		description : "{0} casts Iec!",
		subMenu : "Attack",
		mpCost : 4,
		targetRequired : true,
		targetEnemyByDefault : true, // 0 : party/self, 1 : enemy
		targetAll : MODE.VARIES,
		userAnimation : "cast",
		effectSprite : sAttackIce,
		effectOnTarget : MODE.ALWAYS,
		func : function(_user, _target){
			for(var i = 0; i < array_length(_target); i++){
				// ceil 모든실수를 올림으로 정수처리
				var _damage = irandom_range(10,15);
				if(array_length(_target) > 1) _damage = ceil(_damage*0.75);
				BattleChangeHP(_target[i], -_damage, 0);
			}
			BattleChangeMP(_user, -mpCost);
		}
	},
	fire :
	{
		name : "Fire Spell",
		description : "{0} casts Fire!",
		subMenu : "Attack",
		mpCost : 7,
		targetRequired : true,
		targetEnemyByDefault : true, // 0 : party/self, 1 : enemy
		targetAll : MODE.VARIES,
		userAnimation : "cast",
		effectSprite : sAttackFire,
		effectOnTarget : MODE.ALWAYS,
		func : function(_user, _target){
			for(var i = 0; i < array_length(_target); i++){
				// ceil 모든실수를 올림으로 정수처리
				var _damage = irandom_range(10,15);
				if(array_length(_target) > 1) _damage = ceil(_damage*0.9);
				BattleChangeHP(_target[i], -_damage, 0);
			}
			BattleChangeMP(_user, -mpCost);
		}
	},
}

enum MODE{
	NEVER = 0,
	ALWAYS = 1,
	VARIES = 2	
}

// item Library
global.inventory = 
{
	hpPotion : {
		name : "HpPotion",
		subMenu : "Inventory",
		description : "{0} use HpPotion",
		targetRequired : false,
		targetEnemyByDefault : false, // 0 : party/self, 1 : enemy
		targetAll : MODE.NEVER,
		potionCount : 2,
		hpRecovery : 20,
		targetRequired : false,
		userAnimation : "heal",
		effectSprite : sAttackHeal,
		effectOnTarget : MODE.ALWAYS,
		effectSpriteNoTarget : sAttackHeal,
		func : function(_user, _type, _heal){
			BattleHeal(_user, global.inventory.hpPotion, hpRecovery);
			potionCount--;
		},
	},
	mpPotion : {
		name : "MpPotion",
		subMenu : "Inventory",
		description : "{0} use MpPotion",
		targetRequired : false,
		targetEnemyByDefault : false, // 0 : party/self, 1 : enemy
		targetAll : MODE.NEVER,
		potionCount : 2,
		mpRecovery : 15,
		targetRequired : false,
		userAnimation : "heal",
		effectSprite : sAttackHeal,
		effectOnTarget : MODE.ALWAYS,
		func : function(_user, _type, _heal){
			BattleHeal(_user, global.inventory.mpPotion, mpRecovery);
			potionCount--;
		},
	},
}

//Party data
global.party = 
[
	{
		name: "Lulu",
		hp: 89,
		hpMax: 89,
		mp: 15,
		mpMax: 15,
		xp : 0,
		strength: 6,
		sprites : { idle: sLuluIdle, attack: sLuluAttack, defend: sLuluDefend, down: sLuluDown},
		inventorys : [global.inventory],
		actions : [global.actionLibrary.attack]
	}
	,
	{
		name: "Questy",
		hp: 44,
		hpMax: 44,
		mp: 30,
		mpMax: 30,
		xp : 0,
		strength: 4,
		sprites : { idle: sQuestyIdle, attack: sQuestyCast, cast: sQuestyCast, down: sQuestyDown},
		inventorys : [global.inventory],
		actions : [global.actionLibrary.attack, global.actionLibrary.iec, global.actionLibrary.fire]
	}
]

//Enemy Data
global.enemies =
{
	slimeG: 
	{
		name: "Slime",
		hp: 10,
		hpMax: 30,
		mp: 0,
		mpMax: 0,
		strength: 5,
		sprites: { idle: sSlime, attack: sSlimeAttack},
		actions: [global.actionLibrary.attack],
		xpValue : 15,
		AIscript : function()
		{
			// enemy turn ai goes here
			// attack random party member
			var _action = actions[0];
			var _possibleTarget = array_filter(oBattle.partyUnits, function(_unit, _index){
				return (_unit.hp > 0);
			});
			var _target = _possibleTarget[irandom(array_length(_possibleTarget) -1)];
			return [_action, _target];
		}
	}
	,
	bat: 
	{
		name: "Bat",
		hp: 15,
		hpMax: 15,
		mp: 0,
		mpMax: 0,
		strength: 4,
		sprites: { idle: sBat, attack: sBatAttack},
		actions: [global.actionLibrary.attack],
		xpValue : 18,
		AIscript : function()
		{
			// enemy turn ai goes here
			// attack random party member
			var _action = actions[0];
			var _possibleTarget = array_filter(oBattle.partyUnits, function(_unit, _index){
				return (_unit.hp > 0);
			});
			var _target = _possibleTarget[irandom(array_length(_possibleTarget) -1)];
			return [_action, _target];
		}
	}
}






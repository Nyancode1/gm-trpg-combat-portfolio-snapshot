/// @description Insert description here
// You can write your code in this editor

instance_deactivate_all(true);

units = [];
turn = 0;
unitTurnOrder = [];
unitRenderOrder = [];

batEnd = false;

turnCount = 0;
roundCount = 0;
battleWaitTimeFrame = 30;
battleWaitTimeRemaining = 0;
battleText = "";
currentUser =  noone;
currentAction = -1;
currentTargets = noone;

// Make targetting cursor
cursor = {
	activeUser : noone,
	activeTarget : noone,
	activeAction : -1,
	targetSide : -1,
	targetIndex : 0,
	targetAll : false,
	confirmDelay : 0,
	active : false
};

// Make enemies
for(var i = 0; i < array_length(enemies); i++){
	enemyUnits[i] = instance_create_depth(x+250+(i*10), y+68+(20*i), depth-10, oBattleUnitEnemy,enemies[i]);
	array_push(units,enemyUnits[i]);
}

// Make party
for(var i = 0; i < array_length(global.party); i++){
	partyUnits[i] = instance_create_depth(x+70+(i*10), y+68+(15*i), depth-10, oBattleUnitPC,global.party[i]);
	array_push(units,partyUnits[i]);
}

// Suffle turn order
unitTurnOrder = array_shuffle(units);


// Get render order
RefreshRenderOrder = function(){
	unitRenderOrder = [];
	array_copy(unitRenderOrder,0,units,0,array_length(units));
	// 함수가 음수를 반환시 첫번째 항목이 먼저 이동, 양수면 2번째항목이 이동, 0이면 그대로
	array_sort(unitRenderOrder,function(_1, _2){
		return _1.y - _2.y;
	});
}
RefreshRenderOrder();

function BattleStateSelectAction(){
	if(!instance_exists(oMenu)){
		// Get current unit
		var _unit = unitTurnOrder[turn];
	
		// is the unit dead or unable to act?
		if(!instance_exists(_unit)) || (_unit.hp <= 0){
			battleState = battleStateVictoryCheck;
			exit;
		}
		// Select an action to perfrom
		// BeginAction(_unit.id, global.actionLibrary.attack, _unit.id);
	
		// if unit is player controlled:
		if(_unit.object_index == oBattleUnitPC){
			// Compile the action Menu
			var _menuOptions = [];
			var _subMenus = {};
			
			var _actionList = _unit.actions;
			//Inventory size;
			var keys = variable_struct_get_names(global.inventory);
			var _inventoryList = _unit.inventorys;
			for(var i = 0; i < array_length(_actionList); i++){
				var _action = _actionList[i];
				var _available = true; // later we'll check mp cost here..
				if (_action == global.actionLibrary.iec) || (_action == global.actionLibrary.fire){
					if(_unit.mp - _action.mpCost <= 0){
						_available = false;
					}
				}
				
				var _nameAndCount = _action.name; // later we'll modify the name to include the item count, if the action is an item
				if(_action.subMenu == -1){
					array_push(_menuOptions,[_nameAndCount, MenuSelectAction,[_unit, _action], _available]);
				}
				else{
					// create or add to a submenu
					if(is_undefined(_subMenus[$ _action.subMenu])){
						variable_struct_set(_subMenus, _action.subMenu, [[_nameAndCount, MenuSelectAction, [_unit, _action], _available]]);
					}
					else{
						array_push(_subMenus[$ _action.subMenu], [_nameAndCount, MenuSelectAction, [_unit, _action], _available]);
					}
				}
			}
				
			for(var i = 0; i < array_length(keys); i++){
				var key = keys[i]; 
				var _inventroy = global.inventory[$ key];
				var _available = true; // later we'll check mp cost here..
				var _nameAndCount = _inventroy.name; // later we'll modify the name to include the item count, if the action is an item
				if (_inventroy.potionCount <= 0){
					_available = false;
				}
				if(_inventroy.subMenu == -1){
					array_push(_menuOptions,[_nameAndCount, MenuSelectAction,[_unit, _inventroy], _available]);
				}
				else{
					// create or add to a submenu
					if(is_undefined(_subMenus[$ _inventroy.subMenu])){
						variable_struct_set(_subMenus, _inventroy.subMenu, [[_nameAndCount, MenuSelectAction, [_unit, _inventroy], _available]]);
					}
					else{
						array_push(_subMenus[$ _inventroy.subMenu], [_nameAndCount, MenuSelectAction, [_unit, _inventroy], _available]);
					}
				}
			}
			// turn unit is AI controlled
			var _subMenusArray = variable_struct_get_names(_subMenus);
			for(var i = 0; i < array_length(_subMenusArray); i++){
				// sort submenu if needed
				// (here)
				// add back option at the end of each submenu
				array_push(_subMenus[$ _subMenusArray[i]], ["Back", MenuGoBack, -1, true]);
				// add submenu into main menu
				array_push(_menuOptions, [_subMenusArray[i], SubMenu, [_subMenus[$ _subMenusArray[i]]], true]);
			}
			Menu(x+10, y+110, _menuOptions, , 74, 60);
		}
		else{
			var _enemyAction = _unit.AIscript();
			if(_enemyAction != -1) BeginAction(_unit.id, _enemyAction[0], _enemyAction[1]);
		}
	}
}
function BeginAction(_user, _action, _target){
	currentUser = _user;
	currentAction = _action;
	currentTargets = _target;
	battleText = string_ext(_action.description, [_user.name]);
	// is_array 배열일 때
	if(!is_array(currentTargets)){
		currentTargets = [currentTargets];
	}
	battleWaitTimeRemaining = battleWaitTimeFrame;
	with(_user){
		acting = true;
		// play user animation if it is defined for that action, and that user
		if(!is_undefined(_action[$ "userAnimation"])) && (!is_undefined(_user.sprites[$ _action.userAnimation])){
			sprite_index = sprites[$ _action.userAnimation];
			image_index = 0;
		}
	}
	battleState = battleStatePerfromAction;
}
function battleStatePerfromAction(){
	// if animation etc is still playing
	if(currentUser.acting){
		//when it ends, perfrom action effect if it exists
		if(currentUser.image_index >= currentUser.image_number -1){
			with(currentUser){
				sprite_index = sprites.idle;
				image_index = 0;
				acting = false;
			}
			if(variable_struct_exists(currentAction, "effectSprite")){
				if(currentAction.effectOnTarget == MODE.ALWAYS) || ((currentActiong.effectOnTarget == MODE.VARIES) && (array_length(currentTargets) <= 1)){
					for(var i = 0; i < array_length(currentTargets); i++){
						instance_create_depth(currentTargets[i].x,currentTargets[i].y,currentTargets[i].depth-1,oBattleEffect,{sprite_index : currentAction.effectSprite});
					}
				}
				else{ // play it at 0,0
					var _effectSprite = currentAction.effectSprite;
					if(variable_struct_exists(currentAction, "effectSpriteNoTarget")){
						_effectSprite = currentAction.effectSpriteNoTarget;
					}
					instance_create_depth(x,y,depth-100,oBattleEffect,{sprite_index : _effectSprite});
				}
			}
			currentAction.func(currentUser,currentTargets);
		}
		
	}
	else{ // wait for delay ant then end the turn
		if(!instance_exists(oBattleEffect)){
			battleWaitTimeRemaining--;
			if(battleWaitTimeRemaining == 0){
				battleState = battleStateVictoryCheck;
			}
		}
	}
	
}

function battleStateVictoryCheck(){
	var _enemyexist = false;
	var _partyexist = false;
	
	// 적 생존 확인
	for (var i = 0; i < array_length(enemyUnits); i++) {
		if (instance_exists(enemyUnits[i]) && enemyUnits[i].hp > 0) {
			_enemyexist = true;
			break;
		}
	}
	for(var i = 0; i < array_length(partyUnits); i++) {
		if (instance_exists(partyUnits[i]) && partyUnits[i].hp > 0) {
			_partyexist = true;
			break;
		}
	}
	
	if(!_enemyexist) {
		battleState = battleEnd;
		battleText = "Battle win!"
		exit;
    }
    
    if (!_partyexist) {
        battleState = battleEnd;
		battleText = "Battle Loser..."
        exit;
    }
	battleState = battleStateTurnProgression;
}

function battleEnd(){
	if(batEnd){
		for(var i = 0; i < array_length(global.party); i++){
			global.party[i].hp = partyUnits[i].hp;
			global.party[i].mp = partyUnits[i].mp;
			for(var j = 0; j < array_length(enemyUnits); j++){
				var _xp = enemyUnits[j].xpValue;
				global.party[i].xp += _xp; 
			}
		}
		instance_activate_all();
		with(oMenu) instance_destroy();
		instance_destroy();
	}
}

function battleStateTurnProgression(){
	battleText = ""; // reset battle text
	turnCount++;
	turn++;
	// Loop turns
	if(turn > array_length(unitTurnOrder) -1){
		turn = 0;
		roundCount++;
	}
	battleState = BattleStateSelectAction;
}

battleState = BattleStateSelectAction;






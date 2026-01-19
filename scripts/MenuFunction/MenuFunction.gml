// Script assets have changed for v2.3.0 see
// https://help.yoyogames.com/hc/en-us/articles/360005277377 for more information
/// @desc Menu - maker a menu, option provided in the form [["name", function, argument], [...]]


function Menu(_x, _y, _options, _description = -1, _width = undefined, _height = undefined){
	with(instance_create_depth(_x, _y,-99999,oMenu)){
		options = _options;
		description = _description;
		var _optionCount = array_length(_options);
		visibleOptionsMax = _optionCount;
		
		// Set up size
		xmargin = 10;
		ymargin = 8;
		draw_set_font(fnM5x7);
		heightLine = 12;
		
		// Auto width
		if(_width == undefined){
			width = 1;
			if(description != -1) width = max(width, string_length(_description));
			for(var i = 0; i < _optionCount; i++){
				width = max(width, string_width(_options[i][0]));
			}
			widthFull = width + xmargin *2;
		}else widthFull = _width;
		if(_height == undefined){
			height = heightLine * (_optionCount + (description != -1));
			heightFull = height + ymargin * 2;
			
		}
		else{
			heightFull = _height;
			//scrolling?
			if(heightLine * (_optionCount + (description != -1)) > _height - ymargin * 2){
				scrolling = true;
				visibleOptionsMax = (_height - ymargin * 2) div heightLine;
			}
		}
	}
}

function SubMenu(_options){
	// store ord option in array and increase submenu level
	optionsAbove[subMenuLevel] = options;
	subMenuLevel++;
	options = _options;
	hover = 0;
}

function MenuGoBack(){
	subMenuLevel--;
	options = optionsAbove[subMenuLevel];
	hover = 0;
	
	
}

function MenuSelectAction(_user, _action){
	with(oMenu) active = false;
	
	// Activate	the targetting cursor of needed, or simply begin the action
	with(oBattle){
		if(_action.targetRequired){
			with(cursor){
				active = true;
				activeAction = _action;
				targetAll = _action.targetAll;
				if(targetAll == MODE.VARIES) targetAll = true;
				activeUser = _user;
				
				// Which side to target by default?
				if(_action.targetEnemyByDefault){
					targetIndex = 0;
					targetSide = oBattle.enemyUnits;
					activeTarget = oBattle.enemyUnits[targetIndex];
				}
				else{ // target self by default
					targetSide = oBattle.partyUnits;
					activeTarget = activeUser;
					var _findSelf = function(_element){
						return (_element == activeTarget)
					}
								// 배열의크기만큼 사용한 함수에 조건이 맞는 배열 을 넣음
					targetIndex = array_find_index(oBattle.partyUnits, _findSelf);
				}
			}
		}
		else{
			// If no target needed, begin the action and end the menu
			BeginAction(_user, _action, _user);
			with(oMenu) instance_destroy();
		}
		
	}
}












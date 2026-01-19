# TRPG 전투 시스템 학습 프로젝트

> GameMaker Studio 2를 활용한 턴제 RPG 전투 시스템 구현 학습

## 프로젝트 개요

유튜브 튜토리얼을 기반으로 턴제 RPG의 핵심 설계 패턴을 학습한 프로젝트입니다.
FSM(Finite State Machine), 데이터 드리븐 설계, 동적 메뉴 시스템 등 게임 개발의 핵심 아키텍처 패턴을 실습했습니다.

| 항목 | 내용 |
|------|------|
| **학습 기간** | 2024.11 (2주) |
| **엔진** | GameMaker Studio 2 (v2024.8.1) |
| **언어** | GML (GameMaker Language) |
| **학습 채널** | [Discord 스터디 방](https://discord.gg/GMvQFJDh3H) |

## 핵심 학습 내용

### 1. FSM (유한 상태 기계) 기반 전투 흐름

```
┌─────────────────────────────────────────────────────────────────┐
│                      Battle Flow (FSM)                          │
├─────────────────────────────────────────────────────────────────┤
│  ┌──────────────┐     ┌──────────────┐     ┌──────────────┐    │
│  │ SelectAction │ ──▶ │ PerformAction│ ──▶ │ VictoryCheck │    │
│  │   (입력/AI)  │     │  (애니/효과) │     │  (승패판정)  │    │
│  └──────────────┘     └──────────────┘     └──────┬───────┘    │
│         ▲                                         │            │
│         │         ┌──────────────┐                │            │
│         └──────── │TurnProgression│ ◀────────────┘            │
│                   │  (턴 순환)    │                            │
│                   └──────────────┘                             │
└─────────────────────────────────────────────────────────────────┘
```

**구현 코드 ([oBattle/Create_0.gml](objects/oBattle/Create_0.gml))**

```gml
// 상태 함수 정의
function BattleStateSelectAction() { ... }
function battleStatePerfromAction() { ... }
function battleStateVictoryCheck() { ... }
function battleStateTurnProgression() { ... }
function battleEnd() { ... }

// 현재 상태 (함수 포인터)
battleState = BattleStateSelectAction;
```

**Step 이벤트에서 단순 호출 ([oBattle/Step_0.gml](objects/oBattle/Step_0.gml))**

```gml
battleState();  // 현재 상태 함수 실행
```

### 2. 데이터 드리븐 액션 시스템

모든 스킬과 아이템을 struct + 함수 포인터로 정의하여, 새로운 액션 추가 시 데이터만 수정하면 됩니다.

**액션 라이브러리 ([scripts/GameData/GameData.gml](scripts/GameData/GameData.gml))**

```gml
global.actionLibrary = {
    attack: {
        name: "Normal Attack",
        description: "{0} attack!",
        subMenu: "Attack",
        targetRequired: true,
        targetEnemyByDefault: true,
        targetAll: MODE.NEVER,
        userAnimation: "attack",
        effectSprite: sAttackBonk,
        effectOnTarget: MODE.ALWAYS,
        func: function(_user, _target) {
            var _damage = ceil(_user.strength + random_range(-_user.strength*0.25, _user.strength*0.25));
            BattleChangeHP(_target[0], -_damage, 0);
        }
    },
    iec: {
        name: "Ice Spell",
        mpCost: 4,
        targetAll: MODE.VARIES,  // 단일/전체 선택 가능
        func: function(_user, _target) {
            for(var i = 0; i < array_length(_target); i++) {
                var _damage = irandom_range(10, 15);
                if(array_length(_target) > 1) _damage = ceil(_damage * 0.75);  // AOE 페널티
                BattleChangeHP(_target[i], -_damage, 0);
            }
            BattleChangeMP(_user, -mpCost);
        }
    },
    // ... 추가 스킬
}
```

**적 AI 스크립트**

```gml
global.enemies = {
    slimeG: {
        name: "Slime",
        hp: 10, hpMax: 30,
        strength: 5,
        sprites: { idle: sSlime, attack: sSlimeAttack },
        actions: [global.actionLibrary.attack],
        xpValue: 15,
        AIscript: function() {
            var _action = actions[0];
            var _possibleTarget = array_filter(oBattle.partyUnits, function(_unit, _index) {
                return (_unit.hp > 0);
            });
            var _target = _possibleTarget[irandom(array_length(_possibleTarget) - 1)];
            return [_action, _target];
        }
    }
}
```

### 3. 동적 메뉴 시스템

유닛의 액션 목록에서 자동으로 메뉴를 생성하는 시스템입니다.

**메뉴 생성 ([scripts/MenuFunction/MenuFunction.gml](scripts/MenuFunction/MenuFunction.gml))**

```gml
function Menu(_x, _y, _options, _description = -1, _width = undefined, _height = undefined) {
    with(instance_create_depth(_x, _y, -99999, oMenu)) {
        options = _options;
        // 자동 너비 계산
        if(_width == undefined) {
            width = 1;
            for(var i = 0; i < _optionCount; i++) {
                width = max(width, string_width(_options[i][0]));
            }
        }
        // 스크롤 처리
        if(heightLine * _optionCount > _height) {
            scrolling = true;
            visibleOptionsMax = (_height - ymargin * 2) div heightLine;
        }
    }
}

function SubMenu(_options) {
    optionsAbove[subMenuLevel] = options;  // 이전 메뉴 스택에 저장
    subMenuLevel++;
    options = _options;
    hover = 0;
}
```

### 4. 타겟팅 시스템

단일/전체 대상 전환, 아군/적군 전환을 지원하는 커서 시스템입니다.

**커서 구조체 ([oBattle/Create_0.gml](objects/oBattle/Create_0.gml))**

```gml
cursor = {
    activeUser: noone,
    activeTarget: noone,
    activeAction: -1,
    targetSide: -1,
    targetIndex: 0,
    targetAll: false,
    confirmDelay: 0,
    active: false
};
```

**타겟 전환 로직 ([oBattle/Step_0.gml](objects/oBattle/Step_0.gml))**

```gml
if(cursor.active) {
    with(cursor) {
        // 좌우 키로 아군/적군 전환
        if(_moveH == -1) targetSide = oBattle.partyUnits;
        if(_moveH == 1) targetSide = oBattle.enemyUnits;

        // 상하 키로 대상 순환
        if(targetAll == false) {
            if(_moveV == 1) targetIndex++;
            if(_moveV == -1) targetIndex--;
            // 인덱스 래핑
            var _targets = array_length(targetSide);
            if(targetIndex < 0) targetIndex = _targets - 1;
            if(targetIndex > _targets - 1) targetIndex = 0;
        }

        // Shift로 단일/전체 토글
        if(activeAction.targetAll == MODE.VARIES && _keyToggle) {
            targetAll = !targetAll;
        }
    }
}
```

## 프로젝트 구조

```
Trpg_tuto/
├── scripts/
│   ├── GameData/           # 데이터 드리븐 액션/캐릭터 정의
│   │   └── GameData.gml
│   ├── BattleFunction/     # 전투 유틸리티 함수
│   │   └── BattleFunction.gml
│   ├── MenuFunction/       # 동적 메뉴 시스템
│   │   └── MenuFunction.gml
│   └── Init/               # 초기화
│       └── Init.gml
│
└── objects/
    ├── oBattle/            # 전투 FSM 컨트롤러
    │   ├── Create_0.gml    # 상태 함수 정의, 유닛 생성
    │   ├── Step_0.gml      # 상태 실행, 커서 입력
    │   └── Draw_0.gml      # UI 렌더링
    ├── oBattleUnit/        # 전투 유닛 베이스
    ├── oBattleUnitPC/      # 플레이어 유닛
    ├── oBattleUnitEnemy/   # 적 유닛
    ├── oBattleEffect/      # 이펙트 재생
    ├── oBattleFloatingText/# 데미지 텍스트
    ├── oMenu/              # 메뉴 UI
    ├── oPlayer/            # 필드 플레이어
    ├── oSlime/             # 적 인카운터 트리거
    └── oCamera/            # 카메라 관리
```

## 학습 성과

| 패턴 | 학습 내용 | 적용 |
|------|----------|------|
| **FSM** | 함수 포인터로 상태 전환, Step에서 단순 호출 | Terravade 인벤토리 상태 관리에 적용 |
| **Data-Driven** | struct + closure로 행동 정의, 코드/데이터 분리 | Terravade JSON 레시피 시스템에 적용 |
| **Dynamic UI** | 데이터 기반 메뉴 자동 생성, 서브메뉴 스택 | 범용적 UI 설계 패턴 이해 |
| **Turn System** | 턴 순서 셔플, 유닛 상태 체크, 승패 판정 | RPG 전투 흐름 이해 |

## 참고 자료

- 튜토리얼 기반 학습 프로젝트입니다
- [GameMaker Studio 2 공식 문서](https://manual.gamemaker.io/)
- [Discord 스터디 방](https://discord.gg/GMvQFJDh3H)

---

*이 프로젝트는 포트폴리오 스냅샷입니다. FSM 패턴과 데이터 드리븐 설계는 이후 [Terravade](https://github.com/Nyancode1/terravade-portfolio-snapshot) 프로젝트의 인벤토리/제작 시스템에 적용되었습니다.*

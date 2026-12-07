# 저장된 자료, 업데이트 및 유지 보수

관련 상품
1. 2번 출구 WTF/SavedVariables 데이터를 복사하면 복원 지점을 원합니다. 3. ZIP에서 실제 addon 폴더와 일치하는 Interface/AddOns 폴더를 대체하십시오. 4. 클라이언트를 시작하고, addOns 목록을 확인하고 /mcr status로 버전을 확인합니다. 실수로 배열 AddOns/ElvUI_CarboniteRevisited/ElvUI_CarboniteRevisited를 피하십시오.

왜 PRESERVED인가?
계정 수준 SavedVariables 이름은 MCRLegacyData, MCRCombatOpts, MCRMapOpts 및 MCRGatherDB입니다. 문자 레벨 이름은 MCRCharacterData와 MCRPunkAttackers입니다. 하나의 파일에는 여러 변수가 포함될 수 있습니다. 모든 변수 이름은 별도의 파일명이 아닙니다. Active punk 관측은 짧은 라이브; 저장된 공격자 persist. 수동 펑크 노트는 공격자 역사에서 분리됩니다. 선택한 공격자는 일반 설정 재설정이 아닙니다.

왜 CLIENT를 닫습니까?
클라이언트는 종료하고 수동 SavedVariables 편집을 덮을 수 있을 때 그것의 in-memory 국가를 저장합니다 그것을 달리고. 파일 업데이트 및 클라이언트가 닫히는 개인 데이터를 복원. 인터페이스를 통해 정규 설정 변경을 확인합니다.

재설정 및 연구
도구 및 유지 보수 초기 작업 만 자신의 범위를 이해할 때. 잘못된 창을 위해, 자물쇠, 위치, 크기 및 가늠자를 첫째로 검사하십시오. 전체 WTF 디렉토리를 삭제하는 것은 일반 수리가 아닙니다. 이전 코드를 제거하는 것은 자동 오래된 개인 데이터를 복원하지 않습니다; 그에 대한 백업을 사용합니다. Revisited와 오래된 전체 탄소 런타임을 결합하지 마십시오.

CHARACTER LAYOUTS 및 ROLEUISYNC에 대한 자세한 정보
도구 및 유지 보수에서 소스 문자의 realm.character를 선택 한 다음 가져 오기 창 레이아웃을 사용합니다. 확인은 UI를 다시로드합니다. Window/list/toolbar 레이아웃은 심연; 퀘스트, 택시, 노드, 사회 및 공격자 역사는 전송되지 않습니다. 나중에 이동은 소스 문자 레이아웃을 변경하지 않습니다.

RUIS 추종자를 위해, 다음 RUIS는 수동 탄산염 수입품을 대체할지도 모릅니다. 구성 된 일반적인 소스 문자와 재능에 대한 인식 템플릿을 캡처합니다. Carbonite 위치 및 Carbonite Revisited 설정 COMMON 모드 사용 일반적인 소스 템플릿. Snapshots는 이제 완전한 복원으로보고 된 상태에 나열되어 있습니다. Punk flags, limits, TTL, 경고 및 HUD 치수가 지원됩니다. 실제 공격자 역사와 개인 데이터는 현지 체류합니다.

Khamadore 탱크 예제에 대한 Mortoize : 재능을 1, RUIS 개요에서 Tank/DPS 템플릿을 잠금 해제합니다. /ruis wa는 모든 명시적으로 저장하고 이전 루트 선택 유지하면서 모든 WA 기하학을 게시합니다. 이것은 마스터 액션, 자동 캡처하지 않습니다; 고정 된 템플릿 블록. 그런 다음 /ruis capture는 탄소를 포함한 나머지 모듈을 저장합니다. persist로 다시로드 또는 로그 아웃. Khamadore 탱크에서 /ruis apply는 요청시 다시로드합니다. WA 트리거, 스크립트 및 로드 규칙은 변경되지 않습니다. 변경된 UIDs를 가진 새로운 수입품을 위해, 분리되는 /ruis wa 회복을 사용하십시오; 자동 동기화는 엄격한 UID 일치를 유지합니다.

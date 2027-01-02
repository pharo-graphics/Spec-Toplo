Class {
	#name : #SpToploListAdapterTest,
	#superclass : #SpToploAbstractAdapterTest,
	#instVars : [
		'listPresenter'
	],
	#category : #'Spec-Toplo-Tests-Adapters'
}

{ #category : #'test - building' }
SpToploListAdapterTest >> buildListPresenter [

	listPresenter := SpListPresenter new items: { #a. #b. #c }.
	listPresenter application: application.
	listPresenter open.
	self waitUntilUIRedrawed.
	^ listPresenter
]

{ #category : #'test - building' }
SpToploListAdapterTest >> openListWith: aBlock [
	"Open a list of #a, #b and #c configured by aBlock, in a window where all of them are visible."

	listPresenter := SpListPresenter new items: { #a. #b. #c }.
	aBlock value: listPresenter.
	listPresenter application: application.
	listPresenter asWindow
		initialExtent: 400 @ 300;
		open.
	self waitUntilUIRedrawed
]

{ #category : #tests }
SpToploListAdapterTest >> testAnActionOfThePresenterCanReplaceEnter [

	| activatedItems calls |
	activatedItems := OrderedCollection new.
	calls := 0.
	self openListWith: [ :list |
		list
			whenActivatedDo: [ :selection | activatedItems add: selection selectedItem ];
			addActionWith: [ :action |
				action
					shortcutKey: Character cr asKeyCombination;
					action: [ calls := calls + 1 ] ] ].
	listPresenter selectIndex: 2.
	self waitUntilUIRedrawed.
	listPresenter adapter widget requestFocus.
	listPresenter adapter widget eventSimulator keyPress: KeyboardKey enter.
	self assert: calls equals: 1.
	self assertEmpty: activatedItems
]

{ #category : #tests }
SpToploListAdapterTest >> testChangeTheHeaderTitleOfAnOpenList [

	self buildListPresenter.
	listPresenter headerTitle: 'Title'.
	self waitUntilUIRedrawed.
	self assert: listPresenter adapter headerLabel text asString equals: 'Title'.
	listPresenter headerTitle: 'Other'.
	self waitUntilUIRedrawed.
	self assert: listPresenter adapter headerLabel text asString equals: 'Other'
]

{ #category : #tests }
SpToploListAdapterTest >> testDisplayBackgroundColor [

	self openListWith: [ :list | list displayBackgroundColor: [ :item | item = #b ifTrue: [ Color yellow ] ] ].
	self assert: (listPresenter adapter elementOf: #b) background equals: Color yellow asBlBackground.
	self assert: (listPresenter adapter elementOf: #a) background isTransparent
]

{ #category : #tests }
SpToploListAdapterTest >> testDisplayBlocksThatAnswerNilLeaveTheLookOfTheTheme [

	| attributesOfTheTheme |
	self openListWith: [ :list |  ].
	attributesOfTheTheme := (listPresenter adapter textAttributesOf: #a) asSet.
	self openListWith: [ :list |
		list
			displayColor: [ nil ];
			displayBold: [ nil ];
			displayItalic: [ nil ];
			displayUnderline: [ nil ];
			displayStrikethrough: [ nil ] ].
	self assert: (listPresenter adapter textAttributesOf: #a) asSet equals: attributesOfTheTheme
]

{ #category : #tests }
SpToploListAdapterTest >> testDisplayBold [

	self openListWith: [ :list | list displayBold: [ :item | item = #b ] ].
	self assertCollection: (listPresenter adapter textAttributesOf: #b) includesAll: { BlFontWeightAttribute bold }.
	self denyCollection: (listPresenter adapter textAttributesOf: #a) includesAll: { BlFontWeightAttribute bold }
]

{ #category : #tests }
SpToploListAdapterTest >> testDisplayColor [

	self openListWith: [ :list | list displayColor: [ :item | item = #b ifTrue: [ Color red ] ] ].
	self assert: (backend colorOfTextWith: (listPresenter adapter textAttributesOf: #b)) equals: Color red.
	self deny: (backend colorOfTextWith: (listPresenter adapter textAttributesOf: #a)) equals: Color red
]

{ #category : #tests }
SpToploListAdapterTest >> testDisplayColorReplacesTheColorsOfTheText [

	self openListWith: [ :list |
		list
			display: [ :item |
				item asString asText
					addAttribute: (TextColor color: Color red);
					yourself ];
			displayColor: [ :item | item = #b ifTrue: [ Color blue ] ] ].
	self assert: (backend colorOfTextWith: (listPresenter adapter textAttributesOf: #b)) equals: Color blue
]

{ #category : #tests }
SpToploListAdapterTest >> testDisplayItalic [

	self openListWith: [ :list | list displayItalic: [ :item | item = #b ] ].
	self assertCollection: (listPresenter adapter textAttributesOf: #b) includesAll: { BlFontEmphasisAttribute italic }.
	self denyCollection: (listPresenter adapter textAttributesOf: #a) includesAll: { BlFontEmphasisAttribute italic }
]

{ #category : #tests }
SpToploListAdapterTest >> testDisplayUnderlineAndStrikethrough [

	self openListWith: [ :list |
		list
			displayUnderline: [ :item | item ~= #a ];
			displayStrikethrough: [ :item | item = #c ] ].
	self denyCollection: (listPresenter adapter textAttributesOf: #a) includesAll: { BlTextDecorationAttribute new underline }.
	self assertCollection: (listPresenter adapter textAttributesOf: #b) includesAll: { BlTextDecorationAttribute new underline }.
	self assertCollection: (listPresenter adapter textAttributesOf: #c) includesAll: { (BlTextDecorationAttribute new
		 underline;
		 lineThrough;
		 yourself) }
]

{ #category : #tests }
SpToploListAdapterTest >> testDoubleClickActivatesOnlyOnceInSingleClickActivationMode [

	| activatedItems |
	activatedItems := OrderedCollection new.
	self openListWith: [ :list |
		list
			activateOnSingleClick;
			whenActivatedDo: [ :selection | activatedItems add: selection selectedItem ] ].
	listPresenter adapter firstRowNode eventSimulator doubleClick.
	self waitUntilUIRedrawed.
	self assert: activatedItems asArray equals: #( #a )
]

{ #category : #tests }
SpToploListAdapterTest >> testEnableDragOnAnOpenList [

	self buildListPresenter.
	listPresenter selectIndex: 2.
	self waitUntilUIRedrawed.
	listPresenter dragEnabled: true.
	self waitUntilUIRedrawed.
	self assert: listPresenter selectedItem equals: #b.
	listPresenter adapter widget nodes first eventSimulator
		mouseDown;
		mouseMoveBy: 0 @ 20.
	self assert: listPresenter adapter widgetSpace mouseProcessor isDragging
]

{ #category : #tests }
SpToploListAdapterTest >> testEnterActivatesTheSelectedRow [

	| activatedItems |
	activatedItems := OrderedCollection new.
	self openListWith: [ :list | list whenActivatedDo: [ :selection | activatedItems add: selection selectedItem ] ].
	listPresenter adapter widget requestFocus.
	listPresenter adapter widget eventSimulator keyPress: KeyboardKey enter.
	self assertEmpty: activatedItems.
	listPresenter selectIndex: 2.
	self waitUntilUIRedrawed.
	listPresenter adapter widget eventSimulator keyPress: KeyboardKey enter.
	self assert: activatedItems asArray equals: #( #b )
]

{ #category : #tests }
SpToploListAdapterTest >> testHeaderTitleIsAboveTheItems [

	listPresenter := SpListPresenter new
		                 items: { #a. #b. #c };
		                 headerTitle: 'Title';
		                 yourself.
	listPresenter application: application.
	listPresenter open.
	self waitUntilUIRedrawed.
	self assert: listPresenter adapter headerLabel boundsInSpace bottom <= listPresenter adapter widget nodes first boundsInSpace top
]

{ #category : #tests }
SpToploListAdapterTest >> testHideHeaderTitle [

	self buildListPresenter.
	listPresenter headerTitle: 'Title'.
	self waitUntilUIRedrawed.
	listPresenter hideHeaderTitle.
	self waitUntilUIRedrawed.
	self assert: listPresenter adapter headerLabel isNil
]

{ #category : #tests }
SpToploListAdapterTest >> testListThatDoesNotExpandScrolls [
	"The three items are smaller than the height of the list, the hundred ones are higher."

	#( 3 100 ) do: [ :numberOfItems |
		| presenter list |
		presenter := SpPresenter newApplication: application.
		list := presenter newList
			        items: (1 to: numberOfItems) asArray;
			        headerTitle: 'Numbers';
			        yourself.
		presenter layout: (SpBoxLayout newTopToBottom
			 add: list expand: false;
			 yourself).
		presenter open.
		self waitUntilUIRedrawed.
		self assert: list adapter widget height equals: 125.

		list selectIndex: numberOfItems scrollToSelection: true.
		self waitUntilUIRedrawed.
		self assert: (list adapter elementOf: numberOfItems) boundsInSpace bottom <= list adapter widget boundsInSpace bottom ]
]

{ #category : #tests }
SpToploListAdapterTest >> testProgrammaticSelectionNotifiesOnce [

	| changes |
	self buildListPresenter.
	changes := 0.
	listPresenter whenSelectionChangedDo: [ changes := changes + 1 ].
	listPresenter selectIndex: 2.
	self waitUntilUIRedrawed.
	self assert: listPresenter selectedIndex equals: 2.
	self
		assert: listPresenter adapter widget selecter selectedIndexes
		equals: #( 2 ).
	self assert: changes equals: 1
]

{ #category : #tests }
SpToploListAdapterTest >> testReplacingTheCollectionOfTheModelKeepsTheSelectedRow [

	self buildListPresenter.
	listPresenter selectIndex: 2.
	self waitUntilUIRedrawed.
	listPresenter model collection: #( d e f g ).
	self waitUntilUIRedrawed.
	self assert: listPresenter selectedItem equals: #e.
	self assert: listPresenter adapter selectedIndexes asArray equals: #( 2 )
]

{ #category : #tests }
SpToploListAdapterTest >> testReplacingTheItemsByFewerOnesShowsTheLastOnes [

	self openListWith: [ :list | list items: (1 to: 500) asArray ].
	listPresenter verticalAlignment desiredVisibleRow: 300.
	self waitUntilUIRedrawed.
	listPresenter items: (1 to: 50) asArray.
	self waitUntilUIRedrawed.
	self assert: listPresenter verticalAlignment lastVisibleRowIndex equals: 50.
	listPresenter items: #(  ).
	self waitUntilUIRedrawed.
	self assertEmpty: listPresenter adapter widget dataAccessor asArray
]

{ #category : #tests }
SpToploListAdapterTest >> testReplacingTheItemsKeepsTheScroll [

	| alignment firstVisibleRow |
	self openListWith: [ :list | list items: (1 to: 500) asArray ].
	alignment := listPresenter verticalAlignment.
	alignment desiredVisibleRow: 300.
	self waitUntilUIRedrawed.
	firstVisibleRow := alignment firstVisibleRowIndex.
	listPresenter items: (1001 to: 1450) asArray.
	self waitUntilUIRedrawed.
	self assert: listPresenter adapter widget dataAccessor asArray equals: (1001 to: 1450) asArray.
	self assert: alignment firstVisibleRowIndex equals: firstVisibleRow.
	self assert: (listPresenter adapter elementOf: 1000 + firstVisibleRow) isNotNil
]

{ #category : #tests }
SpToploListAdapterTest >> testRightClickOnADisabledListKeepsTheSelection [

	self openListWith: [ :list |
		list
			enabled: false;
			contextMenu: [ list newMenu ] ].
	listPresenter selectIndex: 1.
	self waitUntilUIRedrawed.
	(listPresenter adapter elementOf: #c) eventSimulator secondaryClick.
	self assert: listPresenter selectedItem equals: #a
]

{ #category : #tests }
SpToploListAdapterTest >> testRightClickOnARowThatIsNotSelectedSelectsItBeforeTheMenu [

	| selectedItems |
	self openListWith: [ :list |
		list contextMenu: [
			selectedItems := list selection selectedItems asArray.
			list newMenu ] ].
	listPresenter selectIndex: 1.
	self waitUntilUIRedrawed.
	(listPresenter adapter elementOf: #c) eventSimulator secondaryClick.
	self assert: selectedItems equals: { #c }.
	self waitUntilUIRedrawed.
	self assert: listPresenter adapter selectedIndexes asArray equals: #( 3 )
]

{ #category : #tests }
SpToploListAdapterTest >> testRightClickOnASelectedRowKeepsTheSelection [

	| selectedItems |
	self openListWith: [ :list |
		list
			beMultipleSelection;
			contextMenu: [
				selectedItems := list selection selectedItems asArray.
				list newMenu ] ].
	listPresenter selection selectIndexes: #( 1 3 ).
	self waitUntilUIRedrawed.
	(listPresenter adapter elementOf: #c) eventSimulator secondaryClick.
	self assert: selectedItems equals: { #a. #c }
]

{ #category : #tests }
SpToploListAdapterTest >> testSelectAfterChangingTheItemsInTheSameFrame [
	"This is what happens in the action of a button or of any other event."

	| selectedItems |
	self buildListPresenter.
	listPresenter selectFirst.
	self waitUntilUIRedrawed.
	selectedItems := OrderedCollection new.
	listPresenter whenSelectedItemChangedDo: [ :item | selectedItems add: item ].
	listPresenter adapter widgetSpace deferAndSettle: [
		listPresenter
			items: #( #b #c );
			selectFirst ].
	self assert: listPresenter selectedItem equals: #b.
	self assert: listPresenter adapter widget selecter selectedIndexes equals: #( 1 ).
	self assert: selectedItems asArray equals: #( nil #b )
]

{ #category : #tests }
SpToploListAdapterTest >> testSelectAfterChangingTheSelectionModeOfAnOpenList [

	self buildListPresenter.
	listPresenter beMultipleSelection.
	self waitUntilUIRedrawed.
	listPresenter adapter firstRowNode eventSimulator click.
	self waitUntilUIRedrawed.
	self assert: listPresenter selectedItems asArray equals: #( #a ).
	self assert: listPresenter adapter selectedIndexes asArray equals: #( 1 )
]

{ #category : #tests }
SpToploListAdapterTest >> testSelectAfterReplacingTheItemsDoesNotActivateTheRow [

	| activatedItems |
	activatedItems := OrderedCollection new.
	self openListWith: [ :list |
		list
			activateOnSingleClick;
			whenActivatedDo: [ :selection | activatedItems add: selection selectedItem ] ].
	listPresenter selectIndex: 2.
	self waitUntilUIRedrawed.
	listPresenter adapter widgetSpace deferAndSettle: [
		listPresenter model collection: { #d. #e. #f }.
		listPresenter selectIndex: 2 ].
	self assert: listPresenter selectedItem equals: #e.
	self assertEmpty: activatedItems
]

{ #category : #tests }
SpToploListAdapterTest >> testSelectInTheWidgetAndInThePresenterInTheSameFrame [
	"The widget and the presenter must not exchange their selections endlessly."

	self buildListPresenter.
	listPresenter adapter widgetSpace deferAndSettle: [
		listPresenter adapter widget selecter selectOnlyIndex: 3.
		listPresenter selectIndex: 2 ].
	self assert: listPresenter selectedItem equals: #b.
	self assert: listPresenter adapter widget selecter selectedIndexes equals: #( 2 )
]

{ #category : #tests }
SpToploListAdapterTest >> testShowContextMenuKeepsTheSelection [

	| selectedItems |
	self openListWith: [ :list |
		list contextMenu: [
			selectedItems := list selection selectedItems asArray.
			list newMenu ] ].
	#( 1 3 ) do: [ :index |
		listPresenter selectIndex: index.
		self waitUntilUIRedrawed.
		listPresenter showContextMenu.
		self assert: selectedItems equals: { (listPresenter itemAt: index) } ]
]

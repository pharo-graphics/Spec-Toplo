Class {
	#name : #SpToploTreeAdapterTest,
	#superclass : #SpToploAbstractAdapterTest,
	#instVars : [
		'treePresenter',
		'treeTablePresenter'
	],
	#category : #'Spec-Toplo-Tests-Adapters'
}

{ #category : #private }
SpToploTreeAdapterTest >> activatedItemsOf: aTreePresenter [
	"Answer a collection that receives the items that the tree activates with a single click."

	| activatedItems |
	activatedItems := OrderedCollection new.
	aTreePresenter
		activateOnSingleClick;
		whenActivatedDo: [ :selection | activatedItems add: selection selectedItem ].
	^ activatedItems
]

{ #category : #'test - building' }
SpToploTreeAdapterTest >> buildTreePresenter [

	treePresenter := SpTreePresenter new
		                 roots: { #rootA. #rootB };
		                 children: [ :item | #(  ) ].
	treePresenter application: application.
	^ treePresenter build
]

{ #category : #'test - building' }
SpToploTreeAdapterTest >> buildTreeTablePresenter [

	| column |
	column := SpStringTableColumn new
		          title: 'Name';
		          yourself.

	treeTablePresenter := SpTreeTablePresenter new
		                      roots: { #rootA. #rootB };
		                      children: [ :item | #(  ) ];
		                      addColumn: column.
	treeTablePresenter application: application.
	^ treeTablePresenter build
]

{ #category : #'test - building' }
SpToploTreeAdapterTest >> openTreePresenter [
	"Open a tree whose roots have children, in a window where all of them are visible."

	treePresenter := SpTreePresenter new
		                 roots: #( 10 20 30 );
		                 children: [ :item |
			                 item \\ 10 = 0
				                 ifTrue: [
					                 {
						                 (item + 1).
						                 (item + 2) } ]
				                 ifFalse: [ #(  ) ] ];
		                 yourself.
	treePresenter application: application.
	treePresenter open.
	self waitUntilUIRedrawed
]

{ #category : #'test - building' }
SpToploTreeAdapterTest >> openTreeTablePresenter [

	treeTablePresenter := SpTreeTablePresenter new
		                      roots: #( 10 20 30 );
		                      children: [ :item |
			                      item \\ 10 = 0
				                      ifTrue: [
					                      {
						                      (item + 1).
						                      (item + 2) } ]
				                      ifFalse: [ #(  ) ] ];
		                      addColumn: (SpStringTableColumn title: 'Name' evaluated: [ :item | item asString ]);
		                      yourself.
	treeTablePresenter application: application.
	treeTablePresenter open.
	self waitUntilUIRedrawed
]

{ #category : #tests }
SpToploTreeAdapterTest >> testChangeTheColumnsOfAnOpenTreeTable [

	self openTreeTablePresenter.
	treeTablePresenter expandPath: #( 1 ).
	treeTablePresenter adapter widgetSpace deferAndSettle: [
		treeTablePresenter
			addColumn: (SpStringTableColumn title: 'Half' evaluated: [ :item | item / 2 ]);
			hideColumnHeaders ].
	self assert: treeTablePresenter adapter columnCount equals: 2.
	self deny: treeTablePresenter adapter hasHeader.
	self assert: (treeTablePresenter isExpanded: #( 1 ))
]

{ #category : #tests }
SpToploTreeAdapterTest >> testClicksActivateARowOnlyOnceInSingleClickActivationMode [

	| activatedItems |
	self openTreePresenter.
	activatedItems := self activatedItemsOf: treePresenter.
	(treePresenter adapter elementOf: 20) eventSimulator click.
	self waitUntilUIRedrawed.
	self assert: activatedItems asArray equals: #( 20 ).
	(treePresenter adapter elementOf: 30) eventSimulator doubleClick.
	self waitUntilUIRedrawed.
	self assert: activatedItems asArray equals: #( 20 30 )
]

{ #category : #tests }
SpToploTreeAdapterTest >> testCollapsePathOfTreeTable [

	self openTreeTablePresenter.
	treeTablePresenter expandAll.
	treeTablePresenter collapsePath: #( 1 ).
	self deny: (treeTablePresenter isExpanded: #( 1 )).
	self assert: (treeTablePresenter isExpanded: #( 2 ))
]

{ #category : #tests }
SpToploTreeAdapterTest >> testColumnOfATreeTableThatDoesNotExpandShowsTheChildren [

	| headerCells container |
	treeTablePresenter := SpTreeTablePresenter new
		                      application: application;
		                      addColumn: (SpStringTableColumn title: 'A title longer than the numbers' evaluated: [ :number | number asString ]) beNotExpandable;
		                      addColumn: (SpStringTableColumn title: 'Comment' evaluated: [ :number | number asString ]);
		                      roots: #( 1 2 );
		                      children: [ :number |
			                      number < 1000
				                      ifTrue: [ { (number * 1000) } ]
				                      ifFalse: [ #(  ) ] ];
		                      yourself.
	treeTablePresenter open.
	self waitUntilUIRedrawed.
	treeTablePresenter adapter widgetSpace deferAndSettle: [ treeTablePresenter expandPath: #( 1 ) ].
	headerCells := treeTablePresenter adapter widget header cellContainers.
	self assert: headerCells first width < headerCells second width.
	container := (treeTablePresenter adapter widget list nodes detect: [ :node | node holder dataItem = 1000 ]) cellContainers first.
	self assert: container width equals: container cell width + container padding width.
	self assert: container width < headerCells first width
]

{ #category : #tests }
SpToploTreeAdapterTest >> testDisplayColorAndBold [

	| rootA rootB |
	treePresenter := SpTreePresenter new
		                 roots: { #rootA. #rootB };
		                 children: [ :item | #(  ) ];
		                 displayColor: [ :item | item = #rootB ifTrue: [ Color red ] ];
		                 displayBold: [ :item | item = #rootB ];
		                 yourself.
	treePresenter application: application.
	treePresenter open.
	self waitUntilUIRedrawed.
	rootA := treePresenter adapter textAttributesOf: #rootA.
	rootB := treePresenter adapter textAttributesOf: #rootB.
	self deny: (backend colorOfTextWith: rootA) equals: Color red.
	self denyCollection: rootA includesAny: { BlFontWeightAttribute bold }.
	self assert: (backend colorOfTextWith: rootB) equals: Color red.
	self assertCollection: rootB includesAll: { BlFontWeightAttribute bold }
]

{ #category : #tests }
SpToploTreeAdapterTest >> testDoubleClickActivatesTheRowOfATreeTable [

	| activatedItems |
	self openTreeTablePresenter.
	activatedItems := OrderedCollection new.
	treeTablePresenter whenActivatedDo: [ :selection | activatedItems add: selection selectedItem ].
	treeTablePresenter adapter treeWidget nodes second eventSimulator doubleClick.
	self waitUntilUIRedrawed.
	self assert: activatedItems asArray equals: #( 20 )
]

{ #category : #tests }
SpToploTreeAdapterTest >> testEnterActivatesTheSelectedRow [

	self openTreePresenter.
	self openTreeTablePresenter.
	{
		treePresenter.
		treeTablePresenter } do: [ :presenter |
			| activatedItems |
			activatedItems := OrderedCollection new.
			presenter whenActivatedDo: [ :selection | activatedItems add: selection selectedItem ].
			presenter adapter treeWidget requestFocus.
			presenter adapter widget eventSimulator keyPress: KeyboardKey enter.
			self assertEmpty: activatedItems.
			presenter selectPath: #( 2 ).
			self waitUntilUIRedrawed.
			presenter adapter widget eventSimulator keyPress: KeyboardKey enter.
			self assert: activatedItems asArray equals: #( 20 ) ]
]

{ #category : #tests }
SpToploTreeAdapterTest >> testExpandARowOfATreeTableNotifiesThePresenter [

	| changes |
	self openTreeTablePresenter.
	changes := OrderedCollection new.
	treeTablePresenter whenExpandChangedDo: [ :change | changes add: change item -> change expanded ].
	treeTablePresenter adapter expandRowAt: 2.
	treeTablePresenter collapsePath: #( 2 ).
	self assert: changes asArray equals: {
		(20 -> true).
		(20 -> false) }
]

{ #category : #tests }
SpToploTreeAdapterTest >> testExpandAllNotifiesEachItem [

	| items |
	self openTreePresenter.
	treePresenter children: [ :item |
		item < 1000
			ifTrue: [ { (item * 10) } ]
			ifFalse: [ #(  ) ] ].
	self waitUntilUIRedrawed.
	items := OrderedCollection new.
	treePresenter whenExpandChangedDo: [ :change | items add: change item ].
	treePresenter expandAll.
	self assert: items asArray equals: #( 10 100 1000 20 200 2000 30 300 3000 )
]

{ #category : #tests }
SpToploTreeAdapterTest >> testExpandAnEmptyPath [

	self openTreePresenter.
	treePresenter expandPath: #(  ).
	#( 1 2 3 ) do: [ :index | self deny: (treePresenter isExpanded: { index }) ]
]

{ #category : #tests }
SpToploTreeAdapterTest >> testExpandThenCollapsePathsNotifiesOnceForEach [

	| changes paths |
	self openTreePresenter.
	changes := OrderedCollection new.
	treePresenter whenExpandChangedDo: [ :change | changes add: change expanded -> change items asArray ].
	paths := #( #( 1 ) #( 3 ) ).
	treePresenter expandPaths: paths.
	paths do: [ :path | self assert: (treePresenter isExpanded: path) ].
	treePresenter collapsePaths: paths.
	paths do: [ :path | self deny: (treePresenter isExpanded: path) ].
	self assert: changes asArray equals: {
		(true -> #( 10 30 )).
		(false -> #( 10 30 )) }
]

{ #category : #tests }
SpToploTreeAdapterTest >> testIsExpandedDoesNotExpandTheParents [

	self openTreePresenter.
	self deny: (treePresenter isExpanded: #( 1 1 )).
	self deny: (treePresenter isExpanded: #( 1 ))
]

{ #category : #tests }
SpToploTreeAdapterTest >> testItemAtPathDoesNotExpandTheParents [

	self openTreePresenter.
	self assert: (treePresenter itemAtPath: #( 2 1 )) equals: 21.
	self deny: (treePresenter isExpanded: #( 2 ))
]

{ #category : #tests }
SpToploTreeAdapterTest >> testItemAtPathFollowsTheOrderOfASortedTreeTable [

	| table |
	self openTreeTablePresenter.
	table := treeTablePresenter adapter widget.
	table dispatchEvent: (ToTableColumnSortRequestEvent column: (table columns first
		  sortOrder: #descending;
		  yourself)).
	self waitUntilUIRedrawed.
	self assert: (treeTablePresenter itemAtPath: #( 1 2 )) equals: 32
]

{ #category : #tests }
SpToploTreeAdapterTest >> testRightClickOnARowThatIsNotSelectedSelectsItBeforeTheMenu [

	| selectedItems |
	self openTreePresenter.
	treePresenter contextMenu: [
		selectedItems := treePresenter selection selectedItems asArray.
		treePresenter newMenu ].
	treePresenter expandPath: #( 1 ).
	treePresenter selectPath: #( 1 ).
	self waitUntilUIRedrawed.
	(treePresenter adapter elementOf: 12) eventSimulator secondaryClick.
	self assert: selectedItems equals: #( 12 ).
	self assert: treePresenter selection selectedPath equals: #( 1 2 )
]

{ #category : #tests }
SpToploTreeAdapterTest >> testScrollToTheSelection [

	| visibleRows |
	self openTreePresenter.
	treePresenter
		roots: (10 to: 1000 by: 10);
		expandPath: #( 1 ).
	treePresenter selectPath: #( 50 ) scrollToSelection: true.
	self waitUntilUIRedrawed.
	visibleRows := treePresenter verticalAlignment firstVisibleRowIndex to: treePresenter verticalAlignment lastVisibleRowIndex.
	self assertCollection: visibleRows includesAll: #( 52 ).
	self denyCollection: visibleRows includesAny: #( 1 )
]

{ #category : #tests }
SpToploTreeAdapterTest >> testSelectAChildAfterChangingTheRootsInTheSameFrame [

	self openTreePresenter.
	treePresenter adapter widgetSpace deferAndSettle: [
		treePresenter
			roots: #( 20 30 );
			selectPath: #( 2 1 ) ].
	self assert: treePresenter selectedItem equals: 31.
	self assert: treePresenter adapter selectedPaths asArray equals: #( #( 2 1 ) )
]

{ #category : #tests }
SpToploTreeAdapterTest >> testSelectAfterChangingTheRootsInTheSameFrame [
	"This is what happens in the action of a button or of any other event."

	self openTreePresenter.
	treePresenter selectPath: #( 1 ).
	self waitUntilUIRedrawed.
	treePresenter adapter widgetSpace deferAndSettle: [
		treePresenter
			roots: #( 20 30 );
			selectPath: #( 1 ) ].
	self assert: treePresenter selectedItem equals: 20.
	self assert: treePresenter adapter selectedPaths asArray equals: #( #( 1 ) )
]

{ #category : #tests }
SpToploTreeAdapterTest >> testSelectAnOrderedCollectionAsPathDoesNotActivateTheRow [

	| activatedItems |
	self openTreePresenter.
	treePresenter beMultipleSelection.
	activatedItems := self activatedItemsOf: treePresenter.
	treePresenter selectPath: (OrderedCollection with: 2).
	self waitUntilUIRedrawed.
	self assert: treePresenter selectedItems asArray equals: #( 20 ).
	self assertEmpty: activatedItems
]

{ #category : #tests }
SpToploTreeAdapterTest >> testSelectFromTheApplicationDoesNotActivateTheRow [

	| activatedItems |
	self openTreePresenter.
	activatedItems := self activatedItemsOf: treePresenter.
	treePresenter selectPath: #( 1 ).
	self waitUntilUIRedrawed.
	treePresenter adapter widgetSpace deferAndSettle: [
		treePresenter
			roots: #( 20 30 );
			selectPath: #( 2 1 ) ].
	self assert: treePresenter selectedItem equals: 31.
	self assertEmpty: activatedItems
]

{ #category : #tests }
SpToploTreeAdapterTest >> testSelectInATreeTableAfterChangingTheRootsInTheSameFrame [

	self openTreeTablePresenter.
	treeTablePresenter selectPath: #( 1 ).
	self waitUntilUIRedrawed.
	treeTablePresenter adapter widgetSpace deferAndSettle: [
		treeTablePresenter
			roots: #( 20 30 );
			selectPath: #( 1 ) ].
	self assert: treeTablePresenter selectedItem equals: 20.
	self assert: treeTablePresenter adapter selectedPaths asArray equals: #( #( 1 ) )
]

{ #category : #tests }
SpToploTreeAdapterTest >> testSelectInTheWidgetAndInThePresenterInTheSameFrame [
	"The widget and the presenter must not exchange their selections endlessly."

	self openTreePresenter.
	treePresenter adapter widgetSpace deferAndSettle: [
		treePresenter adapter widget selecter selectOnlyIndex: 3.
		treePresenter selectPath: #( 2 ) ].
	self assert: treePresenter selectedItem equals: 20.
	self assert: treePresenter adapter selectedPaths asArray equals: #( #( 2 ) )
]

{ #category : #tests }
SpToploTreeAdapterTest >> testSelectInTheWidgetOfATreeTable [

	self openTreeTablePresenter.
	treeTablePresenter adapter treeWidget selecter selectOnlyIndex: 2.
	self waitUntilUIRedrawed.
	self assert: treeTablePresenter selectedItem equals: 20
]

{ #category : #tests }
SpToploTreeAdapterTest >> testSortATreeTableDoesNotActivateTheSelectedRow [

	| activatedItems table |
	self openTreeTablePresenter.
	treeTablePresenter selectPath: #( 1 ).
	self waitUntilUIRedrawed.
	activatedItems := self activatedItemsOf: treeTablePresenter.
	table := treeTablePresenter adapter widget.
	treeTablePresenter adapter widgetSpace deferAndSettle: [
		table dispatchEvent: (ToTableColumnSortRequestEvent column: (table columns first
			  sortOrder: #descending;
			  yourself)) ].
	self assert: treeTablePresenter selection selectedPath equals: #( 3 ).
	self assertEmpty: activatedItems
]

{ #category : #tests }
SpToploTreeAdapterTest >> testSortGivesTheNewPathOfTheSelectionToThePresenter [
	"The item 20 is always in the fourth row, but it moves from the path #( 2 ) to the path #( 4 )."

	| table column |
	self openTreeTablePresenter.
	treeTablePresenter roots: #( 10 20 30 40 50 ).
	self waitUntilUIRedrawed.
	table := treeTablePresenter adapter widget.
	table dataSource first expand.
	treeTablePresenter selectPath: #( 2 ).
	self waitUntilUIRedrawed.
	self assert: table selecter selectedIndex equals: 4.
	column := table columns first.
	column sortOrder: #descending.
	table dispatchEvent: (ToTableColumnSortRequestEvent column: column).
	self waitUntilUIRedrawed.
	self assert: table selecter selectedIndex equals: 4.
	self assert: treeTablePresenter selection selectedPath equals: #( 4 ).
	self assert: treeTablePresenter selectedItem equals: 20
]

{ #category : #tests }
SpToploTreeAdapterTest >> testTheTreesFollowTheVerticalAlignment [

	self openTreePresenter.
	self openTreeTablePresenter.
	{
		treePresenter.
		treeTablePresenter } do: [ :presenter |
			| alignment |
			alignment := presenter verticalAlignment.
			self assert: alignment firstVisibleRowIndex equals: 1.
			presenter roots: (10 to: 1000 by: 10).
			alignment desiredVisibleRow: 50.
			self waitUntilUIRedrawed.
			self assert: alignment lastVisibleRowIndex equals: 50 ]
]

{ #category : #tests }
SpToploTreeAdapterTest >> testTreeCanBeBuiltInMultipleSelectionMode [

	treePresenter := SpTreePresenter new
		                 roots: { #rootA. #rootB };
		                 children: [ :item | #(  ) ];
		                 beMultipleSelection.
	treePresenter application: application.
	treePresenter build.

	self assert:
		treePresenter adapter widget selecter isMultipleSelection
]

{ #category : #tests }
SpToploTreeAdapterTest >> testTreeStartsInSingleSelectionMode [

	self buildTreePresenter.

	self assert: treePresenter adapter widget selecter isSingleSelection
]

{ #category : #tests }
SpToploTreeAdapterTest >> testTreeTableSelectionUpdateReplacesPreviousIndexes [

	| column |
	column := SpStringTableColumn new
		          title: 'Name';
		          yourself.

	treeTablePresenter := SpTreeTablePresenter new
		                      roots: { #rootA. #rootB };
		                      children: [ :item | #(  ) ];
		                      addColumn: column;
		                      beMultipleSelection.
	treeTablePresenter application: application.
	treeTablePresenter build.

	treeTablePresenter selectPaths: {
			#( 1 ).
			#( 2 ) }.
	self
		assert:
		treeTablePresenter adapter treeWidget selecter selectedIndexes
		equals: #( 1 2 ).

	treeTablePresenter selection
		clearSelection;
		selectPaths: { #( 1 ) }.

	self
		assert:
		treeTablePresenter adapter treeWidget selecter selectedIndexes
		equals: #( 1 )
]

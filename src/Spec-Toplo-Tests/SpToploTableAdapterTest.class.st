"
A SpToploTableAdapterTest is a test class for testing the behavior of SpToploTableAdapter
"
Class {
	#name : #SpToploTableAdapterTest,
	#superclass : #SpToploAbstractAdapterTest,
	#instVars : [
		'chooser',
		'tablePresenter'
	],
	#category : #'Spec-Toplo-Tests-Adapters'
}

{ #category : #helpers }
SpToploTableAdapterTest >> assertWholeText: aLabel [
	"Check that there is enough room for the text of aLabel."

	| width |
	width := aLabel width.
	aLabel measureSafely: BlExtentMeasurementSpec unspecified.
	self assert: width equals: aLabel measuredWidth
]

{ #category : #'test - building' }
SpToploTableAdapterTest >> buildChooserPresenter [

	chooser := SpChooserPresenter
		           sourceItems: {
				           SpChooserPresenter.
				           SpFilteringListPresenter }
		           chosenItems: { SpFilteringSelectableListPresenter }
		           displayBlock: #name.
	chooser application: application.
	^ chooser build
]

{ #category : #'test - building' }
SpToploTableAdapterTest >> buildTablePresenter [

	| column |
	column := SpStringTableColumn new
		          title: 'Title';
		          yourself.

	tablePresenter := SpTablePresenter new
		                  items: { #right. #center. #left };
		                  addColumn: column.
	tablePresenter application: application.
	^ tablePresenter build
]

{ #category : #'test - building' }
SpToploTableAdapterTest >> buildThreeColumnTablePresenter [

	| presenter |
	presenter := SpTablePresenter new.
	presenter application: application.
	presenter items: { 'first'. 'second' }.
	presenter addColumn: (SpStringTableColumn new
		 title: 'Repositories';
		 width: 200;
		 yourself).
	presenter addColumn: (SpStringTableColumn new
		 title: 'Status';
		 width: 200;
		 yourself).
	presenter addColumn: (SpStringTableColumn new
		 title: 'Hash';
		 yourself).
	^ presenter
]

{ #category : #'test - building' }
SpToploTableAdapterTest >> clickOnTheLinkOf: anItem [

	(tablePresenter adapter firstLabelOf: anItem) eventSimulator click.
	self waitUntilUIRedrawed
]

{ #category : #helpers }
SpToploTableAdapterTest >> columnWidths [
	"Answer the widths of the columns in the header, after checking that the visible rows have the same ones."

	| widths |
	widths := tablePresenter adapter widget header cellContainers collect: [ :container | container width ].
	tablePresenter adapter widget list nodes do: [ :node | self assert: (node cellContainers collect: [ :container | container width ]) equals: widths ].
	^ widths
]

{ #category : #chooser }
SpToploTableAdapterTest >> dataSourceOfChooserList: aChooserList [

	^ (((aChooserList listPresenter adapter widget childWithId: #singleChild) childAt: 1) childAt: 2) dataSource
]

{ #category : #private }
SpToploTableAdapterTest >> openSortableTableActivatedOnSingleClick [
	"The item #a is selected. Answer a collection that receives the activated items."

	| activatedItems |
	activatedItems := OrderedCollection new.
	self openTableWithColumn: [ :column | column beSortable ].
	tablePresenter
		activateOnSingleClick;
		whenActivatedDo: [ :selection | activatedItems add: selection selectedItem ];
		selectIndex: 1.
	self waitUntilUIRedrawed.
	^ activatedItems
]

{ #category : #'test - building' }
SpToploTableAdapterTest >> openTableOf: aColumn [
	"Open a table of #a, #b and #c whose only column is aColumn."

	tablePresenter := SpTablePresenter new
		                  items: { #a. #b. #c };
		                  addColumn: aColumn;
		                  yourself.
	tablePresenter application: application.
	tablePresenter open.
	self waitUntilUIRedrawed
]

{ #category : #helpers }
SpToploTableAdapterTest >> openTableOf: aCollection withColumns: someColumns [

	tablePresenter := SpTablePresenter new
		                  application: application;
		                  items: aCollection;
		                  yourself.
	someColumns do: [ :column | tablePresenter addColumn: column ].
	tablePresenter open.
	self waitUntilUIRedrawed
]

{ #category : #'test - building' }
SpToploTableAdapterTest >> openTableWithColumn: aBlock [
	"Open a table of #a, #b and #c with one column configured by aBlock."

	| column |
	column := SpStringTableColumn title: 'Name' evaluated: [ :item | item asString ].
	aBlock value: column.
	self openTableOf: column
]

{ #category : #private }
SpToploTableAdapterTest >> sortTable: aSortOrder [

	| table |
	table := tablePresenter adapter widget.
	table dispatchEvent: (ToTableColumnSortRequestEvent column: (table columns first
		  sortOrder: aSortOrder;
		  yourself))
]

{ #category : #helpers }
SpToploTableAdapterTest >> stringColumn: aTitle [

	^ SpStringTableColumn title: aTitle evaluated: [ :item | item asString ]
]

{ #category : #tests }
SpToploTableAdapterTest >> testActionOfALinkColumnReceivesTheItemOfTheRow [

	| clickedItems |
	clickedItems := OrderedCollection new.
	self openTableOf: (SpLinkTableColumn title: 'Name' evaluated: [ :item | item asString ] action: [ :item | clickedItems add: item ]).
	self clickOnTheLinkOf: #b.
	tablePresenter items: { #d. #e }.
	self waitUntilUIRedrawed.
	self clickOnTheLinkOf: #e.
	self assertCollection: clickedItems equals: #( b e ) asOrderedCollection
]

{ #category : #tests }
SpToploTableAdapterTest >> testActionOfALinkColumnWinsOverItsUrl [
	"The block of the url leaves before a browser opens."

	| column clickedItems |
	clickedItems := OrderedCollection new.
	column := SpLinkTableColumn title: 'Name' evaluated: [ :item | item asString ] action: [ :item | clickedItems add: item ].
	self openTableOf: column.
	[ :exit |
		column url: [ :item | exit value ].
		tablePresenter adapter followLinkOf: column for: #b ] valueWithExit.
	self assertCollection: clickedItems equals: #( b ) asOrderedCollection
]

{ #category : #tests }
SpToploTableAdapterTest >> testActionOfALinkColumnWithoutArgument [

	| clicks |
	clicks := 0.
	self openTableOf: (SpLinkTableColumn title: 'Name' evaluated: [ :item | item asString ] action: [ clicks := clicks + 1 ]).
	self clickOnTheLinkOf: #b.
	self assert: clicks equals: 1
]

{ #category : #tests }
SpToploTableAdapterTest >> testAddAColumnToAnOpenTable [

	self openTableWithColumn: [ :column |  ].
	tablePresenter selectIndex: 2.
	self waitUntilUIRedrawed.
	tablePresenter adapter widgetSpace deferAndSettle: [ tablePresenter addColumn: (SpStringTableColumn title: 'Size' evaluated: [ :item | item size ]) ].
	self assert: (tablePresenter adapter columns collect: [ :column | column title ]) asArray equals: #( 'Name' 'Size' ).
	self assert: tablePresenter adapter firstRowNode cells size equals: 2.
	self assert: tablePresenter adapter selectedIndexes asArray equals: #( 2 )
]

{ #category : #tests }
SpToploTableAdapterTest >> testArrowDownSelectsARowWhenTheTableHasTheFocus [

	self openTableWithColumn: [ :column |  ].
	tablePresenter takeKeyboardFocus.
	tablePresenter adapter widget eventSimulator keyPress: KeyboardKey down.
	self assert: tablePresenter selectedItem equals: #a
]

{ #category : #tests }
SpToploTableAdapterTest >> testCheckBoxOfAColumnWithoutActivationBlocks [

	| checkbox |
	self openTableOf: (SpCheckBoxTableColumn title: 'Done' evaluated: [ :item | false ]).
	tablePresenter adapter widget allChildrenBreadthFirstDo: [ :child | child class = ToCheckbox ifTrue: [ checkbox := child ] ].
	checkbox check.
	self assert: checkbox isChecked.
	checkbox uncheck.
	self deny: checkbox isChecked
]

{ #category : #chooser }
SpToploTableAdapterTest >> testChooserSelectAll [

	self buildChooserPresenter.
	self assert: (self dataSourceOfChooserList: chooser targetList) itemCount equals: 1.
	self assert: (self dataSourceOfChooserList: chooser sourceList) itemCount equals: 2.
	chooser sourceList selectItem: SpChooserPresenter.
	chooser sourceList selectItem: SpFilteringListPresenter.
	chooser addSelected.
	self assert: (self dataSourceOfChooserList: chooser sourceList) itemCount equals: 0.
	self assert: (self dataSourceOfChooserList: chooser targetList) itemCount equals: 3
]

{ #category : #chooser }
SpToploTableAdapterTest >> testChooserSelection [

	self buildChooserPresenter.
	self assert: (self dataSourceOfChooserList: chooser targetList) itemCount equals: 1.
	self assert: (self dataSourceOfChooserList: chooser sourceList) itemCount equals: 2.
	chooser sourceList selectItem: SpChooserPresenter.
	chooser addSelected.
	self assert: (self dataSourceOfChooserList: chooser sourceList) itemCount equals: 1.
	self assert: (self dataSourceOfChooserList: chooser targetList) itemCount equals: 2
]

{ #category : #tests }
SpToploTableAdapterTest >> testColumnOfPresentersThatDoesNotExpand [

	tablePresenter := SpColumnViewPresenter new
		                  application: application;
		                  addColumnTitle: 'Name' setup: [ :presenter | presenter newLabel ] bind: [ :label :item | label label: item ];
		                  addColumnTitle: 'Comment' setup: [ :presenter | presenter newLabel ] bind: [ :label :item | label label: item ];
		                  items: #( 'Anna' 'Annabelle' );
		                  yourself.
	tablePresenter columns first beNotExpandable.
	tablePresenter open.
	self waitUntilUIRedrawed.
	self assert: self columnWidths first < self columnWidths second.
	self assertWholeText: (tablePresenter adapter firstLabelOf: 'Annabelle')
]

{ #category : #tests }
SpToploTableAdapterTest >> testColumnOfTextFieldsThatDoesNotExpandKeepsItsShare [
	"A text field has no width of its own."

	tablePresenter := SpColumnViewPresenter new
		                  application: application;
		                  addColumnTitle: 'Name' setup: [ :presenter | presenter newTextInput ] bind: [ :field :item | field text: item ];
		                  addColumnTitle: 'Comment' setup: [ :presenter | presenter newLabel ] bind: [ :label :item | label label: item ];
		                  items: #( 'Anna' 'Annabelle' );
		                  yourself.
	tablePresenter columns first beNotExpandable.
	tablePresenter open.
	self waitUntilUIRedrawed.
	self assert: self columnWidths first equals: self columnWidths second
]

{ #category : #tests }
SpToploTableAdapterTest >> testColumnStateWidthsMatchSpecColumnWidthsAfterSwitchingNotebookPage [

	| notebook firstTable secondTable |
	firstTable := self buildThreeColumnTablePresenter.
	secondTable := self buildThreeColumnTablePresenter.
	notebook := SpNotebookPresenter new.
	notebook application: application.
	notebook addPageTitle: 'First' provider: [ firstTable ].
	notebook addPageTitle: 'Second' provider: [ secondTable ].
	notebook open.
	notebook selectPageIndex: 2.
	notebook adapter widget space settle.
	self assert: (secondTable adapter widget columnStateAt: 1) width equals: 200.
	self assert: (secondTable adapter widget columnStateAt: 2) width equals: 200
]

{ #category : #tests }
SpToploTableAdapterTest >> testColumnThatDoesNotExpandGrowsButDoesNotShrink [

	| items firstWidth secondWidth wideText |
	wideText := 'A much wider text than in the first rows'.
	items := ((1 to: 200) collect: [ :number | number asString ]) asArray.
	items at: 150 put: wideText.
	self openTableOf: items withColumns: {
		(self stringColumn: 'Name').
		(self stringColumn: 'Size') beNotExpandable }.
	firstWidth := self columnWidths second.
	tablePresenter adapter widgetSpace deferAndSettle: [ tablePresenter verticalAlignment desiredVisibleRow: 150 ].
	secondWidth := self columnWidths second.
	self assert: secondWidth > firstWidth.
	self assertWholeText: (tablePresenter adapter firstLabelOf: wideText).
	self assert: self columnWidths sum <= tablePresenter adapter widget width.
	tablePresenter adapter widgetSpace deferAndSettle: [ tablePresenter items: #( 'a' ) ].
	self assert: self columnWidths second equals: secondWidth
]

{ #category : #tests }
SpToploTableAdapterTest >> testColumnThatDoesNotExpandIsAsWideAsItsWidestCell [

	| widths |
	self openTableOf: #( 'Anna' 'Annabelle' ) withColumns: {
		(self stringColumn: 'Name') beNotExpandable.
		(self stringColumn: 'Comment').
		(self stringColumn: 'Place') }.
	widths := self columnWidths.
	self assert: widths first equals: (tablePresenter adapter firstLabelOf: 'Annabelle') width + tablePresenter adapter firstRowNode cellContainers first padding width.
	self assertWholeText: (tablePresenter adapter firstLabelOf: 'Annabelle').
	self assert: widths second > widths first.
	self assert: widths third equals: widths second
]

{ #category : #tests }
SpToploTableAdapterTest >> testColumnThatDoesNotExpandIsFilledByItsBackgroundColor [

	| cells |
	self openTableOf: #( 'Anna' 'Annabelle' ) withColumns: {
		((self stringColumn: 'Name')
			 displayBackgroundColor: [ :item | Color yellow ];
			 beNotExpandable).
		(self stringColumn: 'Comment') }.
	self assert: self columnWidths first < self columnWidths second.
	self assertWholeText: (tablePresenter adapter firstLabelOf: 'Annabelle').
	cells := #( 'Anna' 'Annabelle' ) collect: [ :item | (tablePresenter adapter firstLabelOf: item) parent ].
	self assert: cells first width equals: cells second width
]

{ #category : #tests }
SpToploTableAdapterTest >> testColumnThatDoesNotExpandShowsItsTitle [
	"A title shorter than the cells is never cut, even next to the arrow that sorts the column. A longer title does not count."

	| titles |
	self openTableOf: #( 'Anna' ) withColumns: {
		(self stringColumn: 'Name') beNotExpandable.
		(self stringColumn: 'Number of the pull request') beNotExpandable.
		(self stringColumn: 'Comment') }.
	titles := tablePresenter adapter widget header cellContainers collect: [ :container | container cell firstChild ].
	self assertWholeText: titles first.
	self assert: self columnWidths second < self columnWidths first
]

{ #category : #tests }
SpToploTableAdapterTest >> testColumnWithAWidthThatDoesNotExpandKeepsIt [

	self openTableOf: #( 'A text wider than its column' ) withColumns: {
		((self stringColumn: 'Name')
			 width: 40;
			 beNotExpandable).
		(self stringColumn: 'Comment') }.
	self assert: self columnWidths first equals: 40
]

{ #category : #tests }
SpToploTableAdapterTest >> testColumnsStayVisibleWhenSwitchingNotebookPages [

	| notebook firstTable secondTable headerWidths |
	firstTable := self buildThreeColumnTablePresenter.
	secondTable := self buildThreeColumnTablePresenter.
	notebook := SpNotebookPresenter new.
	notebook application: application.
	notebook addPageTitle: 'First' provider: [ firstTable ].
	notebook addPageTitle: 'Second' provider: [ secondTable ].
	notebook open.
	notebook selectPageIndex: 2.
	notebook adapter widget space settle.
	headerWidths := OrderedCollection new.
	secondTable adapter widget allChildrenBreadthFirstDo: [ :each | each class == ToTableHeaderCell ifTrue: [ headerWidths add: each bounds asRectangle width ] ].
	self assert: headerWidths size equals: 3.
	self assert: (headerWidths allSatisfy: [ :width | width > 20 ])
]

{ #category : #tests }
SpToploTableAdapterTest >> testContextMenuWithActions [

	| group contextMenu |
	self buildTablePresenter.
	group := SpActionGroup new.
	group addActionWith: [ :action |
		action
			name: 'TestCommand';
			action: [ ] ].
	tablePresenter actions: group.

	contextMenu := ToContextMenu new.
	tablePresenter adapter fillContextMenu: contextMenu.

	self assert: contextMenu items size equals: 1.
	self assert: contextMenu items first label text asString equals: 'TestCommand'
]

{ #category : #tests }
SpToploTableAdapterTest >> testContextMenuWithDisabledAction [

	| group contextMenu |
	self buildTablePresenter.
	group := SpActionGroup new.
	group addActionWith: [ :action |
		action
			name: 'DisabledCommand';
			actionEnabled: [ false ];
			action: [ ] ].
	tablePresenter actions: group.

	contextMenu := ToContextMenu new.
	tablePresenter adapter fillContextMenu: contextMenu.

	self assert: contextMenu items size equals: 1.
	self deny: contextMenu items first isEnabled
]

{ #category : #tests }
SpToploTableAdapterTest >> testDisplayBackgroundColorOfAColumn [

	self openTableWithColumn: [ :column | column displayBackgroundColor: [ :item | item = #b ifTrue: [ Color yellow ] ] ].
	self assert: (tablePresenter adapter firstLabelOf: #b) parent background equals: Color yellow asBlBackground.
	self assert: (tablePresenter adapter firstLabelOf: #a) parent background isTransparent
]

{ #category : #tests }
SpToploTableAdapterTest >> testDisplayColorAndBoldOfAColumn [

	| styles decorated other |
	styles := {
		          BlFontWeightAttribute bold.
		          BlFontEmphasisAttribute italic }.
	self openTableWithColumn: [ :column |
		column
			displayColor: [ :item | item = #b ifTrue: [ Color red ] ];
			displayBold: [ :item | item = #b ];
			displayItalic: [ :item | item = #b ] ].
	decorated := (tablePresenter adapter firstLabelOf: #b) text attributesAt: 1.
	other := (tablePresenter adapter firstLabelOf: #a) text attributesAt: 1.
	self assertCollection: decorated includesAll: styles.
	self denyCollection: other includesAny: styles.
	self assert: (backend colorOfTextWith: decorated) equals: Color red.
	self deny: (backend colorOfTextWith: other) equals: Color red
]

{ #category : #tests }
SpToploTableAdapterTest >> testDisplayUnderlineAndStrikethroughOfAColumn [

	self openTableWithColumn: [ :column |
		column
			displayUnderline: [ :item | item ~= #a ];
			displayStrikethrough: [ :item | item = #c ] ].
	self denyCollection: ((tablePresenter adapter firstLabelOf: #a) text attributesAt: 1) includesAll: { BlTextDecorationAttribute new underline }.
	self assertCollection: ((tablePresenter adapter firstLabelOf: #b) text attributesAt: 1) includesAll: { BlTextDecorationAttribute new underline }.
	self assertCollection: ((tablePresenter adapter firstLabelOf: #c) text attributesAt: 1) includesAll: { (BlTextDecorationAttribute new
		 underline;
		 lineThrough;
		 yourself) }
]

{ #category : #tests }
SpToploTableAdapterTest >> testEnterActivatesTheSelectedRowWhenTheTableHasTheFocus [

	| activatedItems |
	activatedItems := OrderedCollection new.
	self openTableWithColumn: [ :column |  ].
	tablePresenter
		whenActivatedDo: [ :selection | activatedItems add: selection selectedItem ];
		selectIndex: 2;
		takeKeyboardFocus.
	self waitUntilUIRedrawed.
	tablePresenter adapter widget eventSimulator keyPress: KeyboardKey enter.
	self assert: activatedItems asArray equals: #( #b )
]

{ #category : #tests }
SpToploTableAdapterTest >> testHideThenShowTheColumnHeadersOfAnOpenTable [

	self openTableWithColumn: [ :column |  ].
	tablePresenter hideColumnHeaders.
	self waitUntilUIRedrawed.
	self deny: tablePresenter adapter hasHeader.
	tablePresenter showColumnHeaders.
	self waitUntilUIRedrawed.
	self assert: tablePresenter adapter hasHeader
]

{ #category : #tests }
SpToploTableAdapterTest >> testLinkColumnWithoutActionNorUrl [

	| column |
	column := SpLinkTableColumn title: 'Name' evaluated: [ :item | item asString ].
	self openTableOf: column.
	self shouldnt: [ tablePresenter adapter followLinkOf: column for: #b ] raise: Error
]

{ #category : #tests }
SpToploTableAdapterTest >> testReplaceAColumnOfCheckBoxesInAnOpenTable [

	| activatedItems |
	activatedItems := OrderedCollection new.
	self openTableOf: (SpCompositeTableColumn new
		 title: 'Name';
		 addColumn: (SpCheckBoxTableColumn new
			  onActivation: [ :item | activatedItems add: item ];
			  onDeactivation: [ :item |  ];
			  yourself);
		 yourself).
	tablePresenter adapter widgetSpace deferAndSettle: [ tablePresenter columns: { (SpStringTableColumn title: 'Name' evaluated: [ :item | item asString ]) } ].
	self deny: tablePresenter adapter widget list useCheckbox.
	tablePresenter selectIndex: 1.
	self waitUntilUIRedrawed.
	self assertEmpty: activatedItems
]

{ #category : #tests }
SpToploTableAdapterTest >> testReplacingThenSortingTheItemsDoesNotActivateTheSelectedRow [

	| activatedItems |
	activatedItems := self openSortableTableActivatedOnSingleClick.
	tablePresenter adapter widgetSpace deferAndSettle: [
		tablePresenter model collection: #( e f d ).
		self sortTable: #ascending ].
	self assertEmpty: activatedItems
]

{ #category : #tests }
SpToploTableAdapterTest >> testSelectAfterChangingTheItemsInTheSameFrame [

	tablePresenter := self buildThreeColumnTablePresenter.
	tablePresenter open.
	tablePresenter selectFirst.
	self waitUntilUIRedrawed.
	tablePresenter adapter widgetSpace deferAndSettle: [
		tablePresenter
			items: { 'second' };
			selectFirst ].
	self assert: tablePresenter selectedItem equals: 'second'.
	self assert: tablePresenter adapter widget list selecter selectedIndexes equals: #( 1 )
]

{ #category : #tests }
SpToploTableAdapterTest >> testSortDoesNotActivateTheSelectedRow [

	| activatedItems |
	activatedItems := self openSortableTableActivatedOnSingleClick.
	#( descending ascending ) do: [ :sortOrder |
		tablePresenter adapter widgetSpace deferAndSettle: [ self sortTable: sortOrder ].
		self assert: tablePresenter selectedItem equals: #a.
		self assert: tablePresenter selection selectedIndex equals: tablePresenter adapter widget selecter selectedIndex ].
	self assertEmpty: activatedItems
]

{ #category : #tests }
SpToploTableAdapterTest >> testSortingThenSelectingARowDoesNotActivateIt [

	| activatedItems |
	activatedItems := self openSortableTableActivatedOnSingleClick.
	tablePresenter adapter widgetSpace deferAndSettle: [
		self sortTable: #descending.
		tablePresenter selectIndex: 2 ].
	self assert: tablePresenter selectedItem equals: #b.
	self assertEmpty: activatedItems
]

{ #category : #chooser }
SpToploTableAdapterTest >> testTableColumnsNumber [

	self buildTablePresenter.
	"If I select and unslect. No move should happen"
	self
		assert: tablePresenter adapter widget list columns size
		equals: 1
]

{ #category : #chooser }
SpToploTableAdapterTest >> testTableSelectionMultiSelection [

	self buildTablePresenter.
	tablePresenter beMultipleSelection.
	"If I select and unslect. No move should happen"
	tablePresenter adapter widget list selecter selectIndex: 1.
	self assert: tablePresenter selectedIndex equals: 1.
	tablePresenter selectIndex: 2.
	"no api for selected indexes"
	self assert: tablePresenter selectedItems size equals: 2.
	self
		assert: tablePresenter adapter widget list selecter selectedIndexes
		equals: #(1 2)
]

{ #category : #chooser }
SpToploTableAdapterTest >> testTableSelectionSingleSelection [

	self buildTablePresenter.
	tablePresenter beSingleSelection.
	"If I select and unslect. No move should happen"
	tablePresenter adapter widget list selecter selectIndex: 1.
	self assert: tablePresenter selectedIndex equals: 1.
	tablePresenter selectIndex: 2.
	self assert: tablePresenter selectedIndex equals: 2.
	self
		assert: tablePresenter adapter widget list selecter selectedIndex
		equals: 2
]

{ #category : #tests }
SpToploTableAdapterTest >> testTableThatDoesNotExpandScrolls [

	| presenter table |
	presenter := SpPresenter newApplication: application.
	table := presenter newTable
		         items: (1 to: 100) asArray;
		         addColumn: (SpStringTableColumn title: 'Number' evaluated: [ :number | number asString ]);
		         yourself.
	presenter layout: (SpBoxLayout newTopToBottom
		 add: table expand: false;
		 yourself).
	presenter open.
	self waitUntilUIRedrawed.

	self assert: table adapter widget height equals: 125
]

{ #category : #tests }
SpToploTableAdapterTest >> testTitleOfANarrowColumnIsEllipsized [

	| cell |
	self openTableOf: (SpStringTableColumn new
		 title: 'Number of the pull request';
		 evaluated: [ :item | item asString ];
		 width: 120;
		 yourself).
	cell := (tablePresenter adapter widget header cellContainerAt: 1) cell.
	self assert: cell firstChild isEllipsized.
	self assert: cell firstChild text asString equals: 'Number of the pull request'.
	self assert: cell firstChild width <= cell width
]

{ #category : #tests }
SpToploTableAdapterTest >> testUrlOfALinkColumnReceivesTheItemOfTheRow [
	"The block of the url leaves before a browser opens."

	| column receivedItem |
	column := SpLinkTableColumn title: 'Name' evaluated: [ :item | item asString ].
	self openTableOf: column.
	[ :exit |
		column url: [ :item |
			receivedItem := item.
			exit value ].
		tablePresenter adapter followLinkOf: column for: #b ] valueWithExit.
	self assert: receivedItem equals: #b
]

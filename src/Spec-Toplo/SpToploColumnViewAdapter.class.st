"
The `activatedList` keep a trace of the selected index to correctly deactivate them when items are unselected
"
Class {
	#name : #SpToploColumnViewAdapter,
	#superclass : #SpToploAbstractListAdapter,
	#traits : 'SpToploTWithDecoratedText',
	#classTraits : 'SpToploTWithDecoratedText classTrait',
	#instVars : [
		'additionnalActivationBlocks',
		'additionnalDeactivationBlocks',
		'activatedList'
	],
	#category : #'Spec-Toplo-Adapters'
}

{ #category : #api }
SpToploColumnViewAdapter >> alternateRowsColor [

	self flag: #shouldWeKeepThis
]

{ #category : #factory }
SpToploColumnViewAdapter >> buildColumns [

	^ model columns collect: [ :aSpTableColumn |
		self buildToploColumnFrom: aSpTableColumn ]
]

{ #category : #factory }
SpToploColumnViewAdapter >> buildGenericToTableColumnFrom: aSpTableColumn [

	| column |
	column := ToTableColumn new.
	column
		title: aSpTableColumn title;
		key: aSpTableColumn title;
		"Use yourself by default. It sometimes happen when user give a list of string as data"
		yourself.
	(aSpTableColumn respondsTo: #evaluation)
		ifTrue: [ "check from Pharo 13 and inferior"
			column dataIndex: (aSpTableColumn evaluation ifNil: [ #yourself ]) ]
		ifFalse: [ column dataIndex: #yourself ].
	column headerCellBuilder: [ :element |
		element addChild: (ToLabel new
			 text: aSpTableColumn title asString;
			 ellipsized: true;
			 yourself) ].
	column width: aSpTableColumn width.
	column resizable: aSpTableColumn isExpandable.
	"A string column derives its default sort function from its evaluation, so it cannot provide one without it"
	(aSpTableColumn isSortable and: [ (aSpTableColumn isKindOf: SpStringTableColumn) not or: [ aSpTableColumn evaluation isNotNil ] ]) ifTrue: [
		| sortFunction |
		sortFunction := aSpTableColumn sortFunction.
		sortFunction ifNotNil: [ :existingSortFunction | column sorterBlock: existingSortFunction ] ].
	^ column
]

{ #category : #factory }
SpToploColumnViewAdapter >> buildToploColumnFrom: aSpTableColumn [

	| column |
	column := aSpTableColumn acceptColumnVisitor: self.
	(self fitsContent: aSpTableColumn) ifTrue: [ self fitContentOf: column ].
	^ column
]

{ #category : #factory }
SpToploColumnViewAdapter >> buildWidget [

	widget := ToTableElement new.
	widget layout: self newLayout.
	widget showHeader: model isShowingColumnHeaders.
	widget selecter multiple: model selectionMode isMultipleSelection.
	widget columns: self buildColumns.
	^ widget
]

{ #category : #private }
SpToploColumnViewAdapter >> columnWidthToShow: aCell [

	^ aCell width + aCell parent padding width
]

{ #category : #accessing }
SpToploColumnViewAdapter >> columns [

	^ widget columns
]

{ #category : #private }
SpToploColumnViewAdapter >> eventHandlerReceiver: aTable [
	"The list inside the table takes the focus and the clicks"

	^ aTable list
]

{ #category : #testing }
SpToploColumnViewAdapter >> firstLabelOf: anItem [
	"Answer the first label in the row that shows anItem, which must be visible."

	^ ((widget list nodes detect: [ :node | node holder dataItem = anItem ]) allChildrenBreadthFirstSelect: [ :element | element isKindOf: ToLabel ]) first
]

{ #category : #accessing }
SpToploColumnViewAdapter >> firstRowNode [
	"Answer the node of the first row of the adapted table. A ToTableElement holds its rows in its inner list element."

	^ widget list nodes first
]

{ #category : #private }
SpToploColumnViewAdapter >> fitContentOf: aColumn [
	"Make aColumn as wide as the widest cell shown so far, as in Morphic. A content that takes the width of its cell does not count."

	| cellBuilder |
	cellBuilder := aColumn cellBuilder.
	aColumn cellBuilder: [ :cell :dataItem :holder |
		cellBuilder value: cell value: dataItem value: holder.
		(cell children anySatisfy: [ :child | child constraints horizontal isMatchParent ]) ifFalse: [ self fitContentOfCell: cell in: aColumn ] ]
]

{ #category : #private }
SpToploColumnViewAdapter >> fitContentOfCell: aCell in: aColumn [

	aCell hFitContent.
	aCell background isTransparent
		ifTrue: [ aCell addEventHandlerOn: BlElementExtentChangedEvent do: [ self widenColumn: aColumn toShow: aCell ] ]
		ifFalse: [ "The background fills the column as soon as the width of the content is known"
			aCell whenLayoutedDoOnce: [
				self widenColumn: aColumn toShow: aCell.
				aCell hMatchParent ] ]
]

{ #category : #testing }
SpToploColumnViewAdapter >> fitsContent: aSpTableColumn [
	"Answer whether the column takes the width of its cells, and not a share of the table."

	^ (aSpTableColumn isExpandable or: [ aSpTableColumn hasFixedWidth ]) not
]

{ #category : #private }
SpToploColumnViewAdapter >> followLinkOf: aLinkColumn for: anItem [
	"The action wins when the column has both an action and a url."

	aLinkColumn action ifNotNil: [ :action | ^ action cull: anItem ].
	aLinkColumn url ifNotNil: [ :url | WebBrowser openOn: (url cull: anItem) ]
]

{ #category : #testing }
SpToploColumnViewAdapter >> hasHeader [

	^ self isShowColumnHeaders
]

{ #category : #testing }
SpToploColumnViewAdapter >> hasOwnWidth: aPresenter [
	"Answer false if aPresenter is or includes a presenter that only takes the width that it gets, such as a text field."

	^ aPresenter allPresenters allSatisfy: [ :presenter | presenter adapter hasOwnWidth ]
]

{ #category : #initialization }
SpToploColumnViewAdapter >> initialize [

	super initialize.
	additionnalActivationBlocks := OrderedCollection new.
	additionnalDeactivationBlocks := OrderedCollection new.
	activatedList := Set new
]

{ #category : #testing }
SpToploColumnViewAdapter >> isShowColumnHeaders [
	
	^ widget showHeader
]

{ #category : #accessing }
SpToploColumnViewAdapter >> searchListElement [

	^ widget list
]

{ #category : #initialization }
SpToploColumnViewAdapter >> subscribeToColumns [
	"I ask for the property of the headers by its name, because whenShowColumnHeadersChangedDo: does not exist in all the presenters with columns."

	model
		whenColumnsChangedDo: [ self updateColumns ];
		property: #showColumnHeaders whenChangedDo: [ :isShowingHeaders | widget showHeader: isShowingHeaders ]
]

{ #category : #initialization }
SpToploColumnViewAdapter >> subscribeToPresenter [

	super subscribeToPresenter.

	self subscribeToColumns.
	model whenSelectionChangedDo: [ :selection |
		selection selectedIndex > 0 ifTrue: [
			additionnalActivationBlocks do: [ :block |
				block value: (model itemAt: selection selectedIndex).
				activatedList add: selection selectedIndex ] ].
		selection selectedIndex = 0 ifTrue: [ "deactivation context"
			activatedList do: [ :idx | additionnalDeactivationBlocks do: [ :block | block value: (model itemAt: idx) ] ].
			activatedList removeAll ] ]
]

{ #category : #initialization }
SpToploColumnViewAdapter >> subscribeToWidget [
	"The application can sort the table or replace its items, which must not activate a row. The table announces the change of its items before the one of its selection. So the presenter gets the new indexes of the selected rows here first, and transferSelection finds no new row to activate."

	super subscribeToWidget.

	self subscribeToWidgetEvent: ToCollectionUpdateEvent on: widget list dataSource do: [ self whenSelectionIsUpToDateDo: [ self giveSelectionToPresenter ] ]
]

{ #category : #protocol }
SpToploColumnViewAdapter >> takeKeyboardFocus [

	widget list requestFocus
]

{ #category : #enumerating }
SpToploColumnViewAdapter >> traversePresentersDo: aFullBlockClosure excluding: aCollection [ 
	self flag: #todo
]

{ #category : #'updating widget' }
SpToploColumnViewAdapter >> updateColumns [
	"buildColumns turns the check boxes on again if a column needs them. Toplo fails when they are turned off in a table that never had them."

	additionnalActivationBlocks removeAll.
	additionnalDeactivationBlocks removeAll.
	widget list useCheckbox ifTrue: [ widget useCheckbox: false ].
	widget columns: self buildColumns
]

{ #category : #private }
SpToploColumnViewAdapter >> updateWidthOf: aColumn [
	"As in Morphic, a title longer than the cells does not count. A shorter title is never cut, even next to the arrow that sorts the column."

	| headerContainer |
	headerContainer := widget header cellContainers
		                   detect: [ :container | container column = aColumn ]
		                   ifNone: [ "The columns changed in the meantime" ^ self ].
	headerContainer
		hFitContent;
		measureSafely: BlExtentMeasurementSpec unspecified.
	headerContainer cell measuredWidth <= aColumn width ifTrue: [ aColumn width: (aColumn width max: headerContainer measuredWidth) ].
	headerContainer updateWidthWith: aColumn width.
	"The other columns share the room left, except those that the user resized"
	widget header cellContainers do: [ :container | (container column width isNil and: [ container state startDragWidth isNil ]) ifTrue: [ container hMatchParent ] ].
	widget header whenLayoutedDoOnce: [ widget recordCellsWidth ]
]

{ #category : #visiting }
SpToploColumnViewAdapter >> visitCheckboxColumn: aSpCheckBoxTableColumn [

	| column |
	column := self buildGenericToTableColumnFrom: aSpCheckBoxTableColumn.
	column cellBuilder: [ :element :dataItem :holder |
		| checkbox |
		checkbox := ToCheckbox new.
		checkbox addEventHandlerOn: ToCheckableCheckEvent do: [ :event |
			event checked
				ifTrue: [ aSpCheckBoxTableColumn onActivation ifNotNil: [ :activationBlock | activationBlock value: holder dataItem ] ]
				ifFalse: [ aSpCheckBoxTableColumn onDeactivation ifNotNil: [ :deactivationBlock | deactivationBlock value: holder dataItem ] ] ].
		element addChild: checkbox ].

	^ column
]

{ #category : #visiting }
SpToploColumnViewAdapter >> visitColumnViewColumn: spCollumn [

	| column |
	column := self buildGenericToTableColumnFrom: spCollumn.
	"Use yourself by default. It sometimes happen when user give a list of string as data"
	"dataIndex: [:val | spCollumn bindAction value: model value: val ];"
	column cellBuilder: [ :element :dataItem :holder |
		| pane contentPresenter toElement |
		element hMatchParent.
		element vFitContent.
		pane := ToElement new
			        layout: BlLinearLayout horizontal;
			        fitContent;
			        yourself.

		contentPresenter := spCollumn setupAction value: model.
		spCollumn bindAction value: contentPresenter value: dataItem.

		toElement := contentPresenter build.
		toElement userData at: #specModel put: dataItem.
		toElement fitContent.
		self prepareEmbeddedItemPanesIn: toElement.
		((self fitsContent: spCollumn) and: [ self hasOwnWidth: contentPresenter ]) ifFalse: [
			pane hMatchParent.
			toElement hMatchParent ].
		toElement vFitContent.

		pane addChild: toElement.
		element addChild: pane ].
	column width: spCollumn width.
	column resizable: spCollumn isExpandable.
	spCollumn isSortable ifTrue: [ column sorterBlock: spCollumn sortFunction ].
	^ column
]

{ #category : #visitor }
SpToploColumnViewAdapter >> visitCompositeColumn: aSpTableColumn [

	| column |
	column := self buildGenericToTableColumnFrom: aSpTableColumn.
	(aSpTableColumn columns isNotEmpty and: [ aSpTableColumn columns first isKindOf: SpCheckBoxTableColumn ])
		ifTrue: [
			widget useCheckbox: true.
			aSpTableColumn columns first onActivation ifNotNil: [ :activationBlock | additionnalActivationBlocks add: activationBlock ].
			aSpTableColumn columns first onDeactivation ifNotNil: [ :deactivationBlock | additionnalDeactivationBlocks add: deactivationBlock ] ]
		ifFalse: [
			column cellBuilder: [ :element :dataItem :holder |
				| pane |
				pane := ToElement new.
				pane
					layout: SpToploRowLayout horizontal;
					hFitContentLimited;
					vFitContent.
				aSpTableColumn columns do: [ :innerColumn | (innerColumn acceptColumnVisitor: self) cellBuilder value: pane value: dataItem value: holder ].
				element addChild: pane ] ].
	^ column
]

{ #category : #visitor }
SpToploColumnViewAdapter >> visitImageColumn: aSpImageTableColumn [

	| column |
	column := self buildGenericToTableColumnFrom: aSpImageTableColumn.
	column cellBuilder: [ :element :dataItem :holder |
		(aSpImageTableColumn readObject: holder dataItem) ifNotNil: [ :icon |
			element addChild: icon asForm asElement ] ].
	^ column
]

{ #category : #visiting }
SpToploColumnViewAdapter >> visitLinkColumn: aSpTableColumn [

	| column |
	column := self buildGenericToTableColumnFrom: aSpTableColumn.
	column cellBuilder: [ :element :dataItem :holder |
		| label item |
		item := holder dataItem.
		aSpTableColumn evaluation ifNil: [ label := ToLabel text: dataItem asString ] ifNotNil: [ :evalBlock | label := ToLabel text: (evalBlock value: item) ].
		label clickAction: [ self followLinkOf: aSpTableColumn for: item ].
		label addTokenNamed: #'color-text' withValue: self theme urlColor.
		element addChild: label ].
	^ column
]

{ #category : #visitor }
SpToploColumnViewAdapter >> visitStringColumn: aSpTableColumn [

	| column |
	column := self buildGenericToTableColumnFrom: aSpTableColumn.
	column cellBuilder: [ :element :dataItem :holder |
		| label |
		aSpTableColumn evaluation ifNil: [ label := ToLabel text: dataItem asString ] ifNotNil: [ :evalBlock | label := ToLabel text: (evalBlock value: holder dataItem) ].
		label ellipsized: aSpTableColumn isEllipsized.
		self decorateText: label as: aSpTableColumn for: holder dataItem.
		aSpTableColumn displayBackgroundColor ifNotNil: [ :block | (block cull: holder dataItem) ifNotNil: [ :color | element background: color ] ].
		element addChild: label ].
	^ column
]

{ #category : #private }
SpToploColumnViewAdapter >> widenColumn: aColumn toShow: aCell [

	| width |
	width := self columnWidthToShow: aCell.
	width <= (aColumn width ifNil: [ 0 ]) ifTrue: [ ^ self ].
	aColumn width: width.
	widget enqueueTask: (BlTaskAction new action: [ self updateWidthOf: aColumn ])
]

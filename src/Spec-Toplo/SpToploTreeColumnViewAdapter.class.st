"
I'm a Spec adapter for `SpTreeTablePresenter`.
"
Class {
	#name : #SpToploTreeColumnViewAdapter,
	#superclass : #SpToploColumnViewAdapter,
	#traits : 'SpToploTTreeHelper',
	#classTraits : 'SpToploTTreeHelper classTrait',
	#category : #'Spec-Toplo-Adapters'
}

{ #category : #factory }
SpToploTreeColumnViewAdapter >> buildWidget [

	widget := ToTreeTableElement new.
	widget useScrollbar: true.
	widget showHeader: model isShowingColumnHeaders.
	widget selecter multiple: model selectionMode isMultipleSelection.
	widget columns: self buildColumns.
	widget nodeManager childrenGetter: [ :dataItem | model childrenFor: dataItem ].
	^ widget
]

{ #category : #testing }
SpToploTreeColumnViewAdapter >> columnCount [

	^ widget columns size
]

{ #category : #private }
SpToploTreeColumnViewAdapter >> columnWidthToShow: aCell [
	"The first cell of a row starts after the indent of the row."

	| row |
	row := aCell parent parent.
	^ (super columnWidthToShow: aCell) + (row firstChild = aCell parent
		   ifTrue: [ row containerIndentWidth ]
		   ifFalse: [ 0 ])
]

{ #category : #initialization }
SpToploTreeColumnViewAdapter >> initialize [

	super initialize.
	self initializeTreeHelper
]

{ #category : #updating }
SpToploTreeColumnViewAdapter >> refreshTree [
	widget list notifyDataSourceChanged
]

{ #category : #accessing }
SpToploTreeColumnViewAdapter >> selectedItem [

	| selectedIndex |
	selectedIndex := widget selecter selectedIndex.
	selectedIndex = 0 ifTrue: [ ^ nil ].

	^ (widget dataSource at: selectedIndex) dataItem
]

{ #category : #initialization }
SpToploTreeColumnViewAdapter >> subscribeToPresenter [

	self subscribeToColumns.
	model
		whenVisibleChangedDo: [ self updateVisible ];
		whenRootsChangedDo: [ self updateItems ];
		whenSelectionChangedDo: [ self updateSelection ];
		whenSearchEnabledChangedDo: [ self updateSearch ];
		whenActionsChangedDo: [ self updateShortcuts ].
	self configureScrolling
]

{ #category : #initialization }
SpToploTreeColumnViewAdapter >> subscribeToWidget [

	self
		subscribeToWidgetEvent: ToListPrimarySelectionChangedEvent on: widget list do: [ self transferSelection ];
		subscribeToWidgetEvent: ToListStrongSelectionEvent on: widget list do: [ self activateOnDoubleClick ];
		subscribeToSecondaryClicks;
		subscribeToExpansion;
		subscribeToWidgetEvent: ToCollectionUpdateEvent
		on: widget dataAccessor
		do: [ "a sort gives new paths to the selected items, even when their rows do not move, and must not activate them" self whenSelectionIsUpToDateDo: [ self giveSelectionToPresenter ] ]
]

{ #category : #initialization }
SpToploTreeColumnViewAdapter >> treeWidget [

	^ widget list
]

{ #category : #'updating widget' }
SpToploTreeColumnViewAdapter >> updateItems [

	widget dataAccessor
		removeAll;
		addAll: model roots
]

{ #category : #'updating widget' }
SpToploTreeColumnViewAdapter >> updateSelectionMode [

	widget ifNil: [ ^ self ].
	widget selecter multiple:
		model selectionMode isMultipleSelection
]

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

{ #category : #initialization }
SpToploTreeColumnViewAdapter >> initialize [

	super initialize.

	suspendUpdateSelection := false
]

{ #category : #factory }
SpToploTreeColumnViewAdapter >> itemAtPath: aPath [

	^ (widget dataAccessor dataSource itemsAtPath: aPath) last dataItem
]

{ #category : #updating }
SpToploTreeColumnViewAdapter >> refreshTree [
	widget list notifyDataSourceChanged
]

{ #category : #accessing }
SpToploTreeColumnViewAdapter >> scrollToSelection [
	self flag: #toImplement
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
		whenActionsChangedDo: [ self updateShortcuts ]
]

{ #category : #initialization }
SpToploTreeColumnViewAdapter >> subscribeToWidget [

	self
		subscribeToWidgetEvent: ToListPrimarySelectionChangedEvent on: widget list do: [ self transferSelection ];
		subscribeToWidgetEvent: ToListStrongSelectionEvent on: widget list do: [ :event | self transferStrongSelection: event ];
		subscribeToSecondaryClicks;
		subscribeToWidgetEvent: ToCollectionUpdateEvent
		on: widget dataAccessor
		do: [ "a sort gives new paths to the selected items, even when their rows do not move" self whenSelectionIsUpToDateDo: [ self transferSelection ] ]
]

{ #category : #initialization }
SpToploTreeColumnViewAdapter >> transferStrongSelection: evt [

	model doActivateAtPath: model selection selectedPath.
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

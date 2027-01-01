"
I'm a Spec adapter for `SpTreePresenter`.
"
Class {
	#name : #SpToploTreeAdapter,
	#superclass : #SpToploWidgetAdapter,
	#traits : 'SpToploTTreeHelper + SpToploTWithRowsContextMenu + SpToploTWithEmbeddedListItem + SpToploTWithSearch + SpToploTWithDecoratedItems',
	#classTraits : 'SpToploTTreeHelper classTrait + SpToploTWithRowsContextMenu classTrait + SpToploTWithEmbeddedListItem classTrait + SpToploTWithSearch classTrait + SpToploTWithDecoratedItems classTrait',
	#category : #'Spec-Toplo-Adapters'
}

{ #category : #factory }
SpToploTreeAdapter >> buildWidget [

	| tree |
	tree := ToTreeElement new.
	tree useScrollbar: true.
	"tree withRowNumbers. USEFUL TO DEBUG"

	tree selecter multiple: model selectionMode isMultipleSelection.
	tree nodeManager childrenGetter: [ :dataItem |
		model childrenFor: dataItem ].

	tree nodeBuilder: [ :node :dataItem :holder |
		node addChild: (self newItemElementFor: dataItem) ].
	^ tree
]

{ #category : #initialization }
SpToploTreeAdapter >> initialize [

	super initialize.
	suspendUpdateSelection := false
]

{ #category : #testing }
SpToploTreeAdapter >> isNonEditableRow: aRow column: aColumn [
	"A tree presenter displays its items without editable columns"

	^ true
]

{ #category : #private }
SpToploTreeAdapter >> itemAtPath: aPath [

	^ (widget dataSource itemsAtPath: aPath) last dataItem
]

{ #category : #factory }
SpToploTreeAdapter >> newItemElementFor: item [

	| labeledIcon |
	labeledIcon := ToLabeledIcon new
		               startInterspace: 10;
		               hMatchParent;
		               yourself.
	labeledIcon labelText: (model display cull: item) asRopedText.
	model displayIcon ifNotNil: [ labeledIcon iconImage: (model displayIcon cull: item) ].
	self decorate: labeledIcon for: item.

	^ labeledIcon
]

{ #category : #'updating widget' }
SpToploTreeAdapter >> refreshWidgetSelection [

	self updateSelection
]

{ #category : #accessing }
SpToploTreeAdapter >> scrollToSelection [

	self flag: #toImplement
]

{ #category : #initialization }
SpToploTreeAdapter >> subscribeToPresenter [

	super subscribeToPresenter.

	model
		whenSelectionChangedDo: [ self updateSelection ];
		whenRootsChangedDo: [ self updateRoots ];
		whenSearchEnabledChangedDo: [ self updateSearch ]
]

{ #category : #initialization }
SpToploTreeAdapter >> subscribeToWidget [

	super subscribeToWidget.

	self
		subscribeToWidgetEvent: ToListPrimarySelectionChangedEvent do: [ self transferSelection ];
		subscribeToWidgetEvent: ToListStrongSelectionEvent do: [ :evt | self transferStrongSelection: evt ];
		subscribeToSecondaryClicks
]

{ #category : #initialization }
SpToploTreeAdapter >> transferStrongSelection: evt [

	model doActivateAtPath: model selection selectedPath.
]

{ #category : #initialization }
SpToploTreeAdapter >> treeWidget [

	^ widget
]

{ #category : #initialization }
SpToploTreeAdapter >> updateAll [

	super updateAll.

	self
		updateRoots;
		updateSelection;
		updateMenu;
		updateSearch
]

{ #category : #'updating widget' }
SpToploTreeAdapter >> updateRoots [

	widget dataAccessor
		removeAll;
		addAll: model roots
]

{ #category : #'updating widget' }
SpToploTreeAdapter >> updateSelectionMode [

	widget ifNil: [ ^ self ].
	widget selecter multiple:
		model selectionMode isMultipleSelection
]

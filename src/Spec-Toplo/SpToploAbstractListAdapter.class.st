"
I am the superclass of the adapters that show a `SpAbstractListPresenter`, such as a list or a table, with a list of Toplo.

I keep the items and the selection of the presenter and of the widget identical. The items only go from the presenter to the widget. The selection goes both ways, because the application and the user can both change it.

I also connect the scrolling of the list to the `SpVerticalAlignment` of the presenter: I scroll to its desired row, and I give it the first and the last visible rows.

## Implementation Notes

Toplo does not change the items and the selection of a displayed list at once, but during the next layout. Until then, the selection of the widget is out of date. This is why I give the selection of the presenter to the widget through `SpToploAbstractListAdapter>>#whenListIsUpToDateDo:`, and the selection of the widget to the presenter through `SpToploAbstractListAdapter>>#whenSelectionIsUpToDateDo:`. Otherwise, a selection made just after a change of the items would be lost, or taken for a click of the user.

Each copy announces a new selection, which asks for a copy in the other direction. The variable `isTransferringSelection` stops this loop.

## Variables

### Instance variables

- **isTransferringSelection** (`Boolean`): true while the presenter receives the selection of the widget. I then ignore the changes announced by the presenter, because the widget already has this selection. Without it, a selection made by the user and another one made by the application during the same event could replace each other endlessly.
"
Class {
	#name : #SpToploAbstractListAdapter,
	#superclass : #SpToploWidgetAdapter,
	#traits : 'SpToploTWithRowsContextMenu + SpToploTWithEmbeddedListItem + SpToploTWithSearch + SpToploTWithVerticalAlignment',
	#classTraits : 'SpToploTWithRowsContextMenu classTrait + SpToploTWithEmbeddedListItem classTrait + SpToploTWithSearch classTrait + SpToploTWithVerticalAlignment classTrait',
	#instVars : [
		'isTransferringSelection'
	],
	#category : #'Spec-Toplo-Adapters'
}

{ #category : #'updating presenter' }
SpToploAbstractListAdapter >> activateOnDoubleClick [

	model isActiveOnDoubleClick ifTrue: [ self activateSelectedRow ]
]

{ #category : #'updating presenter' }
SpToploAbstractListAdapter >> activateOnSingleClickAt: newlySelectedIndexes [
	"As with Morphic, a click on a row that is already selected does not activate it."

	(newlySelectedIndexes isNotEmpty and: [ model isActiveOnSingleClick ]) ifTrue: [ model doActivateAtIndex: newlySelectedIndexes last ]
]

{ #category : #'updating presenter' }
SpToploAbstractListAdapter >> activateSelectedRow [

	model doActivateAtIndex: model selection selectedIndex
]

{ #category : #factory }
SpToploAbstractListAdapter >> addEventsToChild: child [

	child addEventHandler: BlDragHandler new
]

{ #category : #initialization }
SpToploAbstractListAdapter >> addShortcuts [
	"The last shortcut wins, so an action of the presenter can replace the activation."

	self bindKeyCombination: Character cr asKeyCombination toAction: [ self activateSelectedRow ].
	super addShortcuts
]

{ #category : #factory }
SpToploAbstractListAdapter >> buildWidget [

	| list |
	list := ToListElement new
		        innerElementClass: SpToploListInnerElement;
		        layout: self newLayout;
		        nodeBuilder: [ :node :dataItem :holder |
			        | child |
			        child := self newItemElementFor: dataItem.
			        model dragEnabled ifTrue: [ self addEventsToChild: child ].
			        node addChild: child ];
		        yourself.
	list selecter multiple: model isMultipleSelection.
	list addEventHandlerOn: BlDropEvent do: [ :e |
		| transferedModel |
		transferedModel := e gestureSource userData at: #specModel.
		model acceptDrop cull: (SpToploTransfer new passenger: { transferedModel }) ].
	^ list
]

{ #category : #accessing }
SpToploAbstractListAdapter >> children [

	^ widget dataSource
]

{ #category : #'drag and drop' }
SpToploAbstractListAdapter >> dragEnabled: aBoolean [
	"An item gets its drag handler when it is built, so build the items again"

	self searchListElement notifyDataSourceChanged
]

{ #category : #accessing }
SpToploAbstractListAdapter >> elementAt: anInteger [ 
	
	^ widget dataAccessor at: anInteger
]

{ #category : #'updating presenter' }
SpToploAbstractListAdapter >> giveSelectionToPresenter [
	"Answer the selected indexes that the presenter did not have."

	| selectedIndexes previousIndexes |
	selectedIndexes := widget selecter selectedIndexes asArray.
	previousIndexes := model selection selectedIndexes asArray.
	selectedIndexes = previousIndexes ifTrue: [ ^ #(  ) ].
	isTransferringSelection := true.
	[ model selection selectIndexes: selectedIndexes ] ensure: [ isTransferringSelection := false ].
	^ selectedIndexes difference: previousIndexes
]

{ #category : #'updating widget' }
SpToploAbstractListAdapter >> giveSelectionToWidget [

	self whenListIsUpToDateDo: [ widget selecter selectOnlyIndexes: model selection selectedIndexes asArray ]
]

{ #category : #initialization }
SpToploAbstractListAdapter >> initialize [

	super initialize.
	isTransferringSelection := false
]

{ #category : #testing }
SpToploAbstractListAdapter >> isNonEditableRow: aRow column: aColumn [

	self flag: #todo.
	^ true
]

{ #category : #factory }
SpToploAbstractListAdapter >> newLayout [
	"A list that does not expand scrolls its items in the height that a list has with Morphic."

	^ SpToploDefaultHeightLayout defaultHeight: 125
]

{ #category : #refreshing }
SpToploAbstractListAdapter >> refreshList [

]

{ #category : #refreshing }
SpToploAbstractListAdapter >> refreshList: anAnnouncement [

	self refreshList
]

{ #category : #factory }
SpToploAbstractListAdapter >> refreshWidgetList [

	widget notifyDataSourceChanged
]

{ #category : #accessing }
SpToploAbstractListAdapter >> refreshWidgetSelection [

	self updateSelection
]

{ #category : #accessing }
SpToploAbstractListAdapter >> selectIndex: anInteger [ 
	
	widget selecter selectOnlyIndex: anInteger
]

{ #category : #'updating presenter' }
SpToploAbstractListAdapter >> selectOnlyRowInPresenter: anIndex [

	model selection selectIndexes: { anIndex }
]

{ #category : #accessing }
SpToploAbstractListAdapter >> selectedIndexes [
	
	^ widget selecter selectedIndexes
]

{ #category : #initialization }
SpToploAbstractListAdapter >> subscribeToPresenter [

	super subscribeToPresenter.

	model
		whenModelChangedDo: [ self updateItems ];
		whenSelectionChangedDo: [ self updateSelection ];
		whenSelectionModeChangedDo: [ self updateSelectionMode ];
		whenSearchEnabledChangedDo: [ self updateSearch ].
	self configureScrolling
]

{ #category : #initialization }
SpToploAbstractListAdapter >> subscribeToWidget [

	super subscribeToWidget.

	self
		subscribeToWidgetEvent: ToListPrimarySelectionChangedEvent on: self searchListElement do: [ self transferSelection ];
		subscribeToWidgetEvent: ToListStrongSelectionEvent on: self searchListElement do: [ self activateOnDoubleClick ];
		subscribeToSecondaryClicks
]

{ #category : #'updating presenter' }
SpToploAbstractListAdapter >> transferSelection [
	"Give the selection of the widget to the presenter. A new selected row comes from the user, so it can activate this row."

	self whenSelectionIsUpToDateDo: [ self activateOnSingleClickAt: self giveSelectionToPresenter ]
]

{ #category : #initialization }
SpToploAbstractListAdapter >> updateAll [

	super updateAll.

	self
		updateItems;
		updateSelection;
		updateMenu;
		updateSearch
]

{ #category : #'updating widget' }
SpToploAbstractListAdapter >> updateItems [
	"Replace the items in place. If I removed all of them, the list would go back to its first row and lose its selection.
	I ask the data source, because the data accessor announces a change for each replaced item."

	| items dataSource keptSize |
	items := model items asArray.
	dataSource := widget dataAccessor dataSource.
	keptSize := dataSource size min: items size.
	keptSize > 0 ifTrue: [ dataSource replaceFrom: 1 to: keptSize with: (items first: keptSize) ].
	dataSource size > keptSize ifTrue: [ dataSource removeFrom: keptSize + 1 to: dataSource size ].
	items size > keptSize ifTrue: [ dataSource addAll: (items allButFirst: keptSize) ]
]

{ #category : #'updating widget' }
SpToploAbstractListAdapter >> updateSelection [
	"Give the selection of the presenter to the widget, unless the presenter is receiving it from the widget."

	isTransferringSelection ifFalse: [ self giveSelectionToWidget ]
]

{ #category : #'updating widget' }
SpToploAbstractListAdapter >> updateSelectionMode [
	"The presenter only announces its new mode with the next change of its selection, and the widget forgets its selection when its mode changes. So I give it this selection again, even if it comes from the widget."

	widget selecter isMultipleSelection = model isMultipleSelection ifTrue: [ ^ self ].
	widget selecter multiple: model isMultipleSelection.
	self giveSelectionToWidget
]

{ #category : #'updating widget' }
SpToploAbstractListAdapter >> whenListIsUpToDateDo: aBlock [
	"Toplo waits for the next layout to change the items and the selection of a displayed list. Evaluate aBlock after these changes, to not read or replace a selection that is out of date."

	| list |
	list := self searchListElement.
	list isAttachedToSceneGraph ifTrue: [ list postponeAction: aBlock ] ifFalse: [ aBlock value ]
]

{ #category : #'updating widget' }
SpToploAbstractListAdapter >> whenSelectionIsUpToDateDo: aBlock [
	"The application can sort or replace the items, then select other ones in the same frame. The widget receives this selection one step after the items and applies it one step later, so I wait for the third step."

	self whenListIsUpToDateDo: [ self whenListIsUpToDateDo: [ self whenListIsUpToDateDo: aBlock ] ]
]

"
I give a context menu to the adapters that show rows, such as the ones of the lists, the tables and the trees.

As with Morphic, a right click on a row that is not selected selects only this row before the menu is built, so the menu works on the row under the mouse. A right click on a selected row or on the empty space keeps the selection.

My users must implement `searchListElement`, which answers the list element of Toplo, and `selectOnlyRowInPresenter:`, which gives the row to the presenter.
"
Trait {
	#name : #SpToploTWithRowsContextMenu,
	#traits : 'SpToploTWithContextMenu',
	#classTraits : 'SpToploTWithContextMenu classTrait',
	#category : #'Spec-Toplo-Adapters'
}

{ #category : #'updating presenter' }
SpToploTWithRowsContextMenu >> selectRowUnder: aMouseEvent [
	"Select the row in the presenter and not in the widget, because the widget only changes its selection during the next layout, after the menu is built."

	self searchListElement isDisabled ifTrue: [ ^ self ].
	self searchListElement innerElement
		selectableNodeContainingGlobalPosition: aMouseEvent position
		do: [ :node | node holder isSelected ifFalse: [ self selectOnlyRowInPresenter: node holder position ] ]
		ifNone: [ ]
]

{ #category : #initialization }
SpToploTWithRowsContextMenu >> subscribeToSecondaryClicks [
	"The inner element receives the click before the elements around it, one of which opens the menu. showContextMenu does not click on a row, so it keeps the selection."

	self subscribeToWidgetEvent: BlSecondaryMouseDownEvent on: self searchListElement innerElement do: [ :event | self selectRowUnder: event ]
]

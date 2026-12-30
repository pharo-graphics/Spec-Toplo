"
I'm a Spec adapter for `SpToolbarPresenter`.
"
Class {
	#name : #SpToploToolbarAdapter,
	#superclass : #SpToploWidgetAdapter,
	#category : #'Spec-Toplo-Adapters'
}

{ #category : #factory }
SpToploToolbarAdapter >> buildWidget [
	"The pane selects the item that is clicked, but a toolbar has no selection to show."

	| menu |
	menu := ToMenuPane new.
	menu selectionMode withoutSelectionSkinEvents.
	^ menu
]

{ #category : #testing }
SpToploToolbarAdapter >> hasButtonWithLabel: aString [

	^ widget dataSource collection
		  detect: [ :element |
				  (element isKindOf: ToMenuItem) and: [
					  element label text asString = aString ] ]
		  ifFound: [ true ]
		  ifNone: [ false ]
]

{ #category : #'instance creation' }
SpToploToolbarAdapter >> newItemFor: aSpToolbarButtonPresenter [

	^ aSpToolbarButtonPresenter build
]

{ #category : #testing }
SpToploToolbarAdapter >> numberOfItems [

	^ widget dataSource collection count: [ :each | each class ~= ToMenuFiller ]
]

{ #category : #initialization }
SpToploToolbarAdapter >> subscribeToPresenter [

	super subscribeToPresenter.

	model whenItemsChangeDo: [ self updateItems ]
]

{ #category : #initialization }
SpToploToolbarAdapter >> updateAll [

	super updateAll.

	self updateItems
]

{ #category : #'updating widget' }
SpToploToolbarAdapter >> updateItems [

	widget removeAllItems.

	model leftItems do: [ :each | widget addItem: (self newItemFor: each) ].

	model rightItems ifNotEmpty: [
		widget addFiller.
		model rightItems do: [ :each | widget addItem: (self newItemFor: each) ] ]
]

{ #category : #initialization }
SpToploToolbarAdapter >> updateLayout [

	widget
		hMatchParent;
		vFitContent
]

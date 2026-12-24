"
I'm a Spec adapter for `SpActionBarPresenter`.
"
Class {
	#name : #SpToploActionBarAdapter,
	#superclass : #SpToploToolbarAdapter,
	#category : #'Spec-Toplo-Adapters'
}

{ #category : #initialization }
SpToploActionBarAdapter >> subscribeToPresenter [
	"No super: a toolbar announces that its items change, an action bar does not"

	model
		whenVisibleChangedDo: [ self updateVisible ];
		whenActionsChangedDo: [ self updateShortcuts ]
]

{ #category : #'updating widget' }
SpToploActionBarAdapter >> updateItems [

	widget removeAllItems.

	model items at: #start ifPresent: [ :starts | starts do: [ :each |
		widget addItem: (self newItemFor: each) ] ].
	widget addFiller.
	model items at: #end ifPresent: [ :ends |
		ends do: [ :each | widget addItem: (self newItemFor: each) ] ]
]

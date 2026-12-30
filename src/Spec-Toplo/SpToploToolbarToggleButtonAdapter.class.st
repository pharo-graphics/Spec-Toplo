"
I'm a Spec adapter for `SpToolbarToggleButtonPresenter`.
"
Class {
	#name : #SpToploToolbarToggleButtonAdapter,
	#superclass : #SpToploToolbarButtonAdapter,
	#category : #'Spec-Toplo-Adapters'
}

{ #category : #factory }
SpToploToolbarToggleButtonAdapter >> buildWidget [

	| menu |
	menu := ToToggleMenuItem new.
	menu vertical: true.
	menu alignCenter: true.
	^ menu
]

{ #category : #'updating presenter' }
SpToploToolbarToggleButtonAdapter >> releaseAssociatedButtons [

	model state ifTrue: [ model associatedToggleButtons do: [ :button | button state: false ] ]
]

{ #category : #initialization }
SpToploToolbarToggleButtonAdapter >> subscribeToPresenter [

	super subscribeToPresenter.

	model whenToggledDo: [
		self
			updateToggledState;
			releaseAssociatedButtons ]
]

{ #category : #initialization }
SpToploToolbarToggleButtonAdapter >> subscribeToWidget [
	"A state given by the program has no source event. As with Morphic, it does not run the action."

	super subscribeToWidget.

	self subscribeToWidgetEvent: ToCheckableChangedEvent do: [ :event | event sourceEvent ifNotNil: [ self widgetToggled ] ]
]

{ #category : #initialization }
SpToploToolbarToggleButtonAdapter >> updateAction [
	"Nothing to do because the action runs when the user toggles the widget, see subscribeToWidget."
]

{ #category : #initialization }
SpToploToolbarToggleButtonAdapter >> updateAll [

	super updateAll.
	self updateToggledState
]

{ #category : #initialization }
SpToploToolbarToggleButtonAdapter >> updateToggledState [

	widget checked: model state
]

{ #category : #'updating presenter' }
SpToploToolbarToggleButtonAdapter >> widgetToggled [

	model state: widget checked.
	model action ifNotNil: [ :action | action cull: model ]
]

"
I'm a Spec adapter for `SpToggleButtonPresenter`.
"
Class {
	#name : #SpToploToggleButtonAdapter,
	#superclass : #SpToploWidgetAdapter,
	#category : #'Spec-Toplo-Adapters'
}

{ #category : #factory }
SpToploToggleButtonAdapter >> buildWidget [

	^ ToToggleButton new
		  flexible: true;
		  yourself
]

{ #category : #testing }
SpToploToggleButtonAdapter >> keepsClicks [

	^ true
]

{ #category : #accessing }
SpToploToggleButtonAdapter >> label [
	
	^ widget labelText
]

{ #category : #'updating presenter' }
SpToploToggleButtonAdapter >> releaseAssociatedButtons [

	model state ifTrue: [ model associatedToggleButtons do: [ :button | button state: false ] ]
]

{ #category : #accessing }
SpToploToggleButtonAdapter >> state [

	^ widget checked
]

{ #category : #initialization }
SpToploToggleButtonAdapter >> subscribeToPresenter [

	super subscribeToPresenter.

	model
		whenChangedDo: [
			self
				updateState;
				releaseAssociatedButtons ];
		whenLabelChangedDo: [ self updateLabel ];
		whenIconChangedDo: [ self updateIcon ]
]

{ #category : #initialization }
SpToploToggleButtonAdapter >> subscribeToWidget [
	"A state given by the program has no source event. As with Morphic, it does not run the action."

	super subscribeToWidget.

	self
		subscribeToWidgetEvent: ToCheckableCheckEvent do: [ :event | model state: widget checked ];
		subscribeToWidgetEvent: ToCheckableChangedEvent do: [ :event | event sourceEvent ifNotNil: [ model action cull: event checked ] ]
]

{ #category : #'updating widget' }
SpToploToggleButtonAdapter >> updateAll [

	super updateAll.

	self
		updateState;
		updateLabel;
		updateIcon
]

{ #category : #'updating widget' }
SpToploToggleButtonAdapter >> updateIcon [
	"Do not send `iconImage: nil`, because Toplo makes an empty image of it and keeps the space between an icon and the label."

	model icon ifNil: [ widget icon: nil ] ifNotNil: [ :icon | widget iconImage: icon form ]
]

{ #category : #'updating widget' }
SpToploToggleButtonAdapter >> updateLabel [

	widget labelText: model label
]

{ #category : #'updating widget' }
SpToploToggleButtonAdapter >> updateState [

	widget checked: model state
]

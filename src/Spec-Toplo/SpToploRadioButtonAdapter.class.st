"
I'm a Spec adapter for `SpRadioButtonPresenter`.
"
Class {
	#name : #SpToploRadioButtonAdapter,
	#superclass : #SpToploWidgetAdapter,
	#category : #'Spec-Toplo-Adapters'
}

{ #category : #factory }
SpToploRadioButtonAdapter >> buildWidget [

	^ ToRadioButton new
]

{ #category : #testing }
SpToploRadioButtonAdapter >> keepsClicks [

	^ true
]

{ #category : #accessing }
SpToploRadioButtonAdapter >> label [
	
	^ widget labelText
]

{ #category : #accessing }
SpToploRadioButtonAdapter >> state [

	^ widget checked
]

{ #category : #initialization }
SpToploRadioButtonAdapter >> subscribeToPresenter [

	super subscribeToPresenter.
	
	model
		whenLabelChangedDo: [ self updateLabel ];
		whenChangedDo: [ self updateState ]
]

{ #category : #initialization }
SpToploRadioButtonAdapter >> subscribeToWidget [

	super subscribeToWidget.

	self
		subscribeToWidgetEvent: ToCheckableCheckEvent
		do: [ :event | model state: widget checked ]
]

{ #category : #testing }
SpToploRadioButtonAdapter >> takesFocusOnClick [

	^ true
]

{ #category : #'updating widget' }
SpToploRadioButtonAdapter >> updateAll [

	super updateAll.

	self
		updateLabel;
		updateState
]

{ #category : #'updating widget' }
SpToploRadioButtonAdapter >> updateLabel [

	widget labelText: model label
]

{ #category : #'updating widget' }
SpToploRadioButtonAdapter >> updateState [

	widget checked: model state
]

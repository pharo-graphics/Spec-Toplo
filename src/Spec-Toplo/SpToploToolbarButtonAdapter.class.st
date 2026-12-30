"
I'm a Spec adapter for `SpToolbarButtonPresenter`.
"
Class {
	#name : #SpToploToolbarButtonAdapter,
	#superclass : #SpToploWidgetAdapter,
	#category : #'Spec-Toplo-Adapters'
}

{ #category : #factory }
SpToploToolbarButtonAdapter >> buildWidget [

	| menu |
	menu := ToMenuItem new.
	menu vertical: true.
	menu alignCenter: true.
	^ menu
]

{ #category : #'private - icon' }
SpToploToolbarButtonAdapter >> iconSourceForWidgetFrom: anIcon [

	(anIcon isKindOf: ToImage) ifFalse: [ ^ anIcon ].
	^ anIcon sourceImage
]

{ #category : #testing }
SpToploToolbarButtonAdapter >> keepsClicks [

	^ true
]

{ #category : #initialization }
SpToploToolbarButtonAdapter >> subscribeToPresenter [

	super subscribeToPresenter.

	model
		whenLabelChangedDo: [ self updateLabel ];
		whenIconChangedDo: [ self updateIcon ]
]

{ #category : #initialization }
SpToploToolbarButtonAdapter >> updateAction [

	widget clickAction: [ model action ifNotNil: [ :action | action cull: model ] ]
]

{ #category : #initialization }
SpToploToolbarButtonAdapter >> updateAll [

	super updateAll.
	self
		updateLabel;
		updateIcon;
		updateAction
]

{ #category : #updating }
SpToploToolbarButtonAdapter >> updateIcon [

	model icon ifNotNil: [ widget iconImage: (self iconSourceForWidgetFrom: model icon) ]
]

{ #category : #updating }
SpToploToolbarButtonAdapter >> updateLabel [

	model label ifNotNil: [ widget labelText: model label ]
]

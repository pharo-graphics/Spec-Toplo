"
I'm a Spec adapter for `SpTextInputFieldPresenter`.
"
Class {
	#name : #SpToploTextInputFieldAdapter,
	#superclass : #SpToploAbstractTextAdapter,
	#category : #'Spec-Toplo-Adapters'
}

{ #category : #factory }
SpToploTextInputFieldAdapter >> buildWidget [

	^ ToTextField new
]

{ #category : #'accessing widget' }
SpToploTextInputFieldAdapter >> getText [
	"The widget of a password only shows asterisks."

	^ self isPassword ifTrue: [ eventHandler text asString ] ifFalse: [ super getText ]
]

{ #category : #testing }
SpToploTextInputFieldAdapter >> isPassword [
	
	^ eventHandler isPassword
]

{ #category : #initialization }
SpToploTextInputFieldAdapter >> newTextEventHandler [

	^ SpToploTextInputFieldEventHandler new
]

{ #category : #initialization }
SpToploTextInputFieldAdapter >> subscribeToPresenter [

	super subscribeToPresenter.

	model whenPasswordChangedDo: [ self updateIsPassword ]
]

{ #category : #protocol }
SpToploTextInputFieldAdapter >> takeKeyboardFocusWithoutSelecting [
	"Taking the focus does not select the text of a Toplo field."

	self takeKeyboardFocus
]

{ #category : #initialization }
SpToploTextInputFieldAdapter >> updateAll [

	super updateAll.

	self updateIsPassword
]

{ #category : #initialization }
SpToploTextInputFieldAdapter >> updateIsPassword [
	"The widget of a password only knows its asterisks, so an undo would give them to the presenter."

	self isPassword = model isPassword ifTrue: [ ^ self ].
	eventHandler bePassword: model isPassword.
	widget editor history: (model isPassword ifTrue: [ SpToploNullTextEditorHistory new ] ifFalse: [ AlbTextEditorHistory new ])
]

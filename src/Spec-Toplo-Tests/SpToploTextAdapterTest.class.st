Class {
	#name : #SpToploTextAdapterTest,
	#superclass : #SpToploAbstractAdapterTest,
	#instVars : [
		'textPresenter'
	],
	#category : #'Spec-Toplo-Tests-Adapters'
}

{ #category : #helpers }
SpToploTextAdapterTest >> buildTextPresenter [

	textPresenter := SpTextPresenter new.
	textPresenter application: application.
	textPresenter text: 'abc' , String cr , 'de'.
	textPresenter build
]

{ #category : #tests }
SpToploTextAdapterTest >> testCursorPosition [

	self buildTextPresenter.

	textPresenter cursorPositionIndex: 4.
	self assert: textPresenter cursorPosition equals: 4 @ 1.

	textPresenter cursorPositionIndex: 5.
	self assert: textPresenter cursorPosition equals: 1 @ 2
]

{ #category : #tests }
SpToploTextAdapterTest >> testOpeningDoesNotChangeTheText [

	| text numberOfChanges |
	numberOfChanges := 0.
	text := SpTextPresenter newApplication: application.
	text
		text: 'Some text';
		whenTextChangedDo: [ numberOfChanges := numberOfChanges + 1 ].
	text open.
	self waitUntilUIRedrawed.
	self assert: numberOfChanges equals: 0.

	text adapter type: 'More'.
	self waitUntilUIRedrawed.
	self assert: numberOfChanges equals: 1
]

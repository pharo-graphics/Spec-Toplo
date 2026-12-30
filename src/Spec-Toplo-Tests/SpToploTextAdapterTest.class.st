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

{ #category : #tests }
SpToploTextAdapterTest >> testSettingThePasswordOfAField [

	| field |
	field := SpTextInputFieldPresenter newApplication: application.
	field
		bePassword;
		open.
	field adapter type: 'abc'.
	self waitUntilUIRedrawed.

	field text: 'abc' copy.
	self assert: field adapter widget text asString equals: '***'.

	"The password is now what the widget already shows."
	field text: '***'.
	self assert: field adapter getText equals: '***'
]

{ #category : #tests }
SpToploTextAdapterTest >> testSettingTheSameTextIsNotAChange [

	{
		SpTextPresenter.
		SpTextInputFieldPresenter } do: [ :presenterClass |
			| presenter |
			presenter := presenterClass newApplication: application.
			presenter
				text: 'ab';
				open.
			presenter adapter type: 'x'.
			self waitUntilUIRedrawed.

			presenter text: 'xab' copy.
			presenter adapter widget editor undo.
			self assert: presenter text equals: 'ab' ]
]

{ #category : #tests }
SpToploTextAdapterTest >> testSettingTheTextOfAFieldKeepsTheFormerChanges [

	| field editor |
	field := SpTextInputFieldPresenter newApplication: application.
	field
		text: 'ab';
		open.
	field adapter type: 'x'.
	self waitUntilUIRedrawed.
	field text: 'other'.
	editor := field adapter widget editor.

	editor undo.
	self assert: field text equals: 'xab'.

	editor undo.
	self assert: field text equals: 'ab'
]

{ #category : #tests }
SpToploTextAdapterTest >> testUndoAndRedoATextSetByTheProgram [

	| editor |
	self buildTextPresenter.
	editor := textPresenter adapter widget editor.
	editor undo.
	self assert: textPresenter text equals: 'abc' , String cr , 'de'.

	textPresenter text: 'new text'.
	editor undo.
	self assert: textPresenter text equals: 'abc' , String cr , 'de'.

	editor redo.
	self assert: textPresenter text equals: 'new text'
]

"
I style the text of a `SpCodePresenter`.

When the presenter is `withoutSyntaxHighlight`, I give the same look to the whole text: the font of the code and the color of the text without a style.

## Variables

### Instance variables

- **hasSyntaxHighlight** (`Boolean`): whether each element of the code has its own style.

"
Class {
	#name : #SpToploCodeStyler,
	#superclass : #BlPharoCodeStyler,
	#instVars : [
		'hasSyntaxHighlight'
	],
	#category : #'Spec-Toplo-Widgets'
}

{ #category : #accessing }
SpToploCodeStyler >> hasSyntaxHighlight: aBoolean [

	hasSyntaxHighlight = aBoolean ifTrue: [ ^ self ].
	hasSyntaxHighlight := aBoolean.
	self announceStateChanged
]

{ #category : #testing }
SpToploCodeStyler >> hasSyntaxHighlightEnabled [

	^ hasSyntaxHighlight
]

{ #category : #initialization }
SpToploCodeStyler >> initialize [

	super initialize.
	hasSyntaxHighlight := true
]

{ #category : #private }
SpToploCodeStyler >> privateStyle: aText [

	hasSyntaxHighlight ifTrue: [ ^ super privateStyle: aText ].
	(shoutStyler class initialTextAttributes at: #default) do: [ :attribute | attribute applyToBlText: aText ].
	fontName ifNotNil: [ aText fontName: fontName ].
	^ aText
]

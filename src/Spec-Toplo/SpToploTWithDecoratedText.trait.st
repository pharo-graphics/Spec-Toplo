"
I give a label of Toplo the colors and the styles that a presenter or a column asks for (see `SpTDecoratedText`).
"
Trait {
	#name : #SpToploTWithDecoratedText,
	#category : #'Spec-Toplo-Adapters'
}

{ #category : #'updating widget' }
SpToploTWithDecoratedText >> decorateText: aToLabel as: aDecoratedText for: anObject [
	"Give aToLabel the styles that aDecoratedText asks for anObject. A label can be decorated again, so the styles that do not apply anymore are removed.
	The skin of a label writes the color and the weight of its text from the tokens, so these two styles are set with tokens.
	The color that aDecoratedText asks for replaces the ones of the text, as with Morphic."

	aDecoratedText displayColor ifNotNil: [ :block |
		(block cull: anObject) ifNotNil: [ :color |
			aToLabel text: (aToLabel text copy
				 clearAttributesOfClass: BlTextForegroundAttribute;
				 yourself).
			aToLabel addTokenNamed: #'color-text' withValue: color ] ].
	aDecoratedText displayBold ifNotNil: [ :block |
		aToLabel addTokenNamed: #'font-weight-attribute' withValue: ((block cull: anObject) ifTrue: [ BlFontWeightAttribute bold ] ifFalse: [ BlFontWeightAttribute normal ]) ].
	aDecoratedText displayItalic ifNotNil: [ :block | (block cull: anObject) ifTrue: [ aToLabel italic ] ifFalse: [ aToLabel normal ] ].
	self underlineOrStrikeThrough: aToLabel as: aDecoratedText for: anObject
]

{ #category : #'updating widget' }
SpToploTWithDecoratedText >> underlineOrStrikeThrough: aToLabel as: aDecoratedText for: anObject [
	"A text has only one decoration attribute, so the two lines are set together."

	(aDecoratedText displayUnderline isNil and: [ aDecoratedText displayStrikethrough isNil ]) ifTrue: [ ^ self ].
	aToLabel attributesBuilder decorationDo: [ :decoration |
		aDecoratedText displayUnderline ifNotNil: [ :block | (block cull: anObject) ifTrue: [ decoration underline ] ].
		aDecoratedText displayStrikethrough ifNotNil: [ :block | (block cull: anObject) ifTrue: [ decoration lineThrough ] ] ]
]

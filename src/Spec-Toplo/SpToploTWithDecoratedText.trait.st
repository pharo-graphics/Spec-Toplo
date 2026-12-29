"
I give a label of Toplo the colors and the styles that a presenter or a column asks for (see `SpTDecoratedText`).
"
Trait {
	#name : #SpToploTWithDecoratedText,
	#category : #'Spec-Toplo-Adapters'
}

{ #category : #'updating widget' }
SpToploTWithDecoratedText >> decorateText: aToLabel as: aDecoratedText for: anObject [
	"Give the new label aToLabel the styles that aDecoratedText asks for anObject.
	The skin of a label writes the color and the weight of its text from the tokens, so these two styles are set with tokens.
	The color that aDecoratedText asks for replaces the ones of the text, as with Morphic."

	(self valueOf: aDecoratedText displayColor for: anObject) ifNotNil: [ :color |
		aToLabel text: (aToLabel text copy
			 clearAttributesOfClass: BlTextForegroundAttribute;
			 yourself).
		aToLabel addTokenNamed: #'color-text' withValue: color ].
	(self valueOf: aDecoratedText displayBold for: anObject) ifNotNil: [ :isBold |
		aToLabel addTokenNamed: #'font-weight-attribute' withValue: (isBold ifTrue: [ BlFontWeightAttribute bold ] ifFalse: [ BlFontWeightAttribute normal ]) ].
	((self valueOf: aDecoratedText displayItalic for: anObject) ifNil: [ false ]) ifTrue: [ aToLabel text italic ].
	self underlineOrStrikeThrough: aToLabel text as: aDecoratedText for: anObject
]

{ #category : #'updating widget' }
SpToploTWithDecoratedText >> underlineOrStrikeThrough: aText as: aDecoratedText for: anObject [
	"A text has only one decoration attribute, so the two lines are set together."

	| isUnderlined isStruckThrough |
	isUnderlined := (self valueOf: aDecoratedText displayUnderline for: anObject) ifNil: [ false ].
	isStruckThrough := (self valueOf: aDecoratedText displayStrikethrough for: anObject) ifNil: [ false ].
	(isUnderlined or: [ isStruckThrough ]) ifFalse: [ ^ self ].
	aText decorationDo: [ :decoration |
		isUnderlined ifTrue: [ decoration underline ].
		isStruckThrough ifTrue: [ decoration lineThrough ] ]
]

{ #category : #private }
SpToploTWithDecoratedText >> valueOf: aDisplayBlock for: anObject [
	"nil when nothing is asked for anObject: the block answers nil, or there is no block"

	^ aDisplayBlock ifNotNil: [ aDisplayBlock cull: anObject ]
]

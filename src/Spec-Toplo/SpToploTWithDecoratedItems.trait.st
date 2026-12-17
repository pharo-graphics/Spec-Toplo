"
I show each item of a list or of a tree with the colors and the styles that the presenter asks for (see SpTDecoratedText).
"
Trait {
	#name : #SpToploTWithDecoratedItems,
	#category : #'Spec-Toplo-Adapters'
}

{ #category : #'updating widget' }
SpToploTWithDecoratedItems >> decorate: aLabeledIcon for: anItem [
	"The skin of a label writes the color and the weight of its text from the tokens, so these two styles are set with tokens."

	self model displayColor ifNotNil: [ :block | (block cull: anItem) ifNotNil: [ :color | aLabeledIcon addTokenNamed: #'color-text' withValue: color ] ].
	self model displayBold ifNotNil: [ :block | (block cull: anItem) ifTrue: [ aLabeledIcon addTokenNamed: #'font-weight-attribute' withValue: BlFontWeightAttribute bold ] ].
	self model displayItalic ifNotNil: [ :block | (block cull: anItem) ifTrue: [ aLabeledIcon label italic ] ].
	self model displayBackgroundColor ifNotNil: [ :block | (block cull: anItem) ifNotNil: [ :color | aLabeledIcon background: color ] ].
	self underlineOrStrikeThrough: aLabeledIcon for: anItem
]

{ #category : #testing }
SpToploTWithDecoratedItems >> elementOf: anItem [
	"Answer the element that shows anItem, which must be visible."

	^ (self widget nodes detect: [ :node | node holder dataItem = anItem ]) children first
]

{ #category : #testing }
SpToploTWithDecoratedItems >> firstRowNode [
	"Answer the node of the first visible row."

	^ self widget nodes first
]

{ #category : #testing }
SpToploTWithDecoratedItems >> textAttributesOf: anItem [
	"Answer the attributes of the text that shows anItem, which must be visible."

	^ (self elementOf: anItem) label text attributesAt: 1
]

{ #category : #'updating widget' }
SpToploTWithDecoratedItems >> underlineOrStrikeThrough: aLabeledIcon for: anItem [
	"A text has only one decoration attribute, so the two lines are set together."

	| isUnderlined isStruckThrough |
	isUnderlined := self model displayUnderline isNotNil and: [ self model displayUnderline cull: anItem ].
	isStruckThrough := self model displayStrikethrough isNotNil and: [ self model displayStrikethrough cull: anItem ].
	(isUnderlined or: [ isStruckThrough ]) ifFalse: [ ^ self ].
	aLabeledIcon label attributesBuilder decorationDo: [ :decoration |
		isUnderlined ifTrue: [ decoration underline ].
		isStruckThrough ifTrue: [ decoration lineThrough ] ]
]

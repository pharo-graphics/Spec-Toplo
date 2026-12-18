"
I show each item of a list or of a tree with the colors and the styles that the presenter asks for (see SpTDecoratedText).
"
Trait {
	#name : #SpToploTWithDecoratedItems,
	#traits : 'SpToploTWithDecoratedText',
	#classTraits : 'SpToploTWithDecoratedText classTrait',
	#category : #'Spec-Toplo-Adapters'
}

{ #category : #'updating widget' }
SpToploTWithDecoratedItems >> decorate: aLabeledIcon for: anItem [

	self decorateText: aLabeledIcon label as: self model for: anItem.
	self model displayBackgroundColor ifNotNil: [ :block | (block cull: anItem) ifNotNil: [ :color | aLabeledIcon background: color ] ]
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

"
I am the style of a presenter: the rules of a style sheet for its kind of widget and for the names it received with `addStyle:`.

I answer the look of the text, in the values that the tokens of Toplo expect, or nil when no rule defines it.
My superclass selects the rules and knows how to read them. Only its method `applyTo:` is for Morphic.
"
Class {
	#name : #SpToploStyle,
	#superclass : #SpMorphStyle,
	#category : #'Spec-Toplo-Base'
}

{ #category : #accessing }
SpToploStyle >> colorOf: aPropertyStyleClass [

	^ (self lookupProperty: aPropertyStyleClass valueOf: #color) ifNotNil: [ :color | color asStyleVariable valueAsColor ]
]

{ #category : #accessing }
SpToploStyle >> fontSize [
	"Style sheets give points and Toplo expects pixels"

	^ (self lookupProperty: SpFontStyle valueOf: #size) ifNotNil: [ :points | TextStyle pointsToPixels: points ]
]

{ #category : #accessing }
SpToploStyle >> fontWeight [

	^ (self lookupProperty: SpFontStyle valueOf: #bold) ifNotNil: [ :isBold | isBold ifTrue: [ BlFontWeightAttribute bold ] ifFalse: [ BlFontWeightAttribute normal ] ]
]

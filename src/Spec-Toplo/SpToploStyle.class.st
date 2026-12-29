"
I am the style of a presenter: the rules of a style sheet for its kind of widget and for the names it received with `addStyle:`.

I answer the look of the text, the color behind it and the width of a label, in the values that Toplo expects. The last rule wins. Without a rule, I answer nil, or false for the slant.
My superclass selects the rules and knows how to read them. Only its method `applyTo:` is for Morphic.
"
Class {
	#name : #SpToploStyle,
	#superclass : #SpMorphStyle,
	#category : #'Spec-Toplo-Base'
}

{ #category : #adding }
SpToploStyle >> , aToploStyle [
	"The last rules win, so the ones of aToploStyle win over mine"

	^ self class newStyles: styles , aToploStyle styles
]

{ #category : #private }
SpToploStyle >> availableFontName: aStringOrNil [

	^ aStringOrNil ifNotNil: [ :familyName | (AeFontManager globalInstance includesFamilyName: familyName) ifTrue: [ familyName ] ]
]

{ #category : #accessing }
SpToploStyle >> backgroundColor [

	^ (self lookupProperty: SpDrawStyle valueOf: #backgroundColor) ifNotNil: [ :color | color asStyleVariable valueAsColor ]
]

{ #category : #accessing }
SpToploStyle >> colorOf: aPropertyStyleClass [

	^ (self lookupProperty: aPropertyStyleClass valueOf: #color) ifNotNil: [ :color | color asStyleVariable valueAsColor ]
]

{ #category : #private }
SpToploStyle >> environmentFontName: aVariable [
	"The default font of the image is the one of Morphic, so it says nothing.
	Code keeps a fixed width, even when Bloc does not have the code font of the image."

	aVariable name = #default ifTrue: [ ^ nil ].
	^ (self availableFontName: aVariable familyName) ifNil: [ aVariable name = #code ifTrue: [ AeFontManager defaultCodeFontFamilyName ] ]
]

{ #category : #accessing }
SpToploStyle >> fontName [
	"Answer the family of a font that Bloc has, or nil to keep the one of the theme"

	^ (self lookupProperty: SpFontStyle valueOf: #nameVariable) ifNotNil: [ :variable |
		  variable isEnvironmentVariable ifTrue: [ self environmentFontName: variable ] ifFalse: [ self availableFontName: variable value ] ]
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

{ #category : #accessing }
SpToploStyle >> geometry [
	"Answer the size that my rules give, as a single property"

	^ (self propertiesLike: SpGeometryStyle) inject: SpGeometryStyle new into: [ :merged :property | merged , property ]
]

{ #category : #testing }
SpToploStyle >> isItalic [

	^ (self lookupProperty: SpFontStyle valueOf: #italic) ifNil: [ false ]
]

{ #category : #accessing }
SpToploStyle >> maxWidth [
	"Answer the exact width of a widget that does not resize, as the style 'fixed' gives one to a label. Answer nil for the other widgets, that can be as wide as their box."

	| geometry width |
	geometry := self geometry.
	(geometry hResizing ifNil: [ true ]) ifTrue: [ ^ nil ].
	width := geometry widthVariable value.
	^ width > 0 ifTrue: [ width ]
]

{ #category : #accessing }
SpToploStyle >> minWidth [

	^ self maxWidth ifNil: [ self geometry minWidthVariable ifNotNil: [ :variable | variable value ] ]
]

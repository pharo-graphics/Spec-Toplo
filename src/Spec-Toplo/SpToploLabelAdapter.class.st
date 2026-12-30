"
I'm a Spec adapter for `SpLabelPresenter`.

## Variables

### Instance variables

- **style** (`SpToploStyle`): what the style sheet gives to my presenter, without what its display blocks ask.
"
Class {
	#name : #SpToploLabelAdapter,
	#superclass : #SpToploWidgetAdapter,
	#traits : 'SpToploTWithContextMenu + SpToploTWithDecoratedText',
	#classTraits : 'SpToploTWithContextMenu classTrait + SpToploTWithDecoratedText classTrait',
	#instVars : [
		'style'
	],
	#category : #'Spec-Toplo-Adapters'
}

{ #category : #accessing }
SpToploLabelAdapter >> backgroundColor [

	^ widget background paint color
]

{ #category : #factory }
SpToploLabelAdapter >> buildWidget [

	^ ToLabel new
]

{ #category : #factory }
SpToploLabelAdapter >> displayStyleFor: aString [
	"What the display blocks ask for aString, as a style.
	As with Morphic, a block that does not answer true for the weight or the slant leaves the one of the style sheet."

	^ SpToploStyle newStyles: { (SpClassStyle new
		   addPropertyDrawWith: [ :draw |
			   draw
				   color: (self valueOf: model displayColor for: aString);
				   backgroundColor: (self valueOf: model displayBackgroundColor for: aString) ];
		   addPropertyFontWith: [ :font |
			   ((self valueOf: model displayBold for: aString) ifNil: [ false ]) ifTrue: [ font bold: true ].
			   ((self valueOf: model displayItalic for: aString) ifNil: [ false ]) ifTrue: [ font italic: true ] ];
		   yourself) }
]

{ #category : #accessing }
SpToploLabelAdapter >> font [
	"The font that draws the text, up to date once my space is settled"

	| builder |
	builder := BlTextFontAndStyleBuilder new.
	self textAttributes do: [ :attribute | attribute applyOnFontAndStyleBuilder: builder ].
	^ builder font
]

{ #category : #accessing }
SpToploLabelAdapter >> label [
	
	^ widget text asString
]

{ #category : #accessing }
SpToploLabelAdapter >> numberOfLines [

	^ self widget isMultiLine
		  ifTrue: [ self widget innerElement numberOfLines ]
		  ifFalse: [ 1 ]
]

{ #category : #initialization }
SpToploLabelAdapter >> subscribeToLineMode [

	model
		whenWrapChangedDo: [ self updateLineMode ];
		whenEllipsizedChangedDo: [ self updateLineMode ]
]

{ #category : #initialization }
SpToploLabelAdapter >> subscribeToPresenter [

	super subscribeToPresenter.

	model whenLabelChangedDo: [ self updateLabel ].
	self subscribeToLineMode
]

{ #category : #testing }
SpToploLabelAdapter >> textAttributes [

	^ widget text iterator attributes
]

{ #category : #accessing }
SpToploLabelAdapter >> textColorIn: aStyle [
	"Style sheets give the color of a label as a drawing color"

	^ (aStyle colorOf: SpDrawStyle) ifNil: [ super textColorIn: aStyle ]
]

{ #category : #initialization }
SpToploLabelAdapter >> updateAll [
	"super updates the style, and the label with it"

	super updateAll.

	self
		updateLineMode;
		updateMenu
]

{ #category : #'updating widget' }
SpToploLabelAdapter >> updateLabel [
	"The look of a label depends on its text, because the display blocks receive it.
	The skin of a label does not write the slant and the lines, so they are in the text. Each update gives a new text: they leave with the old one."

	| label displayStyle labelStyle text |
	label := (model label ifNil: [ '' ]) localizedForPresenter: model.
	displayStyle := self displayStyleFor: label.
	labelStyle := style , displayStyle.
	self updateStyleWith: labelStyle.

	"The label can be a text of Bloc, which belongs to the presenter: the copy leaves it as it is"
	text := label asRopedText copy.
	"As with Morphic, displayColor: replaces the colors of the text"
	(displayStyle colorOf: SpDrawStyle) ifNotNil: [ text clearAttributesOfClass: BlTextForegroundAttribute ].
	labelStyle isItalic ifTrue: [ text italic ].
	self underlineOrStrikeThrough: text as: model for: label.
	widget text: text
]

{ #category : #'updating widget' }
SpToploLabelAdapter >> updateLineMode [
	"A label of Toplo that does not wrap anymore keeps several lines, unless it is asked for one line."

	widget
		multiLine: model isWrap;
		wrap: model isWrap;
		ellipsized: model isEllipsized
]

{ #category : #'updating widget' }
SpToploLabelAdapter >> updateStyle [

	style := SpToploStyle fromStylesheet: model application styleSheet adapter: self.
	self updateLabel
]

{ #category : #'updating widget' }
SpToploLabelAdapter >> updateStyleWith: aStyle [
	"The skin of a label sets neither the background nor the width"

	super updateStyleWith: aStyle.
	self
		update: #backgroundColor with: aStyle backgroundColor do: [ :color | widget background: (color ifNil: [ Color transparent ]) ];
		update: #minWidth with: aStyle minWidth do: [ :width | widget minWidth: (width ifNil: [ 0 ]) ];
		update: #maxWidth with: aStyle maxWidth do: [ :width | widget maxWidth: (width ifNil: [ Float infinity ]) ]
]

"
I'm a Spec adapter for widgets.
"
Class {
	#name : #SpToploWidgetAdapter,
	#superclass : #SpToploAdapter,
	#instVars : [
		'styleTokens'
	],
	#category : #'Spec-Toplo-Adapters'
}

{ #category : #initialization }
SpToploWidgetAdapter >> addEventsTo: anElement [
	"As with Morphic, a click on a button is not for the owners of the button, even if the button has no handler. For example, a row that reacts to the mouse must not undo a click on its check box."

	super addEventsTo: anElement.
	self keepsClicks ifTrue: [
		{
			BlMouseDownEvent.
			BlMouseUpEvent.
			BlDoubleClickEvent } do: [ :eventClass | self addAction: [ ] for: eventClass on: anElement ] ]
]

{ #category : #emulating }
SpToploWidgetAdapter >> clicked [

	widget eventSimulator click
]

{ #category : #accessing }
SpToploWidgetAdapter >> deepPresenterStyles [
	"The styles of my presenter, alone and in the ones of its owners: 'form.title' is the title of a form"

	^ self deepStylesOf: model
]

{ #category : #accessing }
SpToploWidgetAdapter >> deepStylesOf: aPresenter [

	aPresenter owner ifNil: [ ^ aPresenter styles ].
	^ aPresenter styles , ((self deepStylesOf: aPresenter owner) flatCollect: [ :ownerStyle | aPresenter styles collect: [ :style | ownerStyle , '.' , style ] ])
]

{ #category : #accessing }
SpToploWidgetAdapter >> enabled [

	^ widget isEnabled
]

{ #category : #accessing }
SpToploWidgetAdapter >> enabled: aBoolean [ 
	
	widget enabled: aBoolean
]

{ #category : #accessing }
SpToploWidgetAdapter >> helpText [

	^ widget userData at: #specHelpText ifAbsent: [ nil ]
]

{ #category : #initialization }
SpToploWidgetAdapter >> initialize [

	super initialize.
	styleTokens := Set new
]

{ #category : #testing }
SpToploWidgetAdapter >> keepsClicks [
	"Answer whether the clicks on my widget are not for the owners of my presenter"

	^ false
]

{ #category : #emulating }
SpToploWidgetAdapter >> sendRightClickEvent [

	widget eventSimulator secondaryClick
]

{ #category : #accessing }
SpToploWidgetAdapter >> styleName [
	"The name of my widget in a style sheet: 'label' for SpToploLabelAdapter"

	^ (self class adaptingName allButLast: 'Adapter' size) uncapitalized
]

{ #category : #initialization }
SpToploWidgetAdapter >> subscribeToPresenter [

	super subscribeToPresenter.

	model whenHelpChangedDo: [ self updateHelp ]
]

{ #category : #accessing }
SpToploWidgetAdapter >> textColorIn: aStyle [

	^ aStyle colorOf: SpFontStyle
]

{ #category : #initialization }
SpToploWidgetAdapter >> updateAll [

	super updateAll.

	self
		updateEnabled;
		updateHelp;
		updateStyle
]

{ #category : #'updating widget' }
SpToploWidgetAdapter >> updateEnabled [

	widget enabled: model isEnabled
]

{ #category : #'updating widget' }
SpToploWidgetAdapter >> updateHelp [

	widget userData at: #specHelpText put: model help.

	model help
		ifNil: [ widget removeTooltip ]
		ifNotNil: [ :help | widget tooltipString: help  ]
]

{ #category : #'updating widget' }
SpToploWidgetAdapter >> updateStyle [
	"A style gives the size, the weight and the color of the text. The skins read them from the tokens, and set the background, the borders and the extent themselves."

	| style |
	style := SpToploStyle fromStylesheet: model application styleSheet adapter: self.
	self
		updateToken: #'font-size' with: style fontSize;
		updateToken: #'font-weight-attribute' with: style fontWeight;
		updateToken: #'color-text' with: (self textColorIn: style)
]

{ #category : #'updating widget' }
SpToploWidgetAdapter >> updateToken: aSymbol with: aValue [
	"Remove the token only if a style gave it, because an application can give tokens to the widget too"

	aValue ifNil: [ (styleTokens remove: aSymbol ifAbsent: [ nil ]) ifNotNil: [ widget removeTokenNamed: aSymbol ] ] ifNotNil: [
		styleTokens add: aSymbol.
		widget addTokenNamed: aSymbol withValue: aValue ]
]

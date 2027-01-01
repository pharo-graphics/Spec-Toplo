"
I'm a Spec adapter for widgets.

## Variables

### Instance variables

- **styleValues** (`Dictionary`): the last value that the styles gave to each part of the look of my widget.
"
Class {
	#name : #SpToploWidgetAdapter,
	#superclass : #SpToploAdapter,
	#instVars : [
		'styleValues'
	],
	#category : #'Spec-Toplo-Adapters'
}

{ #category : #initialization }
SpToploWidgetAdapter >> addEventsTo: anElement [
	"As with Morphic, a click on a button is not for the owners of the button, even if the button has no handler. For example, a row that reacts to the mouse must not undo a click on its check box.
	The focus moves at the mouse down, so a field can react to the loss of its focus before the action of a button."

	super addEventsTo: anElement.
	self keepsClicks ifTrue: [
		{
			BlMouseDownEvent.
			BlMouseUpEvent.
			BlDoubleClickEvent } do: [ :eventClass | self addAction: [ ] for: eventClass on: anElement ] ].
	self takesFocusOnClick ifTrue: [ self addAction: [ :event | self takeFocusOnMouseDown: event ] for: BlMouseDownEvent on: anElement ]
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
	styleValues := Dictionary new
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

{ #category : #'event handling' }
SpToploWidgetAdapter >> takeFocusOnMouseDown: anEvent [
	"As with Morphic, a disabled widget does not take the focus, and only the primary button of the mouse gives it."

	(widget isEnabled and: [ anEvent primaryButtonPressed ]) ifTrue: [ widget requestFocus ]
]

{ #category : #testing }
SpToploWidgetAdapter >> takesFocusOnClick [
	"Answer whether a click on my widget gives it the keyboard focus. With Morphic, the buttons, the check boxes and the radio buttons do, but not the toggle buttons, the toolbar buttons and the links."

	^ false
]

{ #category : #accessing }
SpToploWidgetAdapter >> textColorIn: aStyle [

	^ aStyle colorOf: SpFontStyle
]

{ #category : #'updating widget' }
SpToploWidgetAdapter >> update: aSymbol with: aValue do: aBlock [
	"Give a new value of the styles to my widget with aBlock, or nil when the styles give none anymore.
	The same value again does nothing, because an application can change the look of the widget too."

	(styleValues at: aSymbol ifAbsent: [ nil ]) = aValue ifTrue: [ ^ self ].
	styleValues at: aSymbol put: aValue.
	aBlock value: aValue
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

	| help |
	help := model help ifNotNil: [ :string | string localizedForPresenter: model ].
	widget userData at: #specHelpText put: help.

	help ifNil: [ widget removeTooltip ] ifNotNil: [ widget tooltipString: help ]
]

{ #category : #'updating widget' }
SpToploWidgetAdapter >> updateStyle [

	self updateStyleWith: (SpToploStyle fromStylesheet: model application styleSheet adapter: self)
]

{ #category : #'updating widget' }
SpToploWidgetAdapter >> updateStyleWith: aStyle [
	"A style gives the font and the color of the text. The skins read them from the tokens, and set the background, the borders and the extent themselves."

	self
		updateToken: #'font-name' with: aStyle fontName;
		updateToken: #'font-size' with: aStyle fontSize;
		updateToken: #'font-weight-attribute' with: aStyle fontWeight;
		updateToken: #'color-text' with: (self textColorIn: aStyle)
]

{ #category : #'updating widget' }
SpToploWidgetAdapter >> updateToken: aSymbol with: aValue [

	self update: aSymbol with: aValue do: [ :value | value ifNil: [ widget removeTokenNamed: aSymbol ] ifNotNil: [ widget addTokenNamed: aSymbol withValue: value ] ]
]

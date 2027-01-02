"
I'm an abstract Spec adapter for all text widgets.
"
Class {
	#name : #SpToploAbstractTextAdapter,
	#superclass : #SpToploWidgetAdapter,
	#traits : 'SpToploTWithContextMenu',
	#classTraits : 'SpToploTWithContextMenu classTrait',
	#instVars : [
		'eventHandler',
		'hasStyledText'
	],
	#category : #'Spec-Toplo-Adapters'
}

{ #category : #compatibility }
SpToploAbstractTextAdapter >> addShortcut: aBlShortcut [

	widget editor addEditorShortcut: aBlShortcut
]

{ #category : #initialization }
SpToploAbstractTextAdapter >> addShortcuts [

	super addShortcuts.
	self addKeyBindingsFromGroup: model rootCommandsGroup
]

{ #category : #'undo-redo' }
SpToploAbstractTextAdapter >> clearUndoManager [

	widget editor history setUpToStart
]

{ #category : #'accessing widget' }
SpToploAbstractTextAdapter >> cursorPositionIndex: anInteger [
	"Set the cursor position to the received integer >= 1."

	"Note: Album considers first position is 0."
	widget cursor position: anInteger - 1
]

{ #category : #'accessing widget' }
SpToploAbstractTextAdapter >> getText [
	
	^ widget text asString
]

{ #category : #testing }
SpToploAbstractTextAdapter >> hasOwnWidth [

	^ false
]

{ #category : #initialization }
SpToploAbstractTextAdapter >> initialize [

	super initialize.

	hasStyledText := false.
	eventHandler := self newTextEventHandler
		                adapter: self;
		                yourself
]

{ #category : #'accessing widget' }
SpToploAbstractTextAdapter >> keyDown: keyCharacter shift: shiftBoolean meta: metaBoolean control: controlBoolean option: optionBoolean [

	| time input key modifiers events |
	time := widget space time.

	input := OrderedCollection new.

	shiftBoolean ifTrue: [ 
		self notYetImplemented ].
	metaBoolean ifTrue: [
		input add: KeyboardKey metaLeft ].
	controlBoolean ifTrue: [ 
		self notYetImplemented ].
	optionBoolean ifTrue: [ 
		self notYetImplemented ].

	key := KeyboardKey fromCharacter: keyCharacter.
	modifiers :=
		BlKeyModifiers
			shift: shiftBoolean
			ctrl: controlBoolean
			alt: optionBoolean
			cmd: metaBoolean.

	events := Array streamContents: [ :stream |
		input do: [ :eachKey |
			stream nextPut:
				((BlKeyDownEvent target: widget)
					key: eachKey;
					scanCode: nil;
					fillFromTime: time;
					yourself) ].

			stream
				nextPut: ((BlKeyDownEvent target: widget)
					key: key;
					modifiers: modifiers;
					fillFromTime: time;
					scanCode: nil;
					yourself);
				nextPut: ((BlKeyDownEvent target: widget)
					key: key;
					modifiers: modifiers;
					fillFromTime: time;
					scanCode: nil;
					yourself).

		input reverseDo: [ :eachKey |
			stream nextPut:
				((BlKeyUpEvent target: widget)
					key: eachKey;
					fillFromTime: time;
					scanCode: nil;
					yourself) ] ].

	widget requestFocus.
	widget eventSimulator events: events
]

{ #category : #'accessing widget' }
SpToploAbstractTextAdapter >> lineAtCursorPosition [

	| start end |
	start := widget navigator findTextIndexAtLineStart: widget cursor.
	end := widget navigator findTextIndexAtLineEnd: widget cursor.
	^ (widget text from: start + 1 to: end) asString
]

{ #category : #initialization }
SpToploAbstractTextAdapter >> newTextEventHandler [

	^ SpToploPlainTextFieldEventHandler new
]

{ #category : #'accessing widget' }
SpToploAbstractTextAdapter >> pendingText [

	^ self getText
]

{ #category : #'accessing widget' }
SpToploAbstractTextAdapter >> placeHolderText [

	^ widget userData at: #specPlaceholder ifAbsent: [ nil ]
]

{ #category : #compatibility }
SpToploAbstractTextAdapter >> removeShortcut: aBlShortcut [

	widget editor removeEditorShortcut: aBlShortcut
]

{ #category : #'accessing widget' }
SpToploAbstractTextAdapter >> selectAll [
	
	widget selecter all select
]

{ #category : #'accessing widget' }
SpToploAbstractTextAdapter >> selectLine [

	widget selecter
		extendToWholeLine;
		select
]

{ #category : #'accessing widget' }
SpToploAbstractTextAdapter >> selection [

	| selection |
	selection := widget selection.

	^ selection
		ifEmpty: [ #() ]
		ifNotEmpty: [ selection firstIndex to: selection to ]
]

{ #category : #'accessing widget' }
SpToploAbstractTextAdapter >> selectionInterval [

	^ self selection
]

{ #category : #initialization }
SpToploAbstractTextAdapter >> setPresenterText: aBlText [
	"The widget also gives its text when it receives the one of the presenter, which did not change then"

	| string |
	string := aBlText asString.
	model text asString = string ifTrue: [ ^ self ].
	eventHandler suspendEventHandlingDuring: [ model text: string ]
]

{ #category : #'accessing widget' }
SpToploAbstractTextAdapter >> setSelectionFromModel: anInterval [

	| aSelecter |
	aSelecter := widget selecter.
	aSelecter overwrite.

	anInterval isEmpty ifFalse: [
		aSelecter
			from: anInterval first - 1
			to: anInterval last ].

	aSelecter select
]

{ #category : #'accessing widget' }
SpToploAbstractTextAdapter >> setWidgetText: aText [
	"An emptied text keeps its style and gives it to what the user types in it later, so I also replace its rope. Then the skin adds the style of the theme. The user can undo this change in one step."

	| editor |
	editor := widget editor.
	editor history groupDuring: [
		editor deleter
			from: 0 to: editor text size;
			delete.
		editor text
			rope: '' asRopedText rope;
			insertText: aText asRopedText at: 0.
		editor moveCursorTo: editor text size ].
	widget requestNewSkin
]

{ #category : #initialization }
SpToploAbstractTextAdapter >> subscribeToPresenter [

	super subscribeToPresenter.

	"Note: I do not subscribe to the changes of the text and of the selection, because the presenter sends them to me directly."
	model
		whenPlaceholderChangedDo: [ self updatePlaceholder ];
		whenEditableChangedDo: [ self updateEditable ]
]

{ #category : #initialization }
SpToploAbstractTextAdapter >> subscribeToWidget [

	super subscribeToWidget.

	widget addEventHandler: eventHandler
]

{ #category : #'accessing widget' }
SpToploAbstractTextAdapter >> text: aText [
	"Avoid text refresh if already in a text refresh situation (coming from widget to presenter and back to widget), or if the widget already has this text: the user would get a change that undoes nothing. Equal characters are not enough when my text has styles, because a string must remove them."

	(eventHandler isSuspended or: [ hasStyledText not and: [ self getText = aText ] ]) ifTrue: [ ^ self ].
	hasStyledText := aText isString not.
	self setWidgetText: aText
]

{ #category : #'accessing widget' }
SpToploAbstractTextAdapter >> typeByChar: aString [

	widget requestFocus.
	widget eventSimulator textInput: aString
]

{ #category : #initialization }
SpToploAbstractTextAdapter >> updateAll [

	super updateAll.

	self
		updateText;
		updatePlaceholder;
		updateSelection;
		updateEditable;
		updateMenu
]

{ #category : #'updating widget' }
SpToploAbstractTextAdapter >> updateEditable [

	model isEditable
		ifTrue: [ widget beEditable ]
		ifFalse: [ widget beReadonlyWithSelection ]
]

{ #category : #'updating widget' }
SpToploAbstractTextAdapter >> updatePlaceholder [

	widget userData at: #specPlaceholder put: model placeholder.
	widget placeholderText: model placeholder
]

{ #category : #initialization }
SpToploAbstractTextAdapter >> updateSelection [

	self setSelectionFromModel: model selectionInterval
]

{ #category : #'updating widget' }
SpToploAbstractTextAdapter >> updateText [

	self getText = model text ifTrue: [ ^ self ].

	hasStyledText := model text isString not.
	widget text: model text
]

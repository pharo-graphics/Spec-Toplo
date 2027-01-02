"
I'm an abstract Spec adapter for all presenters.

## Variables

### Instance variables

- **widgetSubscriptions** (`IdentityDictionary`): the handlers that I added to elements, with their element. They go away with me.
- **presenterSubscriptions** (`IdentitySet`): the presenters that I listen to, besides mine.
- **eventActions** (`IdentityDictionary`): the actions of the event handlers of my presenter (see `SpEventHandler`), by class of event of Bloc.
- **shortcuts** (`OrderedCollection of BlShortcutWithAction`): the shortcuts that I added for my presenter. I remove them when it gets other actions.
"
Class {
	#name : #SpToploAdapter,
	#superclass : #SpAbstractAdapter,
	#instVars : [
		'widgetSubscriptions',
		'presenterSubscriptions',
		'eventActions',
		'shortcuts'
	],
	#category : #'Spec-Toplo-Adapters'
}

{ #category : #accessing }
SpToploAdapter class >> adaptingName [
	"Override me if adapter will not follow the common pattern"

	^ (self name withoutPrefix: 'SpToplo') asSymbol
]

{ #category : #accessing }
SpToploAdapter class >> allAdapters [
	"The abstract adapters should be able to return all the adapters for a framework"
	
	^ self allSubclasses
]

{ #category : #initialization }
SpToploAdapter >> adapt: aPresenter [

	super adapt: aPresenter.

	self adaptToploWidget
]

{ #category : #initialization }
SpToploAdapter >> adaptToploWidget [
	"Initialize and bind the widget to the model"

	self
		updateLayout;
		updateAll;
		addShortcuts;
		subscribeToPresenter;
		subscribeToWidget;
		addEventsTo: widget
]

{ #category : #'event installing' }
SpToploAdapter >> addAction: aBlock for: aBlEventClass on: anElement [
	"As with Morphic, the owners of my presenter do not receive the event, unless one of the actions sends wasHandled: false to it.
	The event is not consumed, because the widgets need it too: Bloc makes no click of a consumed mouse up, and a text does not always take the focus from a consumed mouse down."

	eventActions at: aBlEventClass ifPresent: [ :actions | ^ actions add: aBlock ].
	eventActions at: aBlEventClass put: (OrderedCollection with: aBlock).
	self subscribeToWidgetEvent: aBlEventClass on: anElement do: [ :event |
		event wasHandled ifFalse: [
			event wasHandled: true.
			(eventActions at: aBlEventClass) do: [ :action | action cull: event ] ] ]
]

{ #category : #initialization }
SpToploAdapter >> addKeyBindingsFromGroup: anActionGroup [

	anActionGroup asKMCategory allEntries keymaps do: [ :each |
		self
			bindKeyCombination: each shortcut
			toAction: each action ]
]

{ #category : #compatibility }
SpToploAdapter >> addShortcut: aBlShortcut [

	widget addShortcut: aBlShortcut
]

{ #category : #initialization }
SpToploAdapter >> addShortcuts [

	model internalActions ifNotNil: [ :actionGroup |
		self addKeyBindingsFromGroup: actionGroup ].
	model actions ifNotNil: [ :actionGroup |
		self addKeyBindingsFromGroup: actionGroup ].

	model contextKeyBindings ifNotNil: [ :aCategory |
		model actions ifNotNil: [
			Error signal: 'You are using contextKeyBindings: and actions: at the same time. Both mechanisms are mutually exclusive.' ].
		aCategory allEntries keymaps do: [ :each |
			self bindKeyCombination: each shortcut toAction: each action ] ]
]

{ #category : #adding }
SpToploAdapter >> addStyle: aString [
	"The presenter already has the new style, so apply them all again"

	self updateStyle
]

{ #category : #accessing }
SpToploAdapter >> backend [

	^ model application backend
]

{ #category : #compatibility }
SpToploAdapter >> bindKeyCombination: aKMKeyCombination toAction: aBlock [

	| shortcut |
	shortcut := BlShortcutWithAction new
		            combination: (aKMKeyCombination acceptVisitor: SpToploKMVisitor new);
		            action: aBlock;
		            yourself.
	shortcuts add: shortcut.
	self addShortcut: shortcut
]

{ #category : #'deferred message' }
SpToploAdapter >> defer: aBlockClosure [
	"Enqueue aBlockClosure in the space, which will be valued in next #pulse."

	widget enqueueTask: (BlTaskAction new
		 action: aBlockClosure;
		 yourself)
]

{ #category : #'drag and drop' }
SpToploAdapter >> dragEnabled: aBoolean [
	"Hook: only the items of a list can be dragged"

	
]

{ #category : #'drag and drop' }
SpToploAdapter >> dropEnabled: aBoolean [
	"Nothing to do: a list accepts a drop whatever this value is"

	
]

{ #category : #testing }
SpToploAdapter >> hasKeyboardFocus [

	^ (self eventHandlerReceiver: widget) isFocused
]

{ #category : #testing }
SpToploAdapter >> hasOwnWidth [
	"Answer whether the content of my widget gives it a width. Otherwise my widget only takes the width that it gets."

	^ true
]

{ #category : #'event installing' }
SpToploAdapter >> hasShortcutFor: aBlKeyDownEvent [

	| pressedKeys |
	pressedKeys := aBlKeyDownEvent target space keyboardProcessor buffer.
	^ shortcuts anySatisfy: [ :shortcut | shortcut matches: pressedKeys ]
]

{ #category : #initialization }
SpToploAdapter >> initialize [

	super initialize.

	widgetSubscriptions := IdentityDictionary new.
	presenterSubscriptions := IdentitySet new.
	eventActions := IdentityDictionary new.
	shortcuts := OrderedCollection new
]

{ #category : #'event installing' }
SpToploAdapter >> installEvent: anEvent [
	"Sent when a handler is added to a presenter that is already open"

	anEvent installOn: self target: (self eventHandlerReceiver: widget)
]

{ #category : #'event installing' }
SpToploAdapter >> installFocusLostEvent: anEvent to: anElement [

	self addAction: anEvent action for: BlBlurEvent on: anElement
]

{ #category : #'event installing' }
SpToploAdapter >> installFocusReceivedEvent: anEvent to: anElement [

	self addAction: anEvent action for: BlFocusEvent on: anElement
]

{ #category : #'event installing' }
SpToploAdapter >> installKeyDownEvent: anEvent to: anElement [
	"As with Morphic, the handlers do not receive the keys of a shortcut. Bloc looks for the shortcut after this event."

	self addAction: [ :event | (self hasShortcutFor: event) ifFalse: [ anEvent action cull: event ] ] for: BlKeyDownEvent on: anElement
]

{ #category : #'event installing' }
SpToploAdapter >> installKeyUpEvent: anEvent to: anElement [

	self addAction: anEvent action for: BlKeyUpEvent on: anElement
]

{ #category : #'event installing' }
SpToploAdapter >> installMouseDoubleClickEvent: anEvent to: anElement [

	self addAction: anEvent action for: BlDoubleClickEvent on: anElement
]

{ #category : #'event installing' }
SpToploAdapter >> installMouseDownEvent: anEvent to: anElement [

	self addAction: anEvent action for: BlMouseDownEvent on: anElement
]

{ #category : #'event installing' }
SpToploAdapter >> installMouseEnterEvent: anEvent to: anElement [

	self addAction: anEvent action for: BlMouseEnterEvent on: anElement
]

{ #category : #'event installing' }
SpToploAdapter >> installMouseLeaveEvent: anEvent to: anElement [

	self addAction: anEvent action for: BlMouseLeaveEvent on: anElement
]

{ #category : #'event installing' }
SpToploAdapter >> installMouseMoveEvent: anEvent to: anElement [

	self addAction: anEvent action for: BlMouseMoveEvent on: anElement
]

{ #category : #'event installing' }
SpToploAdapter >> installMouseUpEvent: anEvent to: anElement [

	self addAction: anEvent action for: BlMouseUpEvent on: anElement
]

{ #category : #testing }
SpToploAdapter >> isVisible [
	
	^ widget isVisible
]

{ #category : #compatibility }
SpToploAdapter >> removeKeyCombination: aKMKeyCombination [
	"The presenter already forgot this shortcut, so add the other ones again"

	self updateShortcuts
]

{ #category : #compatibility }
SpToploAdapter >> removeShortcut: aBlShortcut [

	widget removeShortcut: aBlShortcut
]

{ #category : #accessing }
SpToploAdapter >> removeStyle: aString [
	"The presenter does not have the style anymore, so apply the other ones again"

	self updateStyle
]

{ #category : #protocol }
SpToploAdapter >> showContextMenu [
	"Hook: only the widgets of the adapters that use SpToploTWithContextMenu have a context menu"

	
]

{ #category : #initialization }
SpToploAdapter >> subscribeToPresenter [
	"Subscribe to the presenter so the widget updates on every change announcement."

	model
		whenVisibleChangedDo: [ self updateVisible ];
		whenActionsChangedDo: [ self updateShortcuts ]
]

{ #category : #initialization }
SpToploAdapter >> subscribeToWidget [
	"Subscribe to certain widget events that require to trigger actions in the presenter (model).

	Important: avoid cycles in announcements that would produce an infinite loop."

]

{ #category : #events }
SpToploAdapter >> subscribeToWidgetEvent: aBlEventClass do: aBlock [

	^ self subscribeToWidgetEvent: aBlEventClass on: widget do: aBlock
]

{ #category : #events }
SpToploAdapter >> subscribeToWidgetEvent: aBlEventClass on: anElement do: aBlock [

	| handler |
	handler := BlEventHandler on: aBlEventClass do: aBlock.
	anElement addEventHandler: handler.
	widgetSubscriptions at: handler put: anElement.
	^ handler
]

{ #category : #accessing }
SpToploAdapter >> subscribedPresenters [

	^ presenterSubscriptions
]

{ #category : #protocol }
SpToploAdapter >> takeKeyboardFocus [

	widget requestFocus
]

{ #category : #releasing }
SpToploAdapter >> unsubscribe [

	self
		unsubscribeFromWidget;
		unsubscribeFromPresenter.
	super unsubscribe
]

{ #category : #initialization }
SpToploAdapter >> unsubscribeFromPresenter [

	self unsubscribeFromPresenters.

	model ifNotNil: [ :aPresenter |
		aPresenter hasAnnouncer ifTrue: [
			widget ifNotNil: [ aPresenter announcer unsubscribe: widget ].
			aPresenter announcer unsubscribe: self ] ]
]

{ #category : #initialization }
SpToploAdapter >> unsubscribeFromPresenters [

	presenterSubscriptions do: [ :eachPresenter | eachPresenter unsubscribe: self ].
	presenterSubscriptions removeAll
]

{ #category : #initialization }
SpToploAdapter >> unsubscribeFromWidget [

	widgetSubscriptions keysAndValuesDo: [ :handler :element |
		element removeEventHandler: handler ].

	widgetSubscriptions removeAll
]

{ #category : #initialization }
SpToploAdapter >> updateAll [
	"Apply all the presenter specifications to the backend widget.
	
	Expected to be sent during widget creation."

	self updateVisible
]

{ #category : #initialization }
SpToploAdapter >> updateLayout [

	widget matchParent
]

{ #category : #'updating widget' }
SpToploAdapter >> updateShortcuts [
	"The shortcuts of the previous actions must not work anymore"

	shortcuts do: [ :shortcut | self removeShortcut: shortcut ].
	shortcuts removeAll.
	self addShortcuts
]

{ #category : #'updating widget' }
SpToploAdapter >> updateStyle [
	"Hook: only the text of the widgets has a look for the styles"

	
]

{ #category : #'updating widget' }
SpToploAdapter >> updateVisible [

	widget visibility:
		(model isVisible
			ifTrue: [ BlVisibility visible ]
			ifFalse: [ BlVisibility gone ])
]

{ #category : #accessing }
SpToploAdapter >> widgetElement [

	^ widget
]

{ #category : #accessing }
SpToploAdapter >> widgetEventHandlers [

	^ widgetSubscriptions
]

{ #category : #accessing }
SpToploAdapter >> widgetSpace [

	^ widget space
]

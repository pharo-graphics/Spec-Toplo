"
I'm a Spec adapter for presenters that are adapter into a `BlSpace`.
"
Class {
	#name : #SpToploWindowLikeAdapter,
	#superclass : #SpToploAdapter,
	#category : #'Spec-Toplo-Adapters'
}

{ #category : #activation }
SpToploWindowLikeAdapter >> activate [

	widget toFront
]

{ #category : #API }
SpToploWindowLikeAdapter >> addPresenterIn: aBlSpace withSpecLayout: aSpExecutableLayout [

	model initialExtent ifNotNil: [ :extent |
		widget extent: extent ].

	self
		updateMenu;
		updateToolbar;
		updateContentWithSpecLayout: aSpExecutableLayout;
		updateStatusBar
]

{ #category : #accessing }
SpToploWindowLikeAdapter >> addShortcut: aBlShortcut [

	self widgetElement addShortcut: aBlShortcut
]

{ #category : #'window management' }
SpToploWindowLikeAdapter >> beep [
	"Bloc cannot play a sound, so make the window flash, as Morphic does."

	widget root
		opacity: 0.3;
		addAnimation: (BlOpacityAnimation new
			 opacity: 1;
			 duration: 150 milliSeconds;
			 yourself)
]

{ #category : #factory }
SpToploWindowLikeAdapter >> buildWidget [

	^ BlSpace new
		host: self backend host;
		root: self newRootElement;
		yourself
]

{ #category : #API }
SpToploWindowLikeAdapter >> centered [

	widget center
]

{ #category : #API }
SpToploWindowLikeAdapter >> centeredRelativeTo: aSpWindowPresenter [
	"Center the the window relative from another Bloc window. 
	The action is deferred becasue this method was sent from presenter during
	dialog initialization, when extent may not be set."

	self defer: [
		| referenceBlSpace deltaFromAnotherSpace |
		referenceBlSpace := aSpWindowPresenter adapter widget.

		deltaFromAnotherSpace :=
			(referenceBlSpace windowExtent - widget windowExtent) // 2.

		widget position: referenceBlSpace position + deltaFromAnotherSpace ]

]

{ #category : #API }
SpToploWindowLikeAdapter >> close [

	widget close
]

{ #category : #'submorphs - add/remove' }
SpToploWindowLikeAdapter >> delete [
	
	widget close.
	model application windowClosed: self
]

{ #category : #activation }
SpToploWindowLikeAdapter >> isDisplayed [

	^ widget isVisible
]

{ #category : #testing }
SpToploWindowLikeAdapter >> isMaximized [

	^ widget maximized
]

{ #category : #testing }
SpToploWindowLikeAdapter >> isMinimized [

	^ widget minimized
]

{ #category : #testing }
SpToploWindowLikeAdapter >> isTopWindow [

	^ widget isFocused
]

{ #category : #'window management' }
SpToploWindowLikeAdapter >> maximize [

	widget maximize
]

{ #category : #'window management' }
SpToploWindowLikeAdapter >> minimize [

	widget minimize
]

{ #category : #'window management' }
SpToploWindowLikeAdapter >> moveTo: aPoint [

	widget position: aPoint
]

{ #category : #hook }
SpToploWindowLikeAdapter >> newRootElement [

	^ self subclassResponsibility
]

{ #category : #'event handling' }
SpToploWindowLikeAdapter >> onSpaceClosed [

	self unsubscribe.

	model ifNotNil: [
		model
			windowIsClosing;
			windowClosed ]
]

{ #category : #'event handling' }
SpToploWindowLikeAdapter >> onSpaceShown [

	self defer: [
		model isClosed ifFalse: [
			model initialPosition ifNotNil: [ :position |
				widget position: position ].
			model isCentered ifTrue: [ self centered ] ] ]
]

{ #category : #API }
SpToploWindowLikeAdapter >> open [
	"Enqueue opening the window after next universe pulse. 
	See #onSpaceShown for posterior initialization."

	widget show
]

{ #category : #'instance creation' }
SpToploWindowLikeAdapter >> openSync [
	"Open a space. When this method returns, the space is opened (or an error ocurred)."

	| aSemaphore |
	aSemaphore := Semaphore new.
	widget when: BlSpaceShownEvent doOnce: [ :event | aSemaphore signal ].

	widget show.

	"Wait until the space in actually opened by the host universe process."
	aSemaphore wait: 1 second
]

{ #category : #protocol }
SpToploWindowLikeAdapter >> openWithDeferredAction: aBlockClosure [

	Toplo defaultThemeClass ifNil: [
		widget space toTheme: self theme toTheme ].

	model windowIsOpening.

	self open.
	self defer: aBlockClosure
]

{ #category : #API }
SpToploWindowLikeAdapter >> rebuildWithSpecLayout: aSpecLayout [

	self updateContentWithSpecLayout: aSpecLayout
]

{ #category : #accessing }
SpToploWindowLikeAdapter >> removeShortcut: aBlShortcut [

	self widgetElement removeShortcut: aBlShortcut
]

{ #category : #'window management' }
SpToploWindowLikeAdapter >> resize: aPoint [

	widget extent: aPoint
]

{ #category : #'window management' }
SpToploWindowLikeAdapter >> restore [

	widget show
]

{ #category : #accessing }
SpToploWindowLikeAdapter >> size [

	^ widget extent
]

{ #category : #initialization }
SpToploWindowLikeAdapter >> subscribeToPresenter [

	super subscribeToPresenter.

	model
		whenDecorationsChangedDo: [ self updateDecorationsAsBorderless ];
		whenResizableChangedDo: [ self updateResizable ];
		whenToolbarChangedDo: [ self updateToolbar ]
]

{ #category : #initialization }
SpToploWindowLikeAdapter >> subscribeToWidget [

	super subscribeToWidget.
	self
		subscribeToWidgetEvent: BlSpaceClosedEvent do: [ self onSpaceClosed ];
		subscribeToWidgetEvent: BlSpaceShownEvent do: [ self onSpaceShown ]
]

{ #category : #API }
SpToploWindowLikeAdapter >> title: aString [ 

	widget title: aString
]

{ #category : #initialization }
SpToploWindowLikeAdapter >> updateAll [
	"Important: this update is done BEFORE window's initializeWindow:"

	self
		updateDecorationsAsBorderless;
		updateResizable
]

{ #category : #accessing }
SpToploWindowLikeAdapter >> updateContentWithSpecLayout: aSpExecutableLayout [
	"Build the presenter of the window, and establish the Toplo widget as content of the window. The current content is removed first: building with a new layout sets the layout of the presenter, and the presenter must not replace an element that is still shown."

	widget root content: BlElement new.
	widget root content: (model presenter buildWithLayout: aSpExecutableLayout)
]

{ #category : #accessing }
SpToploWindowLikeAdapter >> updateDecorationsAsBorderless [
	
	widget borderless: model hasDecorations not
]

{ #category : #initialization }
SpToploWindowLikeAdapter >> updateLayout [
	"Do nothing on the `BlSpace`."
]

{ #category : #'widget creation' }
SpToploWindowLikeAdapter >> updateMenu [

	model hasMenu ifFalse: [
		^ widget root removeMenu ].

	"Build new Toplo menu from presenter spec and set it."	
	widget root menu: model menu buildWithSpecAsPopup

]

{ #category : #'updating widget' }
SpToploWindowLikeAdapter >> updateResizable [

	widget resizable: model isResizable
]

{ #category : #'widget creation' }
SpToploWindowLikeAdapter >> updateStatusBar [
	"Inspired on SpAbstractMorphicWindowAdapter>>#addStatusBarTo:"

	model statusbar ifNil: [ ^ widget root removeStatusBar ].
	widget root statusBar: model statusbar build
]

{ #category : #'widget creation' }
SpToploWindowLikeAdapter >> updateToolbar [

	"Inspired on SpAbstractMorphicWindowAdapter>>#setToolbarTo:"

	model hasToolbar ifFalse: [ ^ widget root removeToolbar ].

	"Build new Toplo toolbar from presenter spec and set it."
	widget root toolbar: model toolbar build
]

{ #category : #'updating widget' }
SpToploWindowLikeAdapter >> updateVisible [

	model isVisible
		ifTrue: [ widget show ]
		ifFalse: [ widget close ]
]

{ #category : #accessing }
SpToploWindowLikeAdapter >> widgetElement [

	^ widget root
]

{ #category : #accessing }
SpToploWindowLikeAdapter >> widgetSpace [

	^ widget
]

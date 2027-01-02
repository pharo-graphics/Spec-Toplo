Trait {
	#name : #SpToploTWithContextMenu,
	#category : #'Spec-Toplo-Adapters'
}

{ #category : #'updating widget' }
SpToploTWithContextMenu >> fillContextMenu: aContextMenu [

	| aMenuPresenter aMenuWidget |
	aMenuPresenter := self menuPresenterIfAbsent: [ ^ self ].

	aMenuWidget := aMenuPresenter owner: self model; build.

	aContextMenu addAllItems: aMenuWidget items
]

{ #category : #'updating widget' }
SpToploTWithContextMenu >> menuPresenterIfAbsent: aBlock [

	| aMenuPresenter |
	self model actions ifNotNil: [ :actions |
		aMenuPresenter := self model newMenu.
		aMenuPresenter fillWith: actions ].
	self model contextMenu ifNotNil: [ :aContextMenuValuable |
		self model actions ifNotNil: [
			Error signal: 'You are using contextMenu: and actions: at the same time. Both mechanisms are mutually exclusive.' ].
		aMenuPresenter := aContextMenuValuable value ].

	^ aMenuPresenter ifNil: [ aBlock value ]
]

{ #category : #'updating widget' }
SpToploTWithContextMenu >> resetTextStyleOf: aContextMenu [
	"A menu inherits the tokens of the widget that opens it. The style of a widget is for its own text, so the menu takes the font and the color used around this widget."

	#( #'font-name' #'font-size' #'font-weight-attribute' #'color-text' ) do: [ :token | aContextMenu addTokenNamed: token withValue: (self widget parent valueOfTokenNamed: token) ]
]

{ #category : #protocol }
SpToploTWithContextMenu >> showContextMenu [
	"Open the menu that a right click opens, at the center of my widget. Nothing opens when this menu has no entry."

	self widget ensuredContextMenuManager popupEvent: (BlMouseDownEvent new
		 position: self widget boundsInSpace center;
		 currentTarget: self widget;
		 yourself)
]

{ #category : #'updating widget' }
SpToploTWithContextMenu >> updateMenu [
	"Some presenters with context menu send this message to their adapters."

	self widget contextMenuBuilder: [ :aContextMenu :request |
		self
			resetTextStyleOf: aContextMenu;
			fillContextMenu: aContextMenu ]
]

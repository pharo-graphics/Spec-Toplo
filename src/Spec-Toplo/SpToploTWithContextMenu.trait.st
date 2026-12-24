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

{ #category : #protocol }
SpToploTWithContextMenu >> showContextMenu [
	"Open the menu that a right click opens, at the center of my widget"

	(self model actions isNil and: [ self model contextMenu isNil ]) ifTrue: [ ^ self ].
	self widget ensuredContextMenuManager popupEvent: (BlMouseDownEvent new
		 position: self widget boundsInSpace center;
		 currentTarget: self widget;
		 yourself)
]

{ #category : #'updating widget' }
SpToploTWithContextMenu >> updateMenu [
	"Some presenters with context menu send this message to their adapters."

	self widget contextMenuBuilder: [ :aContextMenu :request |
		self fillContextMenu: aContextMenu ]
]

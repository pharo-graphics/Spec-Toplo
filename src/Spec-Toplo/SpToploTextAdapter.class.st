"
I'm a Spec adapter for `SpTextPresenter`.
"
Class {
	#name : #SpToploTextAdapter,
	#superclass : #SpToploAbstractTextAdapter,
	#category : #'Spec-Toplo-Adapters'
}

{ #category : #'accessing - text' }
SpToploTextAdapter >> appendText: aString [

	widget text append: aString asRopedText
]

{ #category : #factory }
SpToploTextAdapter >> buildWidget [

	^ ToAlbum new
]

{ #category : #'accessing widget' }
SpToploTextAdapter >> copyText [
	"As with Morphic, copy the line of the cursor when nothing is selected."

	widget editor hasSelection ifFalse: [ self selectLine ].
	widget editor copySelected
]

{ #category : #accessing }
SpToploTextAdapter >> cursorPosition [

	| text cursorIndex lineNumber lineStart |
	text := widget text asString.
	cursorIndex := widget cursor position + 1.
	lineNumber := 1.
	lineStart := 1.

	text lineIndicesDo: [ :start :endWithoutDelimiters :end |
			cursorIndex <= end ifTrue: [
				^ (cursorIndex min: endWithoutDelimiters + 1) - start + 1
				  @ lineNumber ].
			lineNumber := lineNumber + 1.
			lineStart := end + 1 ].

	^ cursorIndex - lineStart + 1 @ lineNumber
]

{ #category : #'accessing widget' }
SpToploTextAdapter >> cutText [
	"As with Morphic, cut the line of the cursor when nothing is selected."

	model isEditable ifFalse: [ ^ self ].
	widget editor hasSelection ifFalse: [ self selectLine ].
	widget editor cutSelected
]

{ #category : #'updating widget' }
SpToploTextAdapter >> editionCommandsGroup [
	"Album cannot search in a text, so I remove the search commands. I also remove the commands that change the text when the user cannot edit it."

	| group editionGroup |
	group := model editionCommandsGroup.
	group unregister: group / 'Search commands'.
	model isEditable ifTrue: [ ^ group ].
	editionGroup := group / 'Selection edition commands'.
	{
		SpTextCutCommand.
		SpTextPasteCommand.
		SpTextSelectAndPasteCommand } do: [ :commandClass | editionGroup unregister: editionGroup / commandClass defaultName ].
	^ group
]

{ #category : #'updating widget' }
SpToploTextAdapter >> menuActions [

	| group |
	group := SpActionGroup new beRoot.
	model actions ifNotNil: [ :actions | group add: actions beRoot ].
	model hasEditionContextMenu ifTrue: [ group add: self editionCommandsGroup ].
	^ group
]

{ #category : #'updating widget' }
SpToploTextAdapter >> menuPresenterIfAbsent: aBlock [
	"The edition entries follow the actions of the application, but a context menu of the application replaces them."

	model contextMenu ifNotNil: [ ^ super menuPresenterIfAbsent: aBlock ].
	^ model newMenu
		  fillWith: self menuActions;
		  yourself
]

{ #category : #'accessing widget' }
SpToploTextAdapter >> pasteText [

	model isEditable ifTrue: [ widget editor paste ]
]

{ #category : #'accessing widget' }
SpToploTextAdapter >> selectAndPasteText [
	"Let the user choose one of the texts that were copied recently."

	| dialog |
	(model isEditable and: [ Clipboard hasRecentClippings ]) ifFalse: [ ^ self ].
	dialog := model application newSelect
		          title: 'Paste...';
		          items: Clipboard recentClippings copy;
		          display: [ :text | text asString contractTo: 50 ];
		          yourself.
	(dialog openModalWithParent: model window) ifNotNil: [ :text |
		Clipboard clipboardText: text.
		self pasteText ]
]

{ #category : #'accessing widget' }
SpToploTextAdapter >> setWidgetText: aText [
	"Forget the former changes, whereas a text field keeps them: the user can only undo this one."

	self clearUndoManager.
	super setWidgetText: aText
]

{ #category : #protocol }
SpToploTextAdapter >> takeKeyboardFocus [

	self flag: #toBeImplemented
]

{ #category : #initialization }
SpToploTextAdapter >> updateAll [

	super updateAll.
	model hasUndoRedoHistory ifFalse: [ widget editor history: SpToploNullTextEditorHistory new ]
]

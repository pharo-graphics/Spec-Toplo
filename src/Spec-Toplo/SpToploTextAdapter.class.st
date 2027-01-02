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
		  layout: (SpToploDefaultHeightLayout defaultHeight: 40);
		  yourself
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

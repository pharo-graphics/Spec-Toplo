"
I am the history of a text editor that cannot undo: I forget each change.

An adapter gives me to its editor when its `SpTextPresenter` is `withoutUndoRedoHistory`, or when its `SpTextInputFieldPresenter` is a password.
"
Class {
	#name : #SpToploNullTextEditorHistory,
	#superclass : #AlbTextEditorHistory,
	#category : #'Spec-Toplo-Widgets'
}

{ #category : #adding }
SpToploNullTextEditorHistory >> addCommand: aCommand [
	"Do nothing"
]

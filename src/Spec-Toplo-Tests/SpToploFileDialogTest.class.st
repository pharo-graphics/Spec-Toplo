Class {
	#name : #SpToploFileDialogTest,
	#superclass : #SpToploAbstractAdapterTest,
	#instVars : [
		'fileSystem'
	],
	#category : #'Spec-Toplo-Tests-Adapters'
}

{ #category : #running }
SpToploFileDialogTest >> newFileDialog [

	^ (SpFileDialog newApplication: application)
		  path: fileSystem root;
		  yourself
]

{ #category : #running }
SpToploFileDialogTest >> setUp [

	super setUp.
	fileSystem := FileSystem memory.
	(fileSystem / 'drawing.png') ensureCreateFile
]

{ #category : #tests }
SpToploFileDialogTest >> testCancelTheDialogAnswersNil [

	| file |
	SpWindowSimulateOpenModal value: [ :window | window triggerCancelAction ] during: [ file := self newFileDialog openModal ].
	self assert: file isNil
]

{ #category : #tests }
SpToploFileDialogTest >> testChooseAFileAnswersIt [

	| file |
	SpWindowSimulateOpenModal
		value: [ :window |
			window presenter selectFile: fileSystem / 'drawing.png'.
			window triggerOkAction ]
		during: [ file := self newFileDialog openModal ].
	self assert: file equals: fileSystem / 'drawing.png'
]

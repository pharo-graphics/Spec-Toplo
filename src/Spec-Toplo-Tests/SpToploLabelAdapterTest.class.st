"
I test the Toplo adapter of `SpLabelPresenter`.
"
Class {
	#name : #SpToploLabelAdapterTest,
	#superclass : #SpToploAbstractAdapterTest,
	#category : #'Spec-Toplo-Tests-Adapters'
}

{ #category : #tests }
SpToploLabelAdapterTest >> testDisplayBackgroundColorReceivesTheLabel [

	| presenter |
	presenter := SpLabelPresenter new
		             application: application;
		             label: 'Failed';
		             displayBackgroundColor: [ :label | label = 'Failed' ifTrue: [ Color red ] ];
		             yourself.
	presenter open.
	self assert: presenter adapter backgroundColor equals: Color red
]

{ #category : #tests }
SpToploLabelAdapterTest >> testWrap [

	| label |
	label := SpLabelPresenter newApplication: application.
	label
		label: 'Pharo';
		beWrap.
	label build.
	self assert: label adapter widget isWrap.
	label beNotWrap.
	self deny: label adapter widget isWrap
]

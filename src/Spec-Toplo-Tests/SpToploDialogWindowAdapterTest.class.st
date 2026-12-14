"
I test that a dialog window answers to the same window messages as any other window.
"
Class {
	#name : #SpToploDialogWindowAdapterTest,
	#superclass : #SpToploAbstractAdapterTest,
	#instVars : [
		'window'
	],
	#category : #'Spec-Toplo-Tests-Adapters'
}

{ #category : #running }
SpToploDialogWindowAdapterTest >> setUp [

	super setUp.
	window := (SpLabelPresenter newApplication: application)
		          label: 'A label in a dialog';
		          openDialog.
	self waitUntilUIRedrawed
]

{ #category : #tests }
SpToploDialogWindowAdapterTest >> testIsDisplayed [

	self assert: window isDisplayed.
	window close.
	self deny: window isDisplayed
]

{ #category : #tests }
SpToploDialogWindowAdapterTest >> testMaximize [

	self deny: window isMaximized.
	window maximize.
	self assert: window isMaximized
]

{ #category : #tests }
SpToploDialogWindowAdapterTest >> testMinimize [

	self deny: window isMinimized.
	window minimize.
	self assert: window isMinimized
]

{ #category : #tests }
SpToploDialogWindowAdapterTest >> testResize [

	window resize: 320 @ 240.
	self waitUntilUIRedrawed.
	self assert: window adapter widgetSpace extent equals: 320 @ 240
]

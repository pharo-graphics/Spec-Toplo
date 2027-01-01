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
SpToploDialogWindowAdapterTest >> testBeNotResizable [

	self assert: window adapter widgetSpace isResizable.
	window beNotResizable.
	self deny: window adapter widgetSpace isResizable.
	window beResizable.
	self assert: window adapter widgetSpace isResizable
]

{ #category : #tests }
SpToploDialogWindowAdapterTest >> testBeNotResizableBeforeOpening [

	window := (SpLabelPresenter newApplication: application) asDialogWindow
		          beNotResizable;
		          open.
	self waitUntilUIRedrawed.
	self deny: window adapter widgetSpace isResizable
]

{ #category : #tests }
SpToploDialogWindowAdapterTest >> testBeepFlashesTheWindow [

	| root |
	root := window adapter widgetSpace root.
	window adapter widgetSpace deferAndSettle: [
		window beep.
		self assert: root opacity < 1 ].
	self assert: root opacity equals: 1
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
SpToploDialogWindowAdapterTest >> testMoveTo [

	window moveTo: 30 @ 40.
	self waitUntilUIRedrawed.
	self assert: window adapter widgetSpace position equals: 30 @ 40
]

{ #category : #tests }
SpToploDialogWindowAdapterTest >> testRebuildWithSpecLayout [

	| presenter before after |
	presenter := SpPresenter newApplication: application.
	before := presenter newLabel.
	after := presenter newLabel.
	presenter layout: (SpBoxLayout newTopToBottom
		 add: before;
		 yourself).
	window := presenter openDialog.
	self waitUntilUIRedrawed.
	window rebuildWithSpecLayout: (SpBoxLayout newTopToBottom
		 add: after;
		 yourself).
	self waitUntilUIRedrawed.
	self assert: after adapter widget space identicalTo: window adapter widgetSpace.
	self deny: before adapter widget isAttachedToSceneGraph
]

{ #category : #tests }
SpToploDialogWindowAdapterTest >> testRebuildWithSpecLayoutAfterANewLayout [

	| presenter label |
	presenter := SpPresenter newApplication: application.
	label := presenter newLabel.
	presenter layout: (SpBoxLayout newTopToBottom
		 add: presenter newLabel;
		 yourself).
	window := presenter openDialog.
	presenter layout: (SpBoxLayout newTopToBottom
		 add: presenter newLabel;
		 yourself).
	window rebuildWithSpecLayout: (SpBoxLayout newTopToBottom
		 add: label;
		 yourself).
	self waitUntilUIRedrawed.
	self assert: label adapter widget space identicalTo: window adapter widgetSpace
]

{ #category : #tests }
SpToploDialogWindowAdapterTest >> testResize [

	window resize: 320 @ 240.
	self waitUntilUIRedrawed.
	self assert: window adapter widgetSpace extent equals: 320 @ 240
]

{ #category : #tests }
SpToploDialogWindowAdapterTest >> testSize [

	window resize: 320 @ 240.
	self waitUntilUIRedrawed.
	self assert: window size equals: 320 @ 240
]

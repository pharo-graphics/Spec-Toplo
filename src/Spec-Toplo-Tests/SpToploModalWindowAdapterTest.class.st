Class {
	#name : #SpToploModalWindowAdapterTest,
	#superclass : #SpToploAbstractAdapterTest,
	#instVars : [
		'presenter',
		'dialog'
	],
	#category : #'Spec-Toplo-Tests-Adapters'
}

{ #category : #running }
SpToploModalWindowAdapterTest >> setUp [

	super setUp.
	presenter := SpTextInputFieldPresenter newApplication: application.
	dialog := presenter asModalWindow
]

{ #category : #tests }
SpToploModalWindowAdapterTest >> testForceOpenNonModalDoesNotWait [

	SpWindowForceOpenNonModal during: [ dialog open ].
	self waitUntilUIRedrawed.
	self assert: dialog isDisplayed
]

{ #category : #tests }
SpToploModalWindowAdapterTest >> testOpenBlockedDialogWaitsUntilItIsClosed [

	dialog := presenter asBlockedDialogWindow.
	presenter whenDisplayDo: [ dialog triggerOkAction ].
	dialog open.
	self assert: dialog isOk.
	self deny: dialog isDisplayed
]

{ #category : #tests }
SpToploModalWindowAdapterTest >> testOpenWaitsUntilTheDialogIsClosed [

	presenter whenDisplayDo: [ dialog triggerOkAction ].
	dialog open.
	self assert: dialog isOk.
	self deny: dialog isDisplayed
]

{ #category : #tests }
SpToploModalWindowAdapterTest >> testOpenWaitsWithoutStoppingTheOtherWindows [
	"The dialog is opened by the process that draws the windows, as in the action of a button."

	| window isOkAfterOpening |
	window := (SpLabelPresenter newApplication: application) open.
	self waitUntilUIRedrawed.
	presenter whenDisplayDo: [ dialog triggerOkAction ].
	window adapter widgetSpace defer: [
		dialog open.
		isOkAfterOpening := dialog isOk ].
	window adapter widgetSpace waitUntilTrue: [ isOkAfterOpening isNotNil ] forDuration: 2 seconds.
	self assert: isOkAfterOpening
]

{ #category : #tests }
SpToploModalWindowAdapterTest >> testSimulateOpenModal [

	SpWindowSimulateOpenModal
		value: [ :aDialogPresenter |
			aDialogPresenter presenter text: 'Simulated'.
			aDialogPresenter beOk ]
		during: [ dialog open ].
	self assert: dialog isOk.
	self assert: presenter text equals: 'Simulated'.
	self waitUntilUIRedrawed.
	self deny: dialog isDisplayed
]

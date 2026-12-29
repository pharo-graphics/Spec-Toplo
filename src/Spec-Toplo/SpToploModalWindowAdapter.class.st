"
I'm a Spec adapter for `SpModalWindowPresenter`.
"
Class {
	#name : #SpToploModalWindowAdapter,
	#superclass : #SpToploDialogWindowAdapter,
	#category : #'Spec-Toplo-Adapters'
}

{ #category : #testing }
SpToploModalWindowAdapter >> isDisplayed [
	^ widget isOpened 
]

{ #category : #opening }
SpToploModalWindowAdapter >> openWithDeferredAction: aBlock [

	SpWindowForceOpenNonModal value ifTrue: [ ^ super openWithDeferredAction: aBlock ].
	SpWindowSimulateOpenModal value ifNotNil: [ :simulation |
		super openWithDeferredAction: aBlock.
		simulation value: model.
		^ model close ].
	self waitUntilClosedAfter: [ super openWithDeferredAction: aBlock ]
]

{ #category : #private }
SpToploModalWindowAdapter >> waitUntilClosedAfter: aBlock [
	"The process that draws the windows cannot wait, so another one replaces it, as Bloc does when it opens a debugger."

	| closed |
	closed := Semaphore new.
	widget addEventHandlerOn: BlSpaceClosedEvent doOnce: [ closed signal ].
	aBlock value.
	widget host isPulseProcessActive ifTrue: [ widget host pulseLoop basicStart ].
	closed wait
]

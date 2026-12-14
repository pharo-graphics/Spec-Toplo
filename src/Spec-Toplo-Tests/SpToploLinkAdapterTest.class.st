"
I test the Toplo adapter of `SpLinkPresenter`.
"
Class {
	#name : #SpToploLinkAdapterTest,
	#superclass : #SpToploAbstractAdapterTest,
	#category : #'Spec-Toplo-Tests-Adapters'
}

{ #category : #tests }
SpToploLinkAdapterTest >> testClickPerformsTheAction [

	| link clicked |
	clicked := false.
	link := SpLinkPresenter newApplication: application.
	link
		label: 'Pharo';
		action: [ clicked := true ].
	link open.
	self waitUntilUIRedrawed.
	link adapter clicked.
	self assert: clicked
]

{ #category : #tests }
SpToploLinkAdapterTest >> testShowsTheLabel [

	| link |
	link := SpLinkPresenter newApplication: application.
	link label: 'Pharo'.
	link build.
	self assert: link adapter label equals: 'Pharo'.
	link label: 'Bloc'.
	self assert: link adapter label equals: 'Bloc'
]

{ #category : #tests }
SpToploLinkAdapterTest >> testWrap [

	| link |
	link := SpLinkPresenter newApplication: application.
	link label: 'Pharo'.
	link build.
	link adapter canWrap ifFalse: [ ^ self skip: 'SpLinkPresenter has no wrapping in this version of Spec.' ].
	link beWrap.
	self assert: link adapter widget isWrap.
	link beNotWrap.
	self deny: link adapter widget isWrap
]

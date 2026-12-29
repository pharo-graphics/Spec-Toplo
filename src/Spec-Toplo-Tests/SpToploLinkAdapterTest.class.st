Class {
	#name : #SpToploLinkAdapterTest,
	#superclass : #SpToploAbstractAdapterTest,
	#instVars : [
		'link'
	],
	#category : #'Spec-Toplo-Tests-Adapters'
}

{ #category : #running }
SpToploLinkAdapterTest >> setUp [

	super setUp.
	link := (SpLinkPresenter newApplication: application)
		        label: 'Text';
		        yourself
]

{ #category : #tests }
SpToploLinkAdapterTest >> testClickPerformsTheActionGivenAfterTheOpening [

	| actions |
	actions := OrderedCollection new.
	link action: [ actions add: #first ].
	link open.
	self waitUntilUIRedrawed.
	link action: [ actions add: #second ].
	link adapter clicked.
	self assert: actions asArray equals: #( #second )
]

{ #category : #tests }
SpToploLinkAdapterTest >> testDisplayColorWinsOverTheColorOfTheLink [

	link displayColor: [ :text | text = 'Error' ifTrue: [ Color red ] ].
	link open.
	self waitUntilUIRedrawed.
	self assert: (backend colorOfTextWith: link adapter textAttributes) equals: link adapter theme urlColor.

	link label: 'Error'.
	self waitUntilUIRedrawed.
	self assert: (backend colorOfTextWith: link adapter textAttributes) equals: Color red
]

{ #category : #tests }
SpToploLinkAdapterTest >> testLinkHasItsOwnColor [

	link color: Color purple.
	link open.
	self waitUntilUIRedrawed.
	self assert: (backend colorOfTextWith: link adapter textAttributes) equals: Color purple
]

{ #category : #tests }
SpToploLinkAdapterTest >> testLinkWithoutLabelIsEmpty [

	link := SpLinkPresenter newApplication: application.
	link open.
	self waitUntilUIRedrawed.
	self assertEmpty: link adapter label
]

{ #category : #tests }
SpToploLinkAdapterTest >> testOwnerDoesNotReceiveAClickOnTheLink [

	| owner received |
	received := OrderedCollection new.
	link action: [ received add: #action ].
	owner := SpPresenter newApplication: application.
	owner layout: (SpBoxLayout newTopToBottom
		 add: link expand: false;
		 yourself).
	owner eventHandler whenMouseDownDo: [ received add: #down ].
	owner open.
	self waitUntilUIRedrawed.
	link adapter clicked.
	self assert: received asArray equals: #( action )
]

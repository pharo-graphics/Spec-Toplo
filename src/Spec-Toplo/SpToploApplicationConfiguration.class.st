"
I am a generic configuration for Spec-Toplo applications.
"
Class {
	#name : #SpToploApplicationConfiguration,
	#superclass : #SpApplicationConfiguration,
	#instVars : [
		'styleSheet'
	],
	#category : #'Spec-Toplo-Base'
}

{ #category : #adding }
SpToploApplicationConfiguration >> addStyleSheet: aStyleSheet [

	styleSheet := self styleSheet , aStyleSheet
]

{ #category : #adding }
SpToploApplicationConfiguration >> addStyleSheetFromString: aString [

	self addStyleSheet: (SpStyleVariableSTONReader fromString: aString)
]

{ #category : #accessing }
SpToploApplicationConfiguration >> styleSheet [

	^ styleSheet ifNil: [ styleSheet := SpStyle defaultStyleSheet copy ]
]

{ #category : #accessing }
SpToploApplicationConfiguration >> styleSheet: aStyleSheet [

	styleSheet := aStyleSheet
]

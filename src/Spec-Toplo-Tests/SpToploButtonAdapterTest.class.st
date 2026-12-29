"
I test the place of the label in a button.
"
Class {
	#name : #SpToploButtonAdapterTest,
	#superclass : #SpToploAbstractAdapterTest,
	#instVars : [
		'button'
	],
	#category : #'Spec-Toplo-Tests-Adapters'
}

{ #category : #helpers }
SpToploButtonAdapterTest >> assertLabelIsCentered [

	| widget |
	widget := button adapter widget.
	self assert: widget label boundsInSpace asRectangle center x equals: widget boundsInSpace asRectangle center x
]

{ #category : #running }
SpToploButtonAdapterTest >> setUp [

	| presenter |
	super setUp.
	presenter := SpPresenter newApplication: application.
	button := presenter newButton
		          label: 'Ok';
		          yourself.
	presenter layout: (SpBoxLayout newLeftToRight
		 add: button expand: false;
		 yourself).
	presenter open.
	self waitUntilUIRedrawed
]

{ #category : #tests }
SpToploButtonAdapterTest >> testLabelIsCentered [

	self assertLabelIsCentered
]

{ #category : #tests }
SpToploButtonAdapterTest >> testLabelIsCenteredOnceTheIconIsRemoved [

	button iconName: #smallOk.
	button icon: nil.
	self waitUntilUIRedrawed.
	self assertLabelIsCentered
]

"
I test two associated toggle buttons: when one is pressed, the other one is released.
I also test the action, the icon and the place of the label of a toggle button.
"
Class {
	#name : #SpToploToggleButtonAdapterTest,
	#superclass : #SpToploAbstractAdapterTest,
	#instVars : [
		'button',
		'otherButton',
		'statesOfRuns'
	],
	#category : #'Spec-Toplo-Tests-Adapters'
}

{ #category : #helpers }
SpToploToggleButtonAdapterTest >> assertLabelIsCentered [

	| widget |
	widget := button adapter widget.
	self assert: widget label boundsInSpace asRectangle center x equals: widget boundsInSpace asRectangle center x
]

{ #category : #helpers }
SpToploToggleButtonAdapterTest >> assertOnlyTheOtherButtonIsPressed [

	self deny: button state.
	self deny: button adapter widget checked.
	self assert: otherButton state.
	self assert: otherButton adapter widget checked
]

{ #category : #running }
SpToploToggleButtonAdapterTest >> setUp [

	| presenter |
	super setUp.
	statesOfRuns := OrderedCollection new.
	presenter := SpPresenter newApplication: application.
	button := presenter newToggleButton.
	button
		label: 'Ok';
		action: [ :state | statesOfRuns add: state ].
	otherButton := presenter newToggleButton.
	button associatedToggleButtons: { otherButton }.
	presenter layout: (SpBoxLayout newLeftToRight
		 add: button;
		 add: otherButton;
		 yourself).
	presenter open.
	self waitUntilUIRedrawed
]

{ #category : #tests }
SpToploToggleButtonAdapterTest >> testActionThatRefusesTheNewState [

	button action: [ button state: false ].
	button adapter widget eventSimulator click.
	self deny: button state.
	self deny: button adapter widget checked
]

{ #category : #tests }
SpToploToggleButtonAdapterTest >> testClickReleasesTheAssociatedButton [

	button adapter widget eventSimulator click.
	otherButton adapter widget eventSimulator click.
	self assertOnlyTheOtherButtonIsPressed
]

{ #category : #tests }
SpToploToggleButtonAdapterTest >> testClickReleasesTheAssociatedButtonWithoutRunningItsAction [

	button state: true.
	otherButton adapter widget eventSimulator click.
	self assertOnlyTheOtherButtonIsPressed.
	self assertEmpty: statesOfRuns
]

{ #category : #tests }
SpToploToggleButtonAdapterTest >> testClickRunsTheActionWithTheNewState [

	button adapter widget eventSimulator click.
	self assert: statesOfRuns asArray equals: #( true ).

	button adapter widget eventSimulator click.
	self assert: statesOfRuns asArray equals: #( true false )
]

{ #category : #tests }
SpToploToggleButtonAdapterTest >> testIconGivenOnceTheWindowIsOpenedIsShown [

	| icon |
	icon := button iconNamed: #smallOk.
	button icon: icon.
	self assert: button adapter widget icon innerFormImage identicalTo: icon
]

{ #category : #tests }
SpToploToggleButtonAdapterTest >> testLabelIsCentered [

	self assertLabelIsCentered
]

{ #category : #tests }
SpToploToggleButtonAdapterTest >> testLabelIsCenteredOnceTheIconIsRemoved [

	button icon: (button iconNamed: #smallOk).
	button icon: nil.
	self waitUntilUIRedrawed.
	self assertLabelIsCentered
]

{ #category : #tests }
SpToploToggleButtonAdapterTest >> testOpeningAPressedButtonDoesNotRunTheAction [

	| pressedButton |
	pressedButton := application instantiate: SpToggleButtonPresenter.
	pressedButton
		state: true;
		action: [ :state | statesOfRuns add: state ];
		open.
	self waitUntilUIRedrawed.
	self assert: pressedButton adapter widget checked.
	self assertEmpty: statesOfRuns
]

{ #category : #tests }
SpToploToggleButtonAdapterTest >> testStateGivenByTheProgramDoesNotRunTheAction [

	button state: true.
	self assert: button adapter widget checked.
	self assertEmpty: statesOfRuns
]

{ #category : #tests }
SpToploToggleButtonAdapterTest >> testStateGivenByTheProgramReleasesTheAssociatedButton [

	button state: true.
	otherButton state: true.
	self assertOnlyTheOtherButtonIsPressed
]

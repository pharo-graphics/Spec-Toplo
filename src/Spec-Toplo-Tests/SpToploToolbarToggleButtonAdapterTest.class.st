Class {
	#name : #SpToploToolbarToggleButtonAdapterTest,
	#superclass : #SpToploAbstractAdapterTest,
	#instVars : [
		'button',
		'statesOfRuns',
		'otherButton'
	],
	#category : #'Spec-Toplo-Tests-Adapters'
}

{ #category : #helpers }
SpToploToolbarToggleButtonAdapterTest >> assertOnlyTheOtherButtonIsPressed [

	self deny: button state.
	self deny: button adapter widget checked.
	self assert: otherButton state.
	self assert: otherButton adapter widget checked
]

{ #category : #running }
SpToploToolbarToggleButtonAdapterTest >> setUp [

	| presenter |
	super setUp.
	statesOfRuns := OrderedCollection new.
	presenter := SpPresenter newApplication: application.
	button := presenter newToolbarToggleButton.
	button
		label: 'Toggle';
		action: [ :toggleButton | statesOfRuns add: toggleButton state ].
	otherButton := presenter newToolbarToggleButton.
	button associatedToggleButtons: { otherButton }.
	presenter layout: (SpBoxLayout newTopToBottom
		 add: (presenter newToolbar
			  addItem: button;
			  addItem: otherButton;
			  yourself)
		 expand: false;
		 yourself).
	presenter open.
	self waitUntilUIRedrawed
]

{ #category : #tests }
SpToploToolbarToggleButtonAdapterTest >> testActionThatRefusesTheNewState [

	button action: [ :toggleButton | toggleButton state: false ].
	button adapter widget eventSimulator click.
	self deny: button state.
	self deny: button adapter widget checked
]

{ #category : #tests }
SpToploToolbarToggleButtonAdapterTest >> testClickReleasesTheAssociatedButtonWithoutRunningItsAction [

	button state: true.
	otherButton adapter widget eventSimulator click.
	self assertOnlyTheOtherButtonIsPressed.
	self assertEmpty: statesOfRuns
]

{ #category : #tests }
SpToploToolbarToggleButtonAdapterTest >> testClickRunsTheActionOfAButtonThatWasDisabled [
	"The widget ignores the state that it receives while it is disabled, so it can differ from the one of the presenter."

	button
		disable;
		state: true;
		enable.
	button adapter widget eventSimulator click.
	self assert: statesOfRuns size equals: 1
]

{ #category : #tests }
SpToploToolbarToggleButtonAdapterTest >> testClickTogglesTheButtonThenRunsTheAction [

	button adapter widget eventSimulator click.
	self assert: button state.
	self assert: statesOfRuns asArray equals: #( true ).

	button adapter widget eventSimulator click.
	self deny: button state.
	self assert: statesOfRuns asArray equals: #( true false )
]

{ #category : #tests }
SpToploToolbarToggleButtonAdapterTest >> testOpeningDoesNotRunTheAction [

	self deny: button state.
	self assertEmpty: statesOfRuns
]

{ #category : #tests }
SpToploToolbarToggleButtonAdapterTest >> testStateGivenByTheProgramDoesNotRunTheAction [

	button state: true.
	self assert: button adapter widget checked.
	self assertEmpty: statesOfRuns
]

{ #category : #tests }
SpToploToolbarToggleButtonAdapterTest >> testStateGivenByTheProgramReleasesTheAssociatedButton [

	button state: true.
	otherButton state: true.
	self assertOnlyTheOtherButtonIsPressed
]

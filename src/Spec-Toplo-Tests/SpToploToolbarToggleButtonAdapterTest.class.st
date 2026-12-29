Class {
	#name : #SpToploToolbarToggleButtonAdapterTest,
	#superclass : #SpToploAbstractAdapterTest,
	#instVars : [
		'button',
		'statesOfRuns'
	],
	#category : #'Spec-Toplo-Tests-Adapters'
}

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
	presenter layout: (SpBoxLayout newTopToBottom
		 add: (presenter newToolbar
			  addItem: button;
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

"
I test the action of a button of a toolbar, and the color of its label.
"
Class {
	#name : #SpToploToolbarButtonAdapterTest,
	#superclass : #SpToploAbstractAdapterTest,
	#instVars : [
		'button',
		'argumentsOfRuns'
	],
	#category : #'Spec-Toplo-Tests-Adapters'
}

{ #category : #running }
SpToploToolbarButtonAdapterTest >> setUp [

	| presenter |
	super setUp.
	argumentsOfRuns := OrderedCollection new.
	presenter := SpPresenter newApplication: application.
	button := presenter newToolbarButton.
	button
		label: 'Run';
		action: [ :argument | argumentsOfRuns add: argument ].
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
SpToploToolbarButtonAdapterTest >> testActionReceivesThePresenter [

	button adapter widget eventSimulator click.
	self assert: argumentsOfRuns asArray equals: { button }
]

{ #category : #tests }
SpToploToolbarButtonAdapterTest >> testClickOnceTheActionIsRemoved [

	button action: nil.
	button adapter widget eventSimulator click.
	self assertEmpty: argumentsOfRuns
]

{ #category : #tests }
SpToploToolbarButtonAdapterTest >> testClickRunsAnActionGivenOnTheOpenWindow [

	| hasRun |
	hasRun := false.
	button action: [ hasRun := true ].
	button adapter widget eventSimulator click.
	self assert: hasRun.
	self assertEmpty: argumentsOfRuns
]

{ #category : #tests }
SpToploToolbarButtonAdapterTest >> testStyleAddedAfterAClickKeepsTheColorOfTheLabel [

	| color |
	color := backend colorShownByLabel: button adapter.
	button adapter widget eventSimulator click.
	button addStyle: 'code'.
	self waitUntilUIRedrawed.
	self assert: (backend colorShownByLabel: button adapter) equals: color
]

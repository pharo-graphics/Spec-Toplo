Class {
	#name : #SpToploActionBarAdapterTest,
	#superclass : #SpToploAbstractAdapterTest,
	#category : #'Spec-Toplo-Tests-Adapters'
}

{ #category : #tests }
SpToploActionBarAdapterTest >> testStyleAddedAfterAClickKeepsTheColorOfTheLabel [

	| presenter button color |
	presenter := SpPresenter newApplication: application.
	button := presenter newButton
		          label: 'Accept';
		          yourself.
	presenter layout: (SpBoxLayout newTopToBottom
		 add: (presenter newActionBar
			  add: button;
			  yourself)
		 expand: false;
		 yourself).
	presenter open.
	self waitUntilUIRedrawed.
	color := backend colorShownByLabel: button adapter.
	button adapter widget eventSimulator click.
	button addStyle: 'code'.
	self waitUntilUIRedrawed.
	self assert: (backend colorShownByLabel: button adapter) equals: color
]

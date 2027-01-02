"
I test the room that a box gives to its widgets, and that the box does not cut their corners.
"
Class {
	#name : #SpToploBoxAdapterTest,
	#superclass : #SpToploAbstractAdapterTest,
	#instVars : [
		'presenter',
		'row',
		'below'
	],
	#category : #'Spec-Toplo-Tests-Adapters'
}

{ #category : #helpers }
SpToploBoxAdapterTest >> openRow [
	"The row does not expand, and a button is below it"

	presenter layout: (SpBoxLayout newTopToBottom
		 add: row expand: false;
		 add: below expand: false;
		 yourself).
	presenter asWindow
		initialExtent: 200 @ 300;
		open.
	self waitUntilUIRedrawed
]

{ #category : #running }
SpToploBoxAdapterTest >> setUp [

	super setUp.
	presenter := SpPresenter newApplication: application.
	row := SpBoxLayout newLeftToRight.
	below := presenter newButton
]

{ #category : #tests }
SpToploBoxAdapterTest >> testBoxDoesNotCutTheCornersOfItsWidgets [

	| label |
	label := presenter newLabel
		         label: 'Label';
		         yourself.
	row add: label.
	self openRow.
	self assert: (label adapter widget parent containsPoint: 0.5 @ 0.5).
	self assert: (presenter adapter widget containsPoint: 0.5 @ 0.5)
]

{ #category : #tests }
SpToploBoxAdapterTest >> testBoxKeepsTheRadiusOfItsToken [

	self openRow.
	presenter adapter widget
		addTokenNamed: #'border-radius' withValue: 20;
		installRawStyle.
	self deny: (presenter adapter widget containsPoint: 1 @ 1)
]

{ #category : #tests }
SpToploBoxAdapterTest >> testRowIsAsHighAsItsHighestWidget [

	| image |
	image := presenter newImage image: (Form extent: 40 @ 100).
	row
		add: image expand: false;
		add: presenter newButton expand: false.
	self openRow.
	self assert: image adapter widget height equals: 100.
	self assert: below adapter widget boundsInSpace top equals: 100
]

{ #category : #tests }
SpToploBoxAdapterTest >> testWidgetBelowARowStartsUnderTheLastLineOfItsLabel [

	| label words |
	label := presenter newLabel
		         label: 'A long text that needs several lines in a narrow window';
		         beWrap;
		         yourself.
	row
		add: label;
		add: presenter newButton expand: false.
	self openRow.
	self assert: label adapter numberOfLines > 1.
	words := label adapter widget allChildrenBreadthFirstSelect: [ :element | element isTextElement ].
	self assert: below adapter widget boundsInSpace top equals: words last boundsInSpace bottom
]

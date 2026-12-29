Class {
	#name : #SpToploBoxAlignmentTest,
	#superclass : #SpToploAbstractAdapterTest,
	#instVars : [
		'presenter',
		'label',
		'image'
	],
	#category : #'Spec-Toplo-Tests-Adapters'
}

{ #category : #helpers }
SpToploBoxAlignmentTest >> boundsOf: aPresenter [

	^ aPresenter adapter widget boundsInSpace asRectangle
]

{ #category : #helpers }
SpToploBoxAlignmentTest >> open: aBoxLayout [

	aBoxLayout
		add: label expand: false;
		add: image expand: false.
	presenter layout: aBoxLayout.
	presenter asWindow
		initialExtent: 200 @ 300;
		open.
	self waitUntilUIRedrawed
]

{ #category : #running }
SpToploBoxAlignmentTest >> setUp [

	super setUp.
	presenter := SpPresenter newApplication: application.
	label := presenter newLabel
		         label: 'Text';
		         yourself.
	image := presenter newImage
		         image: (Form extent: 40 @ 60);
		         yourself
]

{ #category : #tests }
SpToploBoxAlignmentTest >> testFirstWidgetsStayVisibleInABoxThatIsTooSmall [

	| row |
	row := SpBoxLayout newLeftToRight
		       hAlignEnd;
		       yourself.
	8 timesRepeat: [ row add: (presenter newButton label: 'Button') width: 60 ].
	self open: row.
	self assert: (self boundsOf: row children first) left equals: 0.
	self assert: (self boundsOf: row children first) width equals: 60
]

{ #category : #tests }
SpToploBoxAlignmentTest >> testLabelTooLongForItsRoomShowsItsBeginning [

	label label: 'A long text that does not fit in the width of a narrow window'.
	self open: (SpBoxLayout newTopToBottom
		 hAlignCenter;
		 yourself).
	self assert: (self boundsOf: label) left equals: 0
]

{ #category : #tests }
SpToploBoxAlignmentTest >> testWidgetKeepsTheSizeOfItsConstraints [

	| button box |
	button := presenter newButton.
	box := SpBoxLayout newLeftToRight
		       hAlignEnd;
		       add: button width: 120;
		       yourself.
	self open: box.
	self assert: (self boundsOf: button) width equals: 120
]

{ #category : #tests }
SpToploBoxAlignmentTest >> testWidgetsAtTheEndOfAColumn [

	self open: (SpBoxLayout newTopToBottom
		 vAlignEnd;
		 hAlignEnd;
		 yourself).
	self assert: (self boundsOf: image) bottomRight equals: 200 @ 300.
	self assert: (self boundsOf: label) bottomRight equals: (self boundsOf: image) topRight
]

{ #category : #tests }
SpToploBoxAlignmentTest >> testWidgetsAtTheEndOfAColumnWithASpacing [

	self open: (SpBoxLayout newTopToBottom
		 vAlignEnd;
		 spacing: 10;
		 yourself).
	self assert: (self boundsOf: image) bottom equals: 300.
	self assert: (self boundsOf: label) bottom equals: 230
]

{ #category : #tests }
SpToploBoxAlignmentTest >> testWidgetsAtTheEndOfARow [

	self open: (SpBoxLayout newLeftToRight
		 vAlignEnd;
		 hAlignEnd;
		 yourself).
	self assert: (self boundsOf: image) bottomRight equals: 200 @ 300.
	self assert: (self boundsOf: label) bottomRight equals: (self boundsOf: image) bottomLeft
]

{ #category : #tests }
SpToploBoxAlignmentTest >> testWidgetsInTheMiddleOfAColumn [
	"They are centered as a group along the column, and one by one across it."

	self open: (SpBoxLayout newTopToBottom
		 vAlignCenter;
		 hAlignCenter;
		 yourself).
	self assert: ((self boundsOf: label) merge: (self boundsOf: image)) center equals: 100 @ 150.
	self assert: (self boundsOf: label) bottom equals: (self boundsOf: image) top.
	self assert: (self boundsOf: label) center x equals: 100
]

{ #category : #tests }
SpToploBoxAlignmentTest >> testWidgetsInTheMiddleOfARow [
	"They are centered as a group along the row, and one by one across it."

	self open: (SpBoxLayout newLeftToRight
		 vAlignCenter;
		 hAlignCenter;
		 yourself).
	self assert: ((self boundsOf: label) merge: (self boundsOf: image)) center equals: 100 @ 150.
	self assert: (self boundsOf: label) right equals: (self boundsOf: image) left.
	self assert: (self boundsOf: label) center y equals: 150
]

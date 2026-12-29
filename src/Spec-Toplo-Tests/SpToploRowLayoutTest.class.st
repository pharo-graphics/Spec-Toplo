Class {
	#name : #SpToploRowLayoutTest,
	#superclass : #TestCase,
	#category : #'Spec-Toplo-Tests-Adapters'
}

{ #category : #helpers }
SpToploRowLayoutTest >> newElementOf: aNumber [
	"An element with squares of 50 pixels, on several lines when it does not have the room for one line, as the words of a label that wraps"

	^ BlElement new
		  layout: BlFlowLayout horizontal;
		  hFitContentLimited;
		  vFitContent;
		  addChildren: ((1 to: aNumber) collect: [ :index | BlElement new extent: 50 @ 50 ]);
		  yourself
]

{ #category : #helpers }
SpToploRowLayoutTest >> newRowOf: someElements [

	^ BlElement new
		  layout: SpToploRowLayout horizontal;
		  addChildren: someElements;
		  yourself
]

{ #category : #tests }
SpToploRowLayoutTest >> testElementThatExpandsKeepsAShareOfTheRoom [

	| long expanding row |
	long := self newElementOf: 8.
	expanding := BlElement new
		             hMatchParent;
		             height: 50;
		             yourself.
	row := self newRowOf: {
		       long.
		       expanding }.
	row measure: (BlMeasurementSpec exact: 400) @ BlMeasurementSpec unspecified.
	self assert: long measuredExtent equals: 200 @ 100.
	self assert: expanding measuredWidth equals: 200
]

{ #category : #tests }
SpToploRowLayoutTest >> testElementWithoutWidthDoesNotCountInTheHeight [
	"It shows nothing, but its squares are one below the other"

	| squeezed row |
	squeezed := self newElementOf: 4.
	row := self newRowOf: {
		       squeezed.
		       (BlElement new extent: 350 @ 50) }.
	row measure: (BlMeasurementSpec exact: 350) @ BlMeasurementSpec unspecified.
	self assert: squeezed measuredWidth equals: 0.
	self assert: row measuredHeight equals: 50
]

{ #category : #tests }
SpToploRowLayoutTest >> testElementsShareTheRoomLeftByTheShortestOnes [

	| longest shortest long row |
	longest := self newElementOf: 6.
	shortest := self newElementOf: 1.
	long := self newElementOf: 4.
	row := self newRowOf: {
		       longest.
		       shortest.
		       long }.
	row measure: (BlMeasurementSpec exact: 350) @ BlMeasurementSpec unspecified.
	self assert: longest measuredExtent equals: 150 @ 100.
	self assert: shortest measuredExtent equals: 50 @ 50.
	self assert: long measuredExtent equals: 150 @ 100.
	self assert: row measuredHeight equals: 100
]

{ #category : #tests }
SpToploRowLayoutTest >> testRowIsAsHighAsAnElementThatItShrinks [

	| shrunk row |
	shrunk := self newElementOf: 4.
	row := self newRowOf: {
		       shrunk.
		       (BlElement new extent: 200 @ 50) }.
	row measure: (BlMeasurementSpec exact: 350) @ BlMeasurementSpec unspecified.
	self assert: shrunk measuredExtent equals: 150 @ 100.
	self assert: row measuredHeight equals: 100
]

{ #category : #tests }
SpToploRowLayoutTest >> testRowWithoutLimitGivesTheWidthThatItsElementsNeed [

	| element |
	element := self newElementOf: 6.
	(self newRowOf: { element }) measure: BlExtentMeasurementSpec unspecified.
	self assert: element measuredExtent equals: 300 @ 50
]

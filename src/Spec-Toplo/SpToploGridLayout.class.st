"
I am the layout of the element of a `SpGridLayout`, `specLayout`, which gives me the spacing and the columns and rows to expand.

`SpToploGridAdapter` puts in the grid constraints of each child its cells and its alignment. A child fills its cells, and the spacing between them, except on an axis where it has an alignment.

I do not use `BlGridLayout`, because its last column and its last row take all the room that is left when nothing is expanded, and because it gives rows of different heights to a homogeneous grid that fits its content.

I find the widths before the heights, because the lines of a label depend on its width.
"
Class {
	#name : #SpToploGridLayout,
	#superclass : #BlLayout,
	#instVars : [
		'specLayout',
		'columns',
		'rows'
	],
	#category : #'Spec-Toplo-Widgets'
}

{ #category : #private }
SpToploGridLayout >> columnSpanOf: anElement [

	^ self indexesOf: anElement constraints grid columnSpec span
]

{ #category : #private }
SpToploGridLayout >> contentHeightOf: anElement in: anExtentMeasurementSpec [
	"The contents of an element can take more lines when its width is exact, even if this width is the one that it asked for. So I always measure it again, which is only slow with more than five nested grids."

	| width |
	((rows ignoresContentsOf: (self rowSpanOf: anElement)) and: [ anElement constraints grid rowSpec alignment isFill ]) ifTrue: [ ^ 0 ].
	width := self sizeOf: anElement measuredWidth in: (columns sizeOf: (self columnSpanOf: anElement)) aligned: anElement constraints grid horizontal.
	self measure: anElement widthSpec: (BlMeasurementSpec exact: width) in: anExtentMeasurementSpec.
	^ anElement measuredHeight
]

{ #category : #private }
SpToploGridLayout >> contentSpecFor: aResizer in: aMeasurementSpec [
	"An element that matches its parent would answer the size of the grid instead of the one of its contents."

	^ self measurementSpecFor: aMeasurementSpec usedSize: 0 resizer: (aResizer isExact ifTrue: [ aResizer ] ifFalse: [ BlLayoutResizer fitContent ])
]

{ #category : #private }
SpToploGridLayout >> contentWidthOf: anElement in: anExtentMeasurementSpec [

	((columns ignoresContentsOf: (self columnSpanOf: anElement)) and: [ anElement constraints grid columnSpec alignment isFill ]) ifTrue: [ ^ 0 ].
	self measure: anElement widthSpec: (self contentSpecFor: anElement constraints horizontal resizer in: anExtentMeasurementSpec widthSpec) in: anExtentMeasurementSpec.
	^ anElement measuredWidth
]

{ #category : #private }
SpToploGridLayout >> indexesOf: aGridLayoutInterval [
	"Bloc counts the cells from 0, and the end of its interval is excluded."

	^ aGridLayoutInterval min + 1 to: aGridLayoutInterval max
]

{ #category : #testing }
SpToploGridLayout >> isColumnExpanded: aNumber [
	"As with Morphic, a column without a widget of its own also shares the room that is left. A hidden widget keeps its column."

	(specLayout columnConstraintsAt: aNumber) ifNotNil: [ :constraints | constraints isExpand ifTrue: [ ^ true ] ].
	^ specLayout children noneSatisfy: [ :constraints | constraints column = aNumber and: [ constraints columnSpan = 1 ] ]
]

{ #category : #testing }
SpToploGridLayout >> isRowExpanded: aNumber [

	^ (specLayout rowConstraintsAt: aNumber) ifNil: [ false ] ifNotNil: [ :constraints | constraints isExpand ]
]

{ #category : #layout }
SpToploGridLayout >> layout: anElement in: aRectangle context: aBlElementBoundsUpdateContext [

	anElement children accountedByLayout do: [ :child |
		| cells position extent |
		cells := (columns positionOf: (self columnSpanOf: child)) @ (rows positionOf: (self rowSpanOf: child)) extent: (columns sizeOf: (self columnSpanOf: child)) @ (rows sizeOf: (self rowSpanOf: child)).
		extent := (self sizeOf: child measuredWidth in: cells width aligned: child constraints grid horizontal)
		          @ (self sizeOf: child measuredHeight in: cells height aligned: child constraints grid vertical).
		position := cells origin + anElement padding topLeft + ((child constraints grid horizontal spec alignment gravityOffset: child cellDelta: cells width - extent x)
		             @ (child constraints grid vertical spec alignment gravityOffset: child cellDelta: cells height - extent y)).
		child measure: (BlExtentMeasurementSpec exact: extent).
		child applyLayoutIn: (position extent: extent) context: aBlElementBoundsUpdateContext ].
	self layoutIgnored: anElement context: aBlElementBoundsUpdateContext
]

{ #category : #private }
SpToploGridLayout >> measure: anElement widthSpec: aWidthSpec in: anExtentMeasurementSpec [

	anElement measure: aWidthSpec @ (self contentSpecFor: anElement constraints vertical resizer in: anExtentMeasurementSpec heightSpec)
]

{ #category : #measure }
SpToploGridLayout >> measure: anElement with: anExtentMeasurementSpec [

	| children padding widthSpec heightSpec |
	children := anElement children accountedByLayout.
	padding := anElement padding.
	widthSpec := self spec: anExtentMeasurementSpec widthSpec without: padding width.
	heightSpec := self spec: anExtentMeasurementSpec heightSpec without: padding height.

	columns := self newColumnsFor: children in: widthSpec.
	columns computeSizes: (children collect: [ :child | (self columnSpanOf: child) -> (self contentWidthOf: child in: widthSpec @ heightSpec) ] as: Array).
	rows := self newRowsFor: children in: heightSpec.
	rows computeSizes: (children collect: [ :child | (self rowSpanOf: child) -> (self contentHeightOf: child in: widthSpec @ heightSpec) ] as: Array).

	anElement measuredExtent: (anExtentMeasurementSpec extentForWidth: columns totalSize + padding width height: rows totalSize + padding height).
	self measureIgnored: anElement with: (BlExtentMeasurementSpec exact: anElement measuredExtent)
]

{ #category : #'instance creation' }
SpToploGridLayout >> newAxisIn: aMeasurementSpec [

	^ SpToploGridAxis new
		  availableSize: (aMeasurementSpec isExact ifTrue: [ aMeasurementSpec size ]);
		  yourself
]

{ #category : #'instance creation' }
SpToploGridLayout >> newColumnsFor: elements in: aMeasurementSpec [

	| count |
	count := elements inject: 0 into: [ :maximum :element | maximum max: (self columnSpanOf: element) last ].
	^ (self newAxisIn: aMeasurementSpec)
		  count: count;
		  spacing: specLayout columnSpacing;
		  isHomogeneous: specLayout isColumnHomogeneous;
		  expandedIndexes: ((1 to: count) select: [ :index | self isColumnExpanded: index ]);
		  yourself
]

{ #category : #'instance creation' }
SpToploGridLayout >> newRowsFor: elements in: aMeasurementSpec [

	| count |
	count := elements inject: 0 into: [ :maximum :element | maximum max: (self rowSpanOf: element) last ].
	^ (self newAxisIn: aMeasurementSpec)
		  count: count;
		  spacing: specLayout rowSpacing;
		  isHomogeneous: specLayout isRowHomogeneous;
		  expandedIndexes: ((1 to: count) select: [ :index | self isRowExpanded: index ]);
		  yourself
]

{ #category : #private }
SpToploGridLayout >> rowSpanOf: anElement [

	^ self indexesOf: anElement constraints grid rowSpec span
]

{ #category : #private }
SpToploGridLayout >> sizeOf: aContentSize in: aCellSize aligned: gridAxisConstraints [

	^ gridAxisConstraints spec alignment isFill ifTrue: [ aCellSize ] ifFalse: [ aContentSize min: aCellSize ]
]

{ #category : #private }
SpToploGridLayout >> spec: aMeasurementSpec without: aPadding [

	aMeasurementSpec isUnspecified ifTrue: [ ^ aMeasurementSpec ].
	^ BlMeasurementSpec size: (aMeasurementSpec size - aPadding max: 0) mode: aMeasurementSpec mode
]

{ #category : #accessing }
SpToploGridLayout >> specLayout: aSpGridLayout [

	specLayout := aSpGridLayout
]

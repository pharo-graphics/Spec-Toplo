"
I'm a Spec adapter for `SpGridLayout`.
"
Class {
	#name : #SpToploGridAdapter,
	#superclass : #SpToploLayoutAdapter,
	#category : #'Spec-Toplo-Adapters'
}

{ #category : #adding }
SpToploGridAdapter >> addChildElement: aChildElement with: aSpGridConstraints [

	widget addChild: aChildElement
]

{ #category : #adding }
SpToploGridAdapter >> addConstraints: constraints toChild: childBlElement [

	constraints ifNil: [ ^ childBlElement ].

	childBlElement constraintsDo: [ :elementConstraints |
		self
			place: elementConstraints grid horizontal at: constraints column span: constraints columnSpan;
			place: elementConstraints grid vertical at: constraints row span: constraints rowSpan ].
	self
		applyAlignmentToChild: childBlElement constraints: constraints;
		resizeChild: childBlElement constraints: constraints.

	^ childBlElement
]

{ #category : #private }
SpToploGridAdapter >> applyAlignmentToChild: childBlElement constraints: constraints [
	"As with Morphic, the alignment of a widget comes before the one of its column, which comes before the one of its row."

	| allConstraints vAlign hAlign |
	allConstraints := {
		                  constraints.
		                  (layout columnConstraintsAt: constraints column).
		                  (layout rowConstraintsAt: constraints row) } select: #isNotNil.
	vAlign := allConstraints detect: [ :each | each hasVAlign ] ifFound: [ :each | each vAlign ] ifNone: [ nil ].
	hAlign := allConstraints detect: [ :each | each hasHAlign ] ifFound: [ :each | each hAlign ] ifNone: [ nil ].

	childBlElement constraintsDo: [ :elementConstraints |
		vAlign = SpLayoutWidgetAlignment start ifTrue: [ elementConstraints grid vertical alignTop ].
		vAlign = SpLayoutWidgetAlignment center ifTrue: [ elementConstraints grid vertical alignCenter ].
		vAlign = SpLayoutWidgetAlignment end ifTrue: [ elementConstraints grid vertical alignBottom ].
		hAlign = SpLayoutWidgetAlignment start ifTrue: [ elementConstraints grid horizontal alignLeft ].
		hAlign = SpLayoutWidgetAlignment center ifTrue: [ elementConstraints grid horizontal alignCenter ].
		hAlign = SpLayoutWidgetAlignment end ifTrue: [ elementConstraints grid horizontal alignRight ] ]
]

{ #category : #testing }
SpToploGridAdapter >> isColumnExpandedFor: constraints [

	layout isColumnHomogeneous ifTrue: [ ^ true ].
	^ (constraints column to: constraints column + constraints columnSpan - 1) anySatisfy: [ :column |
		  (layout columnConstraintsAt: column) ifNil: [ false ] ifNotNil: [ :axisConstraints | axisConstraints isExpand ] ]
]

{ #category : #testing }
SpToploGridAdapter >> isRowExpandedFor: constraints [

	layout isRowHomogeneous ifTrue: [ ^ true ].
	^ (constraints row to: constraints row + constraints rowSpan - 1) anySatisfy: [ :row | (layout rowConstraintsAt: row) ifNil: [ false ] ifNotNil: [ :axisConstraints | axisConstraints isExpand ] ]
]

{ #category : #protocol }
SpToploGridAdapter >> layout: aLayout [

	super layout: aLayout.
	self updateBorderWidth
]

{ #category : #'instance creation' }
SpToploGridAdapter >> newChildBlElement: aPresenter constrainedBy: constraints [

	^ self newBlElementFrom: aPresenter constraints: constraints
]

{ #category : #factory }
SpToploGridAdapter >> newToploWidget [

	^ SpToploPane new
		  layout: (SpToploGridLayout new specLayout: layout);
		  yourself
]

{ #category : #private }
SpToploGridAdapter >> place: gridAxisConstraints at: index span: span [
	"Bloc counts the cells from 0."

	gridAxisConstraints
		specSpan: (BlGridLayoutInterval min: index - 1 max: index - 1 + span);
		specAlignment: BlGridAlignment fill
]

{ #category : #private }
SpToploGridAdapter >> resize: axisConstraints expanded: isExpanded [

	isExpanded ifTrue: [ ^ axisConstraints matchParent ].
	axisConstraints resizer isExact ifFalse: [ axisConstraints fitContent ]
]

{ #category : #private }
SpToploGridAdapter >> resizeChild: childBlElement constraints: constraints [
	"When the contents of an element that matches its parent change, Bloc does not lay out the parent again.
	An aligned child has the size of its contents, even in an expanded cell, so it must not match its parent."

	childBlElement constraintsDo: [ :elementConstraints |
		self
			resize: elementConstraints horizontal expanded: (elementConstraints grid horizontal spec alignment isFill and: [ self isColumnExpandedFor: constraints ]);
			resize: elementConstraints vertical expanded: (elementConstraints grid vertical spec alignment isFill and: [ self isRowExpandedFor: constraints ]) ]
]

{ #category : #initialization }
SpToploGridAdapter >> updateAll [

	super updateAll.
	self updateBorderWidth
]

{ #category : #updating }
SpToploGridAdapter >> updateBorderWidth [

	widget ifNotNil: [ widget padding: (BlInsets all: layout borderWidth) ]
]

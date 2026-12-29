Class {
	#name : #SpToploScrollableAdapterTest,
	#superclass : #SpToploAbstractAdapterTest,
	#instVars : [
		'presenter',
		'label'
	],
	#category : #'Spec-Toplo-Tests-Adapters'
}

{ #category : #helpers }
SpToploScrollableAdapterTest >> content [

	^ presenter adapter childWidget
]

{ #category : #helpers }
SpToploScrollableAdapterTest >> open: aPresenterOrLayout [

	presenter layout: (SpScrollableLayout with: aPresenterOrLayout).
	presenter asWindow
		initialExtent: 150 @ 300;
		open.
	self waitUntilUIRedrawed
]

{ #category : #running }
SpToploScrollableAdapterTest >> setUp [

	super setUp.
	presenter := SpPresenter newApplication: application.
	label := presenter newLabel
		         label: 'Text';
		         yourself
]

{ #category : #tests }
SpToploScrollableAdapterTest >> testContentFollowsTheLineModeOfItsLabel [

	label label: 'A long text that needs several lines in a narrow window'.
	self open: label.
	self assert: self content width > self viewport width.

	label beWrap.
	self waitUntilUIRedrawed.
	self assert: self content width equals: self viewport width.

	label beNotWrap.
	self waitUntilUIRedrawed.
	self assert: self content width > self viewport width
]

{ #category : #tests }
SpToploScrollableAdapterTest >> testContentFollowsTheLinesOfItsLabel [

	label beWrap.
	self open: (SpBoxLayout newTopToBottom
		 add: label expand: false;
		 yourself).
	label label: (String streamContents: [ :stream | 100 timesRepeat: [ stream nextPutAll: 'a long text ' ] ]).
	self waitUntilUIRedrawed.
	self assert: self content width equals: self viewport width.
	self assert: self content height > self viewport height.
	self assert: self content height equals: label adapter widget height
]

{ #category : #tests }
SpToploScrollableAdapterTest >> testContentFollowsTheWidgetsAddedAfterOpening [

	| column |
	column := SpBoxLayout newTopToBottom
		          add: label expand: false;
		          yourself.
	self open: column.
	self assert: self content height equals: self viewport height.

	40 timesRepeat: [ column add: presenter newLabel expand: false ].
	self waitUntilUIRedrawed.
	self assert: self content height equals: 41 * label adapter widget height
]

{ #category : #tests }
SpToploScrollableAdapterTest >> testLabelWrapsInTheWidthOfTheLayout [

	label
		label: 'A long text that needs several lines in a narrow window';
		beWrap.
	self open: label.
	self assert: label adapter widget width equals: self viewport width.
	self assert: label adapter numberOfLines > 1
]

{ #category : #tests }
SpToploScrollableAdapterTest >> testPlainLabelIsAsWideAsItsText [

	label label: 'A long text that can be scrolled in a narrow window'.
	self open: label.
	self assert: label adapter widget width > self viewport width
]

{ #category : #tests }
SpToploScrollableAdapterTest >> testScrollbarsDoNotCoverTheContent [

	| scrollbars |
	self open: label.
	scrollbars := presenter adapter widget children asArray allButFirst.
	self assert: scrollbars size equals: 2.
	scrollbars do: [ :scrollbar | self deny: (scrollbar boundsInSpace asRectangle intersects: self viewport boundsInSpace asRectangle) ]
]

{ #category : #tests }
SpToploScrollableAdapterTest >> testShowAPresenterThatWasHiddenAtTheOpening [

	label hide.
	self open: label.
	label show.
	self waitUntilUIRedrawed.
	self assert: self content extent equals: self viewport extent
]

{ #category : #helpers }
SpToploScrollableAdapterTest >> viewport [

	^ presenter adapter scrollableElement
]

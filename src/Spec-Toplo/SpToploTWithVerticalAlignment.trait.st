"
I connect the scroll of the adapters that show rows, such as the ones of the lists, the tables and the trees, to the `SpVerticalAlignment` of their presenter: I scroll to its desired row, and I give it the first and the last visible rows.

My users must implement `searchListElement`, which answers the list element of Toplo, and send me `configureScrolling` when they subscribe to their presenter.
"
Trait {
	#name : #SpToploTWithVerticalAlignment,
	#category : #'Spec-Toplo-Adapters'
}

{ #category : #scrolling }
SpToploTWithVerticalAlignment >> configureScrolling [
	"The inner element of the list announces a scroll after each layout too, so the presenter also knows the visible rows of a list that nobody scrolled."

	self
		scrollToDesiredRow;
		subscribeToWidgetEvent: BlElementScrolledEvent on: self searchListElement innerElement do: [ self updateVisibleRows ].
	self model verticalAlignment whenChangedDo: [ self scrollToDesiredRow ]
]

{ #category : #scrolling }
SpToploTWithVerticalAlignment >> scrollToDesiredRow [
	"Scroll after the next layout. Before the first one, or before the layout of new items, the list has no row to scroll from, and Toplo then puts the desired row at the top instead of the bottom.
	Toplo ignores an index that is not in the list, so go to the closest row."

	| list |
	list := self searchListElement.
	list postponeAction: [ list dataSource ifNotEmpty: [ :rows | list scrollToDataSourcePosition: ((self model verticalAlignment desiredVisibleRow max: 1) min: rows size) ] ]
]

{ #category : #scrolling }
SpToploTWithVerticalAlignment >> updateVisibleRows [
	"Give the first and the last visible rows to the presenter, with the rows that are cut by the top or the bottom of the list. The inner element can also hold rows that are out of its bounds."

	| innerElement visibleRows |
	innerElement := self searchListElement innerElement.
	visibleRows := innerElement nodeContainers
		               select: [ :container | container position y + container height > 0 and: [ container position y < innerElement height ] ]
		               thenCollect: [ :container | container holder position ].
	self model verticalAlignment
		firstVisibleRowIndex: (visibleRows
			 ifEmpty: [ 0 ]
			 ifNotEmpty: [ visibleRows min ]);
		lastVisibleRowIndex: (visibleRows
			 ifEmpty: [ 0 ]
			 ifNotEmpty: [ visibleRows max ])
]

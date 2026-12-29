"
I measure the widgets of a row.

I exist because two rules of my superclass do not suit the rows of Spec:

- A row that fits its content ignores the widgets that match its height as soon as another one keeps its own height. The widgets of a box match the height of their row, but a button always goes back to its own height: a text of several lines next to it would go over the widgets below. With me, a row is as high as its highest widget.
- The widgets that fit their content up to the room left, such as labels that wrap, are served in order: the first one can take all the room. With me they share it: the short ones take what they need, the others share the rest.
"
Class {
	#name : #SpToploRowLayoutMeasurer,
	#superclass : #BlLinearLayoutHorizontalMeasurer,
	#category : #'Spec-Toplo-Widgets'
}

{ #category : #measurement }
SpToploRowLayoutMeasurer >> limitedMeasure [
	"Find the width that each widget needs, then serve the shortest ones first: what they leave of their share goes to the others.
	Each widget that expands keeps a share too, or it could disappear."

	| limitedNodes expandingNodes |
	lengthSpec isUnspecified ifTrue: [ ^ self ].
	limitedNodes := self nodes select: [ :node | node lengthResizer isFitContentLimited ].
	expandingNodes := self nodes select: [ :node | node shouldUseExcessSpace ].
	limitedNodes do: [ :node |
		totalLength := totalLength - node measuredLength.
		node measure: BlMeasurementSpec unspecified @ (self childBreadthSpecForNode: node) ].
	(limitedNodes sorted: #measuredLength ascending) withIndexDo: [ :node :index |
		| room share |
		room := lengthSpec size - totalLength max: 0.0.
		share := room / (limitedNodes size - index + 1 + expandingNodes size).
		node measuredLength > share ifTrue: [ node measure: (BlMeasurementSpec exact: share) @ (self childBreadthSpecForNode: node) ].
		totalLength := totalLength + node measuredLength ]
]

{ #category : #measurement }
SpToploRowLayoutMeasurer >> postMeasure [
	"My superclass measured these heights before the widgets shared the width, and the alternative one ignores the widgets that match the height of the row.
	A widget without width shows nothing, so it does not count: a label that wraps would have a line for each word."

	maxBreadth := (self nodes select: [ :node | node measuredLength > 0 ]) inject: 0.0 into: [ :highest :node | highest max: node measuredBreadth + node marginBreadth ].
	alternativeMaxBreadth := maxBreadth.
	super postMeasure
]

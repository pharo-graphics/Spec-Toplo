"
I am the layout of the element that a `SpScrollableLayout` scrolls. This element fills the visible area, and it is larger when its child needs more room.

I find the width before the height, because the lines of a label depend on its width.
"
Class {
	#name : #SpToploScrolledLayout,
	#superclass : #BlLayout,
	#category : #'Spec-Toplo-Widgets'
}

{ #category : #layout }
SpToploScrolledLayout >> layout: anElement in: aRectangle context: aBlElementBoundsUpdateContext [

	anElement children accountedByLayout do: [ :child | child applyLayoutIn: (0 @ 0 extent: child measuredExtent) context: aBlElementBoundsUpdateContext ]
]

{ #category : #measure }
SpToploScrolledLayout >> measure: aChildElement in: aVisibleExtent [
	"A label that wraps or that is ellipsized never needs more than the visible width"

	| width |
	width := aVisibleExtent x.
	aChildElement isHFitContentLimited ifFalse: [
		aChildElement measure: BlMeasurementSpec unspecified @ BlMeasurementSpec unspecified.
		width := width max: aChildElement measuredWidth ].
	aChildElement measure: (BlMeasurementSpec exact: width) @ BlMeasurementSpec unspecified.
	aChildElement measuredHeight < aVisibleExtent y ifTrue: [ aChildElement measure: (BlMeasurementSpec exact: width) @ (BlMeasurementSpec exact: aVisibleExtent y) ]
]

{ #category : #measure }
SpToploScrolledLayout >> measure: anElement with: anExtentMeasurementSpec [

	| visibleExtent |
	visibleExtent := anExtentMeasurementSpec extentFor: 0 @ 0.
	anElement measuredExtent: visibleExtent.
	anElement children accountedByLayout do: [ :child |
		self measure: child in: visibleExtent.
		anElement measuredExtent: (anElement measuredExtent max: child measuredExtent) ]
]

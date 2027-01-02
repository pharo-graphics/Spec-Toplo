"
I'm a Spec adapter for `SpOverlayLayout`.
"
Class {
	#name : #SpToploOverlayAdapter,
	#superclass : #SpToploLayoutAdapter,
	#classVars : [
		'PlacementConverter'
	],
	#category : #'Spec-Toplo-Adapters'
}

{ #category : #'class initialization' }
SpToploOverlayAdapter class >> initialize [

	"Define the conversion from Morphic overlay alignments, that are horizontal and vertical
	to Toplo anchored placements, that have both axis mixed.

	In other words, each dictionary association follows this pattern:

	{ Morphic Horizontal. Morphic Vertical } -> Toplo placement.
	"
	PlacementConverter := {
		{ SpLayoutWidgetAlignment center. SpLayoutWidgetAlignment center } -> ToAnchoredAtCenter new.
		{ SpLayoutWidgetAlignment center. SpLayoutWidgetAlignment start } -> ToAnchoredAtTop new.
		{ SpLayoutWidgetAlignment center. SpLayoutWidgetAlignment end } -> ToAnchoredAtBottom new.

		{ SpLayoutWidgetAlignment start. SpLayoutWidgetAlignment start } -> ToAnchoredAtTopLeft new.
		{ SpLayoutWidgetAlignment start. SpLayoutWidgetAlignment center } -> ToAnchoredAtLeft new.
		{ SpLayoutWidgetAlignment start. SpLayoutWidgetAlignment end } -> ToAnchoredAtBottomLeft new.

		{ SpLayoutWidgetAlignment end. SpLayoutWidgetAlignment start } -> ToAnchoredAtTopRight new.
		{ SpLayoutWidgetAlignment end. SpLayoutWidgetAlignment center } -> ToAnchoredAtRight new.
		{ SpLayoutWidgetAlignment end. SpLayoutWidgetAlignment end } -> ToAnchoredAtBottomRight new.

		} asDictionary
]

{ #category : #adding }
SpToploOverlayAdapter >> addChildElement: aBlElement with: aSpOverlayConstraints [ 
	"This layout supports a single child and multiple overlays."

	aSpOverlayConstraints isOverlay
		ifTrue: [ aBlElement attachToElement: widget ]
		ifFalse: [ widget addChild: aBlElement as: #singleChild ]
]

{ #category : #adding }
SpToploOverlayAdapter >> addConstraints: aSpOverlayConstraints toChild: aToElement [

	aSpOverlayConstraints isOverlay ifFalse: [ ^ aToElement ].

	self flag: #todo. "See: https://github.com/pharo-graphics/Spec-Toplo/issues/37"
	aToElement fitContent.

	^ aToElement asFloatElement
		offset: 0@0;
		placement: 
			(PlacementConverter at: {
				aSpOverlayConstraints hAlign ifNil: [ SpLayoutWidgetAlignment center ].
				aSpOverlayConstraints vAlign ifNil: [ SpLayoutWidgetAlignment center ] });
		yourself
]

{ #category : #accessing }
SpToploOverlayAdapter >> children [
	"Debug API. Answer the widgets added to this layout, from the front to the back as Morphic does: the last overlay is in front, and the child is behind all of them."

	^ (self floats reversed collect: [ :float | self elementShownBy: float ]) , (widget children reject: [ :element | element == widget floatOverlay ]) asArray
]

{ #category : #private }
SpToploOverlayAdapter >> elementShownBy: aFloat [
	"The float has an inner element, which has the element of the overlay. See `TToElement>>asFloatElement`."

	^ aFloat firstChild firstChild
]

{ #category : #private }
SpToploOverlayAdapter >> floats [
	"Answer the floats that hold the overlays, in the order they were added."

	^ widget floatOverlay children asArray
]

{ #category : #'instance creation' }
SpToploOverlayAdapter >> newChildBlElement: aPresenter constrainedBy: aSpOverlayConstraints [
	"Inspired on SpMorphicOverlayAdapter>>#basicAdd:constraints:to:"

	^ self
		  newBlElementFrom: aPresenter
		  constraints: aSpOverlayConstraints
]

{ #category : #'instance creation' }
SpToploOverlayAdapter >> newToploWidget [
	"Answer the element where the overlays and the single child will be added."

	^ SpToploPane horizontal
		  matchParent;
		  yourself
]

{ #category : #adding }
SpToploOverlayAdapter >> remove: aPresenter [
	"An overlay is not a child of my element: it is in a float, which goes away with it."

	| element |
	element := aPresenter adapter widget.
	self floats
		detect: [ :float | (self elementShownBy: float) == element ]
		ifFound: [ :float |
			float detachFromElement.
			element removeFromParent ]
		ifNone: [ super remove: aPresenter ]
]

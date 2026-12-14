"
I'm a Spec adapter for `SpPanedLayout`.
"
Class {
	#name : #SpToploPanedAdapter,
	#superclass : #SpToploDirectionableLayoutAdapter,
	#category : #'Spec-Toplo-Adapters'
}

{ #category : #adding }
SpToploPanedAdapter >> addChildElement: aBlElement with: aSpPanedConstraints [

	widget childrenCount = 1
		ifTrue: [
			widget addChild: aBlElement as: #firstPaned.
			widget addDividers.
			self updatePositionOfSlider ]
		ifFalse: [ widget addChild: aBlElement as: #secondPaned ]
]

{ #category : #adding }
SpToploPanedAdapter >> addConstraints: aSpPanedConstraints toChild: childBlElement [ 
	"Inspired by SpMorphicPanedAdapter>>#addConstraints:toChild:"

	childBlElement matchParent.

	^ childBlElement

]

{ #category : #accessing }
SpToploPanedAdapter >> children [
	"Answer the pane contents only, not the dividers added between them."

	^ widget children copyWithoutAll: widget dividers
]

{ #category : #'instance creation' }
SpToploPanedAdapter >> newChildBlElement: aPresenter constrainedBy: aSpBoxConstraints [
	"Inspired on SpMorphicPanedAdapter>>#basicAdd:constraints:to:"

	^ self newBlElementFrom: aPresenter constraints: aSpBoxConstraints
]

{ #category : #'instance creation' }
SpToploPanedAdapter >> newHorizontal [

	^ self newHorizontalPane
]

{ #category : #'instance creation' }
SpToploPanedAdapter >> newVertical [

	^ self newVerticalPane
]

{ #category : #adding }
SpToploPanedAdapter >> remove: aPresenter [

	| aBlElement adapter |
	adapter := aPresenter adapter.
	adapter ifNil: [ ^ self ].
	
	adapter unsubscribe.
	aBlElement := adapter widget.
	
	aBlElement parent = widget ifTrue: [
		widget removeChild: aBlElement ]
]

{ #category : #'updating widget' }
SpToploPanedAdapter >> updatePositionOfSlider [
	"Place the divider where the layout asks for it: at a share of the pane if the position is less than 1, at a number of pixels otherwise."

	| position divider |
	position := layout positionOfSlider ifNil: [ ^ self ].
	divider := widget dividers first.
	position < 1 ifTrue: [
		divider firstResizedElement constraintsDo: [ :constraints | constraints linear weight: position ].
		divider secondResizedElement constraintsDo: [ :constraints | constraints linear weight: 1 - position ].
		^ self ].
	widget isHorizontal
		ifTrue: [ divider firstResizedElement width: position ]
		ifFalse: [ divider firstResizedElement height: position ]
]

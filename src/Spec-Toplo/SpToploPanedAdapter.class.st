"
I'm a Spec adapter for `SpPanedLayout`.

## Variables

### Instance variables

- **constraintsToReuse** (`BlLayoutCommonConstraints`): the constraints of an element that was just removed next to another one. The element added in its place takes them, so the divider stays where the user left it. Nil when there is nothing to replace.
"
Class {
	#name : #SpToploPanedAdapter,
	#superclass : #SpToploDirectionableLayoutAdapter,
	#instVars : [
		'constraintsToReuse'
	],
	#category : #'Spec-Toplo-Adapters'
}

{ #category : #adding }
SpToploPanedAdapter >> addChildElement: aBlElement with: aSpPanedConstraints [
	"The elements are not always added in their order, for example when the first one is replaced."

	| isReplacement |
	isReplacement := constraintsToReuse isNotNil.
	isReplacement ifTrue: [ self reuseConstraintsFor: aBlElement ].
	(self isFirstPlace: aSpPanedConstraints) ifTrue: [ widget addChildFirst: aBlElement as: #firstPaned ] ifFalse: [ widget addChild: aBlElement as: #secondPaned ].
	self children size = 2 ifFalse: [ ^ self ].
	widget addDividers.
	isReplacement ifFalse: [ self updatePositionOfSlider ]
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

{ #category : #testing }
SpToploPanedAdapter >> isFirstPlace: aSpPanedConstraints [

	^ (layout constraintsFor: layout children first) == aSpPanedConstraints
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
	"The element that replaces this one takes its constraints, to keep the divider where it is."

	| aBlElement adapter |
	adapter := aPresenter adapter.
	adapter ifNil: [ ^ self ].

	adapter unsubscribe.
	aBlElement := adapter widget.

	aBlElement parent = widget ifFalse: [ ^ self ].
	constraintsToReuse := widget dividers ifEmpty: [ nil ] ifNotEmpty: [ aBlElement constraints ].
	widget
		removeDividers;
		removeChild: aBlElement
]

{ #category : #adding }
SpToploPanedAdapter >> reuseConstraintsFor: aBlElement [
	"Give the size of the replaced element to its replacement. The padding is the border width of the layout of aBlElement, so it stays its own."

	| padding |
	padding := aBlElement padding.
	aBlElement
		constraints: constraintsToReuse;
		padding: padding.
	constraintsToReuse := nil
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

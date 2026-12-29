"
I'm a Spec adapter for `SpScrollableLayout`.
"
Class {
	#name : #SpToploScrollableAdapter,
	#superclass : #SpToploLayoutAdapter,
	#category : #'Spec-Toplo-Adapters'
}

{ #category : #adding }
SpToploScrollableAdapter >> addChildElement: aToElement with: aSpBoxConstraints [

	self scrolledElement addChild: aToElement
]

{ #category : #adding }
SpToploScrollableAdapter >> addConstraints: aSpBoxConstraints toChild: childBlElement [
	"The layout of my scrolled element gives its extent to a child that fits its content.
	I do not send #fitContent, because a label keeps a limited width when it wraps or when it is ellipsized."

	childBlElement
		hFitContent;
		vFitContent.
	aSpBoxConstraints isExpand ifFalse: [ self updateAsNonExpandedChild: childBlElement with: aSpBoxConstraints ].

	^ childBlElement
]

{ #category : #'test support' }
SpToploScrollableAdapter >> childWidget [
	^ self children first
]

{ #category : #accessing }
SpToploScrollableAdapter >> children [
	"Debug API. Answer the widgets added to this layout."

	^ self scrolledElement children
]

{ #category : #accessing }
SpToploScrollableAdapter >> defaultMargin [
	"The scrollbars are in the other half of the margin: see #newToploWidget"

	^ BlInsets
		  top: 8
		  left: 8
		  bottom: 0
		  right: 0
]

{ #category : #'instance creation' }
SpToploScrollableAdapter >> newChildBlElement: aPresenter constrainedBy: aSpBoxConstraints [

	^ self newBlElementFrom: aPresenter constraints: aSpBoxConstraints
]

{ #category : #'instance creation' }
SpToploScrollableAdapter >> newToploWidget [
	"The scrollbars are in the margin of the scrollable element, so they do not cover its content"

	| scrollableElement horizontalBar verticalBar |
	scrollableElement := ToScrollableElement new
		                     matchParent;
		                     margin: (BlInsets
			                      top: 0
			                      left: 0
			                      bottom: 8
			                      right: 8);
		                     addChild: (ToElement new
			                      layout: SpToploScrolledLayout new;
			                      matchParent;
			                      yourself);
		                     yourself.

	horizontalBar := BlHorizontalScrollbarElement new
		                 constraintsDo: [ :constraints |
			                 constraints ignoreByLayout.
			                 constraints ignored vertical alignBottom ];
		                 attachTo: scrollableElement;
		                 yourself.

	verticalBar := BlVerticalScrollbarElement new
		               constraintsDo: [ :constraints |
			               constraints ignoreByLayout.
			               constraints ignored horizontal alignRight ];
		               attachTo: scrollableElement;
		               yourself.

	^ ToElement new
		  layout: BlFrameLayout new;
		  addChild: scrollableElement;
		  addChild: verticalBar;
		  addChild: horizontalBar;
		  margin: self defaultMargin;
		  matchParent;
		  yourself
]

{ #category : #adding }
SpToploScrollableAdapter >> remove: aPresenter [

	self scrolledElement removeChild: aPresenter adapter widget
]

{ #category : #accessing }
SpToploScrollableAdapter >> scrollableElement [

	^ widget children first
]

{ #category : #accessing }
SpToploScrollableAdapter >> scrolledElement [
	"The element that holds my child. It fills the visible area even if my child is hidden."

	^ self scrollableElement scrolledElement
]

{ #category : #adding }
SpToploScrollableAdapter >> updateAsNonExpandedChild: childBlElement with: aSpBoxConstraints [
	"Set up child to stay rigid in the layout direction."

	layout direction setRigidityOfNonExpandedBlElement: childBlElement.
	aSpBoxConstraints width ifNotNil: [ :w | 
		childBlElement width: w ].
	aSpBoxConstraints height ifNotNil: [ :h | 
		childBlElement height: h ]
]

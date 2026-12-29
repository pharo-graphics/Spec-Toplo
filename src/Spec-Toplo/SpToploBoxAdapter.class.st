"
I'm a Spec adapter for `SpBoxLayout`.
"
Class {
	#name : #SpToploBoxAdapter,
	#superclass : #SpToploDirectionableLayoutAdapter,
	#instVars : [
		'startPane',
		'endPane'
	],
	#category : #'Spec-Toplo-Adapters'
}

{ #category : #adding }
SpToploBoxAdapter >> addChildElement: aBlElement with: aSpBoxConstraints [
	"Add child to the Toplo widget. This can be the start or end pane according to constraints's #isPlacedAtStart."

	(aSpBoxConstraints isPlacedAtStart
		ifTrue: [ startPane ]
		ifFalse: [ endPane ]) addChild: aBlElement
]

{ #category : #adding }
SpToploBoxAdapter >> addConstraints: aSpBoxConstraints toChild: childBlElement [
	"Inspired on SpMorphicBoxAdapter>>#addConstraints:toChild:"

	layout isHomogeneous 
		ifTrue: [" 1halt." "self addHomogeneousToMorph: childMorph" ].
	
	self updateChildPadding: childBlElement with: aSpBoxConstraints.

	aSpBoxConstraints isExpand 
		ifTrue: [
			self updateAsExpandedChild: childBlElement with: aSpBoxConstraints ]
		ifFalse: [
			self updateAsNonExpandedChild: childBlElement with: aSpBoxConstraints ].
	
	^ childBlElement
]

{ #category : #private }
SpToploBoxAdapter >> applyAlignmentToChild: aToElement [
	"Inspired on SpMorphicBoxAdapter>>#applyAlignmentToChild:
	They use #rigid, that would equal to exact resizer, but fit content may make sense.
	A size that the constraints give stays."

	layout vAlign ifNotNil: [ aToElement constraints vertical resizer isExact ifFalse: [ aToElement vFitContent ] ].
	layout hAlign ifNotNil: [ aToElement constraints horizontal resizer isExact ifFalse: [ aToElement hFitContent ] ]
]

{ #category : #accessing }
SpToploBoxAdapter >> children [
	"Debug API. Answer the Toplo widgets that were added to this layout."

	^ Array streamContents: [ :stream |
		stream
			nextPutAll: startPane children;
			nextPutAll: endPane children ]
]

{ #category : #protocol }
SpToploBoxAdapter >> layout: aLayout [

	super layout: aLayout.
	self updateBorderWidth.
	self updateSpacing
]

{ #category : #'instance creation' }
SpToploBoxAdapter >> newChildBlElement: aPresenter constrainedBy: aSpBoxConstraints [
	"Inspired on SpMorphicBoxAdapter>>#basicAdd:constraints:to:"

	| newElement |
	newElement := self newBlElementFrom: aPresenter constraints: aSpBoxConstraints.	

	self applyAlignmentToChild: newElement.
"	self verifyBoxExtentOf: aPanel withChild: childMorph."

	^ newElement
]

{ #category : #'instance creation' }
SpToploBoxAdapter >> newHorizontal [
	"Configure as horizontal. See #newToploWidget."

	startPane := self newHorizontalPane.
	endPane := self newHorizontalPane
		hFitContent;
		yourself.

	^ self newHorizontalPane
		  addChild: startPane as: 'boxStart';
		  addChild: endPane as: 'boxEnd';
		  yourself
]

{ #category : #'instance creation' }
SpToploBoxAdapter >> newVertical [
	"Configure as vertical. See #newToploWidget."

	startPane := self newVerticalPane.
	endPane := self newVerticalPane
		vFitContent;
		yourself.

	^ self newVerticalPane
		  addChild: startPane as: 'boxStart';
		  addChild: endPane as: 'boxEnd';
		  yourself
]

{ #category : #adding }
SpToploBoxAdapter >> remove: aPresenter [

	| aBlElement adapter |
	adapter := aPresenter adapter.
	adapter ifNil: [ ^ self ].
	
	adapter unsubscribe.
	aBlElement := adapter widget.
	
	aBlElement parent = startPane ifTrue: [
		startPane removeChild: aBlElement ].
	aBlElement parent = endPane ifTrue: [
		endPane removeChild: aBlElement ].
	
"	self verifyBoxExtent"
]

{ #category : #protocol }
SpToploBoxAdapter >> removeAll [
	
	self removeSubWidgets
]

{ #category : #protocol }
SpToploBoxAdapter >> removeSubWidgets [
	
	startPane removeChildren.
	endPane removeChildren
]

{ #category : #accessing }
SpToploBoxAdapter >> replace: aPresenter with: otherPresenter withConstraints: constraints [

	| parentPane oldElement newElement |	
	oldElement := aPresenter adapter widget.
	parentPane := (startPane hasChild: oldElement)
		ifTrue: [ startPane ]
		ifFalse: [
			(endPane hasChild: oldElement)
				ifTrue: [ endPane ]
				ifFalse: [ self error: 'Presenter not found' ] ].

	otherPresenter owner: model.

	newElement := self 
		newChildBlElement: otherPresenter
		constrainedBy: constraints.
	
	parentPane replaceChild: oldElement with: newElement
]

{ #category : #updating }
SpToploBoxAdapter >> updateAlignment [

	{
		startPane.
		endPane } do: [ :pane |
			layout vAlign ifNotNil: [ :alignment | pane layout verticalAlignment: (SpToploBoxAlignment on: alignment asToploAlignment vertical) ].
			layout hAlign ifNotNil: [ :alignment | pane layout horizontalAlignment: (SpToploBoxAlignment on: alignment asToploAlignment horizontal) ] ]
]

{ #category : #initialization }
SpToploBoxAdapter >> updateAll [

	super updateAll.
	self updateAlignment.
	self updateBorderWidth.
	self updateSpacing
]

{ #category : #updating }
SpToploBoxAdapter >> updateAsExpandedChild: childBlElement with: aSpBoxConstraints [
	
	"If is not 'fill', we need to pad it with another (since it 'expands', but does not 'fill')"
	aSpBoxConstraints isFill ifFalse: [ 
		"1halt."
		"wrappedChild
			hResizing: #rigid;
			vResizing: #rigid.
		wrappedChild := self newPanel
			addMorphBack: wrappedChild;
			yourself" ]. 
	"Set to fill"
	childBlElement matchParent
]

{ #category : #updating }
SpToploBoxAdapter >> updateAsNonExpandedChild: childBlElement with: aSpBoxConstraints [
	"Set up child to stay rigid in the layout direction."

	layout direction setRigidityOfNonExpandedBlElement: childBlElement.
	aSpBoxConstraints width ifNotNil: [ :w | 
		childBlElement width: w ].
	aSpBoxConstraints height ifNotNil: [ :h | 
		childBlElement height: h ]
]

{ #category : #updating }
SpToploBoxAdapter >> updateBorderWidth [

	widget ifNotNil: [ widget padding: (BlInsets all: layout borderWidth) ]
]

{ #category : #updating }
SpToploBoxAdapter >> updateChildPadding: aBlElement with: aSpBoxConstraints [
	"Spec constraint padding is space around the child (Morphic wraps the child in a bigger panel),
	so map it to a Bloc margin. This keeps the child's own padding (e.g. border padding of a nested box).
	As in Morphic, a padding of 0 leaves the child untouched."

	| insets |
	aSpBoxConstraints padding = 0 ifTrue: [ ^ self ].
	insets := layout direction isHorizontal
		ifTrue: [ BlInsets horizontal: aSpBoxConstraints padding ]
		ifFalse: [ BlInsets vertical: aSpBoxConstraints padding ].

	"Spec child padding defines external spacing around the child in the layout,
	 which corresponds to Bloc margin (unlike Morphic which used an outer wrapper)."
	aBlElement margin: insets
]

{ #category : #updating }
SpToploBoxAdapter >> updateSpacing [

	layout ifNil: [ ^ self ].
	startPane ifNotNil: [ startPane layout interspace: layout spacing ].
	endPane ifNotNil: [ endPane layout interspace: layout spacing ]
]

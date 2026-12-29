"
I'm a Spec adapter for layouts.
"
Class {
	#name : #SpToploLayoutAdapter,
	#superclass : #SpToploAdapter,
	#instVars : [
		'layout'
	],
	#category : #'Spec-Toplo-Adapters'
}

{ #category : #initialization }
SpToploLayoutAdapter >> adaptToploWidget [
	"Override the adapt because the widget is still not created."
]

{ #category : #adding }
SpToploLayoutAdapter >> add: aPresenter constraints: constraints [ 
	"Add a new child to my presenter, and build it following the specified SpLayoutConstraints. 
	
	Inspired on SpMorphicLayoutAdapter>>#add:constraints:"

	| aBlElement |
	aPresenter owner: model. 

	aBlElement := self 
		newChildBlElement: aPresenter
		constrainedBy: constraints.
	
	self addChildElement: aBlElement with: constraints
]

{ #category : #adding }
SpToploLayoutAdapter >> addChildElement: aBlElement with: aSpConstraints [
	"Add child to the Toplo widget"
	
	self subclassResponsibility
]

{ #category : #adding }
SpToploLayoutAdapter >> addConstraints: constraints toChild: childBlElement [
	"Inspired on SpMorphicLayoutAdapter>>#addConstraints:toChild:"

	^ self subclassResponsibility
]

{ #category : #initialization }
SpToploLayoutAdapter >> addEventsTo: anElement [
	"The layouts inside the layout of a presenter have this presenter as model too. Only the outermost one adds the handlers, so that each of them runs once."

	model layout == layout ifTrue: [ super addEventsTo: anElement ]
]

{ #category : #factory }
SpToploLayoutAdapter >> buildWidget [
	"Postpone creation to #layout:"
	
	^ nil
]

{ #category : #building }
SpToploLayoutAdapter >> buildWithSelector: aSelector [
	"Inspired on SpMorphicLayoutAdapter>>#buildWithSelector:"

	^ widget
]

{ #category : #accessing }
SpToploLayoutAdapter >> children [
	"Debug API. Answer the widgets added to this layout."

	^ widget children
]

{ #category : #accessing }
SpToploLayoutAdapter >> defaultMargin [
	"Answer the margin of my element when its parent gives it none."

	^ BlInsets empty
]

{ #category : #testing }
SpToploLayoutAdapter >> isEmpty [
	
	^ self children isEmpty
]

{ #category : #protocol }
SpToploLayoutAdapter >> layout: aLayout [

	layout := aLayout.
	widget := self newToploWidget.

	"Note we send this message to super"
	super adaptToploWidget
]

{ #category : #'instance creation' }
SpToploLayoutAdapter >> newBlElementFrom: aPresenter constraints: constraints [
	"Inspired on SpMorphicLayoutAdapter>>#buildMorph:constraints:"

	| newElement |
	newElement := aPresenter buildWithSelector: constraints spec.

	"	self applyStyle: aPresenter to: childMorph.
	""Add children alignment constraints (if applies)""
	childMorph := self 
		applyChildrenAlignmentTo: childMorph 
		constraints: constraints. 
"
	newElement := self addConstraints: constraints toChild: newElement.

	^ newElement
]

{ #category : #'instance creation' }
SpToploLayoutAdapter >> newChildBlElement: aPresenter constrainedBy: constraints [
	"Answer a new Toplo widget that corresponds to the received Spec presenter. The answer should follow the specified layout constraints.
	
	Originally inspired on SpMorphicLayoutAdapter>>#basicAdd:constraints:to:"

	^ self subclassResponsibility
]

{ #category : #'instance creation' }
SpToploLayoutAdapter >> newToploWidget [
	"Answer the new Toplo widget."

	^ self subclassResponsibility
]

{ #category : #adding }
SpToploLayoutAdapter >> remove: aPresenter [

	widget removeChild: aPresenter adapter widget
]

{ #category : #private }
SpToploLayoutAdapter >> replaceLayoutWith: aLayout [
	"Show aLayout, the new layout of my presenter, in place of my element. The new element takes the layout constraints of mine, so it keeps my place in my parent. Only its padding, which is the border width of aLayout, stays its own, and its margin when my parent gave me none. Before my element is shown, there is nothing to replace: aLayout is built when the presenter is."

	| oldElement newElement padding margin |
	oldElement := self widget.
	(oldElement isNotNil and: [ oldElement hasParent ]) ifFalse: [ ^ self ].

	self model adapter: (aLayout buildAdapterFor: self model bindings: self model application adapterBindings).
	newElement := self model adapter widget.
	padding := newElement padding.
	margin := (oldElement margin = self defaultMargin ifTrue: [ newElement ] ifFalse: [ oldElement ]) margin.
	newElement
		constraints: oldElement constraints;
		padding: padding;
		margin: margin.
	oldElement parent replaceChild: oldElement with: newElement
]

{ #category : #initialization }
SpToploLayoutAdapter >> subscribeToPresenter [

	super subscribeToPresenter.

	layout whenChildrenAddedDo: [ :ann |
		self
			add: ann child
			constraints: (layout constraintsFor: ann child) ].
	
	layout whenChildrenRemovedDo: [ :ann |
		self remove: ann child ].

]

{ #category : #protocol }
SpToploLayoutAdapter >> takeKeyboardFocus [
	"Inspired on SpMorphicLayoutAdapter>>#takeKeyboardFocus"

	model presentersInFocusOrder ifNotEmpty: [ :presenters |
		presenters first takeKeyboardFocus ]
]

{ #category : #initialization }
SpToploLayoutAdapter >> unsubscribeFromPresenter [

	super unsubscribeFromPresenter.
	layout ifNotNil: [
		layout announcer unsubscribe: self ]
]

{ #category : #updating }
SpToploLayoutAdapter >> updateBorderWidth [
	"Hook for subclasses."

	^ self
]

{ #category : #updating }
SpToploLayoutAdapter >> updateSpacing [
	"Hook for subclasses."

	^ self
]

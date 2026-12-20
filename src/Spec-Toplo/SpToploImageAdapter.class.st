"
I'm a Spec adapter for `SpImagePresenter`.
"
Class {
	#name : #SpToploImageAdapter,
	#superclass : #SpToploWidgetAdapter,
	#category : #'Spec-Toplo-Adapters'
}

{ #category : #factory }
SpToploImageAdapter >> buildWidget [
	"When the presenter scales its image, the image is the content of a scalable element, which fits it in my bounds and keeps its aspect ratio. The scalable element is inside a Toplo element, so that the help and the enablement work as for the other widgets."

	| imageElement |
	imageElement := ToImage new.
	model isAutoScale ifFalse: [ ^ imageElement ].
	^ ToElement new
		  layout: BlFrameLayout new;
		  addChild: (BlScalableElement new
			   fitAll;
			   contentElement: imageElement;
			   constraintsDo: [ :constraints |
				   constraints horizontal matchParent.
				   constraints vertical matchParent ];
			   yourself);
		  yourself
]

{ #category : #testing }
SpToploImageAdapter >> hasImageAutoscaled [

	^ self imageElement ~~ widget
]

{ #category : #accessing }
SpToploImageAdapter >> image [

	^ self imageElement innerFormImage
]

{ #category : #accessing }
SpToploImageAdapter >> imageElement [
	"Answer the element that shows the image: my widget, or the content of its scalable element when the image is scaled to fit."

	^ model isAutoScale ifTrue: [ widget firstChild contentElement ] ifFalse: [ widget ]
]

{ #category : #initialization }
SpToploImageAdapter >> subscribeToPresenter [

	model whenImageChangeDo: [ self updateImage ]
]

{ #category : #initialization }
SpToploImageAdapter >> updateAll [

	super updateAll.

	self updateImage
]

{ #category : #'updating widget' }
SpToploImageAdapter >> updateImage [

	self imageElement innerImage: model image
]

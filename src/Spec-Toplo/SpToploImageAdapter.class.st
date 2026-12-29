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
	"Only a new widget takes the `autoScale:` of the presenter into account."

	^ ToImage new
		  fit: (model isAutoScale ifTrue: [ BlImageFit contain ] ifFalse: [ BlImageFit none ]);
		  yourself
]

{ #category : #testing }
SpToploImageAdapter >> hasImageAutoscaled [

	^ widget fit = BlImageFit contain
]

{ #category : #accessing }
SpToploImageAdapter >> image [

	^ widget innerFormImage
]

{ #category : #initialization }
SpToploImageAdapter >> subscribeToPresenter [

	super subscribeToPresenter.

	model whenImageChangeDo: [ self updateImage ]
]

{ #category : #initialization }
SpToploImageAdapter >> updateAll [

	super updateAll.

	self updateImage
]

{ #category : #'updating widget' }
SpToploImageAdapter >> updateImage [

	widget innerImage: model image
]

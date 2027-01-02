"
I show the items of the list presenters.
My items always scroll in the height of the list, whereas a `ToInfiniteElement` is as high as all its items when the list fits its content.
"
Class {
	#name : #SpToploListInnerElement,
	#superclass : #ToInfiniteElement,
	#category : #'Spec-Toplo-Widgets'
}

{ #category : #'t - layout resizable' }
SpToploListInnerElement >> vFitParent: anElement [

	self vMatchParent
]

"
I am the layout of the horizontal panes that show a `SpBoxLayout` or a `SpPanedLayout`. I only differ from `BlLinearLayout` in the way I measure them: see `SpToploRowLayoutMeasurer`.
"
Class {
	#name : #SpToploRowLayout,
	#superclass : #BlLinearLayout,
	#category : #'Spec-Toplo-Widgets'
}

{ #category : #measure }
SpToploRowLayout >> newHorizontalMeasurer [

	^ SpToploRowLayoutMeasurer new
]

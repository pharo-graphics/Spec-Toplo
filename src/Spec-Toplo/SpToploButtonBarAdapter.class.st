"
I'm a Spec adapter for `SpButtonBarPresenter`.
"
Class {
	#name : #SpToploButtonBarAdapter,
	#superclass : #SpToploWidgetAdapter,
	#category : #'Spec-Toplo-Adapters'
}

{ #category : #factory }
SpToploButtonBarAdapter >> buildWidget [

	^ ToPane horizontal
]

{ #category : #factory }
SpToploButtonBarAdapter >> newToploButtons [
	"The space between the buttons is a margin, because Bloc v3.2.0 does not count the spacing of a layout when it aligns the buttons"

	^ model items collect: [ :button |
		  button build
			  hExact: 100;
			  margin: (BlInsets left: 5);
			  yourself ]
]

{ #category : #'as yet unclassified' }
SpToploButtonBarAdapter >> updateAlignment [

	model isPlaceAtStart
		ifTrue: [ widget layoutDo: [ :l | l alignCenterLeft ] ]
		ifFalse: [ widget layoutDo: [ :l | l alignCenterRight ] ]
]

{ #category : #initialization }
SpToploButtonBarAdapter >> updateAll [

	super updateAll.
	
	self 
		updateItems;
		updateAlignment
]

{ #category : #'updating widget' }
SpToploButtonBarAdapter >> updateEnabled [

	self flag: #todo. "Ignore?"
]

{ #category : #'updating widget' }
SpToploButtonBarAdapter >> updateItems [

	widget
		removeChildren;
		addChildren: self newToploButtons
]

{ #category : #initialization }
SpToploButtonBarAdapter >> updateLayout [

	widget
		layout: BlLinearLayout horizontal;
		padding: (BlInsets
			 top: 0
			 left: 5
			 bottom: 5
			 right: 0);
		margin: (BlInsets horizontal: 5)
]

"
I'm a Spec adapter for `SpLinkPresenter`.
"
Class {
	#name : #SpToploLinkAdapter,
	#superclass : #SpToploLabelAdapter,
	#category : #'Spec-Toplo-Adapters'
}

{ #category : #factory }
SpToploLinkAdapter >> buildWidget [

	^ super buildWidget
		  mouseCursor: Cursor webLink;
		  focusability: BlFocusability before;
		  yourself
]

{ #category : #testing }
SpToploLinkAdapter >> keepsClicks [

	^ true
]

{ #category : #initialization }
SpToploLinkAdapter >> subscribeToLineMode [
	"A link can wrap, but it is not ellipsized."

	model whenWrapChangedDo: [ self updateLineMode ]
]

{ #category : #initialization }
SpToploLinkAdapter >> subscribeToWidget [

	super subscribeToWidget.

	widget clickAction: [ model performAction ]
]

{ #category : #accessing }
SpToploLinkAdapter >> textColorIn: aStyle [

	^ (super textColorIn: aStyle) ifNil: [ model color ifNil: [ self theme urlColor ] ]
]

{ #category : #'updating widget' }
SpToploLinkAdapter >> updateLineMode [
	"See subscribeToLineMode"

	widget
		multiLine: model isWrap;
		wrap: model isWrap
]
